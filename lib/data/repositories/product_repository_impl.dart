import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/local/product_local_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({ProductLocalDataSource? localDataSource})
      : _localDataSource = localDataSource ?? ProductLocalDataSource();

  final ProductLocalDataSource _localDataSource;

  @override
  Future<List<Product>> getProducts() {
    return _localDataSource.fetchAll();
  }

  @override
  Future<Product?> getProductById(String id) {
    return _localDataSource.findById(id);
  }

  @override
  Future<bool> updateProduct(Product product) {
    return _localDataSource.updateProduct(product);
  }

  @override
  Future<bool> updateProductStock(String id, int newStock) async {
    return _localDataSource.updateProductStock(id, newStock);
  }

  @override
  Future<Product> createProduct(Product product) {
    return _localDataSource.createProduct(product);
  }

  @override
  Future<bool> deleteProduct(String id) {
    return _localDataSource.deleteProduct(id);
  }
}

