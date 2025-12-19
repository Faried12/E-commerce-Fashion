import '../../domain/entities/cart_item.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/local/cart_local_data_source.dart';

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl({CartLocalDataSource? localDataSource})
      : _localDataSource = localDataSource ?? CartLocalDataSource();

  final CartLocalDataSource _localDataSource;

  @override
  Future<List<CartItem>> addToCart(Product product, {int quantity = 1}) {
    return _localDataSource.addToCart(product, quantity: quantity);
  }

  @override
  Future<List<CartItem>> clearCart() {
    return _localDataSource.clearCart();
  }

  @override
  Future<List<CartItem>> getCartItems() {
    return _localDataSource.fetchCartItems();
  }

  @override
  Future<List<CartItem>> removeFromCart(String cartItemId) {
    return _localDataSource.removeItem(cartItemId);
  }

  @override
  Future<List<CartItem>> updateQuantity(String cartItemId, int newQuantity) {
    return _localDataSource.updateQuantity(cartItemId, newQuantity);
  }
}

