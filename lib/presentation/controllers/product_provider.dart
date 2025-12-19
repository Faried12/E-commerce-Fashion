import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/product_repository_impl.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/usecases/create_product_usecase.dart';
import '../../domain/usecases/delete_product_usecase.dart';
import '../../domain/usecases/get_products_usecase.dart';
import '../../domain/usecases/update_product_stock_usecase.dart';
import '../../domain/usecases/update_product_usecase.dart';

enum ProductSortOption { newest, lowestPrice, highestPrice, stock }

class ProductProvider with ChangeNotifier {
  ProductProvider({ProductRepository? repository})
      : _repository = repository ?? ProductRepositoryImpl() {
    _getProductsUseCase = GetProductsUseCase(_repository);
    _updateProductUseCase = UpdateProductUseCase(_repository);
    _updateStockUseCase = UpdateProductStockUseCase(_repository);
    _createProductUseCase = CreateProductUseCase(_repository);
    _deleteProductUseCase = DeleteProductUseCase(_repository);
  }

  static const _favoritesKey = 'favorite_products';

  final ProductRepository _repository;
  late final GetProductsUseCase _getProductsUseCase;
  late final UpdateProductUseCase _updateProductUseCase;
  late final UpdateProductStockUseCase _updateStockUseCase;
  late final CreateProductUseCase _createProductUseCase;
  late final DeleteProductUseCase _deleteProductUseCase;

  List<Product> _allProducts = [];
  List<Product> _catalogProducts = [];
  List<String> _categories = ['Semua'];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  ProductSortOption _sortOption = ProductSortOption.newest;
  Set<String> _favoriteIds = {};
  bool _favoritesInitialized = false;

  List<Product> get products => List.unmodifiable(_catalogProducts);
  List<Product> get allProducts => List.unmodifiable(_allProducts);
  List<String> get categories => List.unmodifiable(_categories);
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;
  ProductSortOption get sortOption => _sortOption;
  Set<String> get favoriteIds => _favoriteIds;

  List<Product> get favoriteProducts => _allProducts
      .where((product) => _favoriteIds.contains(product.id))
      .toList();

  List<Product> get lowStockProducts =>
      _allProducts.where((product) => product.stock <= 10).toList();

  List<Product> get featuredProducts => _allProducts.take(6).toList();

  Future<void> loadProducts({bool forceRefresh = false}) async {
    _setLoading(true);
    _allProducts = await _getProductsUseCase();
    _categories = [
      'Semua',
      ...{
        for (final product in _allProducts) product.category,
      }
    ];

    if (!_favoritesInitialized || forceRefresh) {
      await _loadFavorites();
    } else {
      // Bersihkan favorit yang sudah tidak ada
      _favoriteIds.removeWhere(
        (id) => !_allProducts.any((product) => product.id == id),
      );
      await _persistFavorites();
    }

    _applyFilters();
    _setLoading(false);
  }

  Future<bool> updateProductStock(String id, int newStock) async {
    final success = await _updateStockUseCase(id, newStock);
    if (success) {
      await loadProducts(forceRefresh: true);
    }
    return success;
  }

  Future<bool> updateProduct(Product product) async {
    final success = await _updateProductUseCase(product);
    if (success) {
      await loadProducts(forceRefresh: true);
    }
    return success;
  }

  Future<bool> createProduct(Product product) async {
    final created = await _createProductUseCase(product);
    final success = created.id.isNotEmpty;
    if (success) {
      await loadProducts(forceRefresh: true);
    }
    return success;
  }

  Future<bool> deleteProduct(String id) async {
    final success = await _deleteProductUseCase(id);
    if (success) {
      await loadProducts(forceRefresh: true);
    }
    return success;
  }

  Future<int> restockLowInventory({int amount = 10, int threshold = 5}) async {
    final targets =
        _allProducts.where((product) => product.stock <= threshold).toList();
    if (targets.isEmpty) return 0;
    for (final product in targets) {
      await _updateProductUseCase(
        product.copyWith(stock: product.stock + amount),
      );
    }
    await loadProducts(forceRefresh: true);
    return targets.length;
  }

  Future<Product?> duplicateProduct(Product product) async {
    final duplicated = product.copyWith(
      id: '',
      name: '${product.name} Copy',
    );
    final result = await _createProductUseCase(duplicated);
    await loadProducts(forceRefresh: true);
    return result;
  }

  void updateSearchQuery(String query) {
    _searchQuery = query.trim().toLowerCase();
    _applyFilters();
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void updateSortOption(ProductSortOption option) {
    _sortOption = option;
    _applyFilters();
  }

  void toggleFavorite(String productId) {
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }
    _persistFavorites();
    notifyListeners();
  }

  void _applyFilters() {
    var filtered = List<Product>.from(_allProducts);

    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where(
            (product) =>
                product.name.toLowerCase().contains(_searchQuery) ||
                product.description.toLowerCase().contains(_searchQuery),
          )
          .toList();
    }

    if (_selectedCategory != 'Semua') {
      filtered = filtered
          .where((product) => product.category == _selectedCategory)
          .toList();
    }

    switch (_sortOption) {
      case ProductSortOption.lowestPrice:
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ProductSortOption.highestPrice:
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
      case ProductSortOption.stock:
        filtered.sort((a, b) => b.stock.compareTo(a.stock));
        break;
      case ProductSortOption.newest:
        filtered.sort(
          (a, b) => b.id.compareTo(a.id),
        );
        break;
    }

    _catalogProducts = filtered;
    notifyListeners();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_favoritesKey) ?? [];
    _favoriteIds = stored.toSet();
    _favoritesInitialized = true;
  }

  Future<void> _persistFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritesKey, _favoriteIds.toList());
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}







