import '../entities/cart_item.dart';
import '../entities/product.dart';

abstract class CartRepository {
  Future<List<CartItem>> getCartItems();
  Future<List<CartItem>> addToCart(Product product, {int quantity = 1});
  Future<List<CartItem>> updateQuantity(String cartItemId, int newQuantity);
  Future<List<CartItem>> removeFromCart(String cartItemId);
  Future<List<CartItem>> clearCart();
}

