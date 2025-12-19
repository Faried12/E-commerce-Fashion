import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/repositories/cart_repository_impl.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/cart_repository.dart';
import '../../domain/usecases/add_to_cart_usecase.dart';
import '../../domain/usecases/clear_cart_usecase.dart';
import '../../domain/usecases/get_cart_items_usecase.dart';
import '../../domain/usecases/remove_cart_item_usecase.dart';
import '../../domain/usecases/update_cart_item_usecase.dart';

class CartProvider with ChangeNotifier {
  CartProvider({CartRepository? repository})
      : _repository = repository ?? CartRepositoryImpl() {
    _getCartItemsUseCase = GetCartItemsUseCase(_repository);
    _addToCartUseCase = AddToCartUseCase(_repository);
    _updateCartItemUseCase = UpdateCartItemUseCase(_repository);
    _removeCartItemUseCase = RemoveCartItemUseCase(_repository);
    _clearCartUseCase = ClearCartUseCase(_repository);
    Future.microtask(loadCart);
  }

  final CartRepository _repository;
  late final GetCartItemsUseCase _getCartItemsUseCase;
  late final AddToCartUseCase _addToCartUseCase;
  late final UpdateCartItemUseCase _updateCartItemUseCase;
  late final RemoveCartItemUseCase _removeCartItemUseCase;
  late final ClearCartUseCase _clearCartUseCase;

  List<CartItem> _cartItems = [];
  bool _isLoading = false;

  List<CartItem> get cartItems => _cartItems;
  bool get isLoading => _isLoading;

  double get totalPrice => _cartItems.fold(0, (sum, item) => sum + item.totalPrice);
  int get totalItems => _cartItems.fold(0, (sum, item) => sum + item.quantity);

  Future<void> loadCart() async {
    _setLoading(true);
    _cartItems = await _getCartItemsUseCase();
    _setLoading(false);
  }

  Future<void> addToCart(Product product, {int quantity = 1}) async {
    _cartItems = await _addToCartUseCase(AddToCartParams(product: product, quantity: quantity));
    notifyListeners();
  }

  Future<void> updateCartItemQuantity(String cartItemId, int newQuantity) async {
    _cartItems = await _updateCartItemUseCase(
      UpdateCartItemParams(cartItemId: cartItemId, quantity: newQuantity),
    );
    notifyListeners();
  }

  Future<void> removeFromCart(String cartItemId) async {
    _cartItems = await _removeCartItemUseCase(cartItemId);
    notifyListeners();
  }

  Future<void> clearCart() async {
    _cartItems = await _clearCartUseCase();
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}







