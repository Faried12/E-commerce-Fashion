import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../domain/entities/cart_item.dart';
import '../../../domain/entities/product.dart';

class CartLocalDataSource {
  static const _cartKey = 'cart_items';

  Future<List<CartItem>> fetchCartItems() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = prefs.getString(_cartKey);
    if (cartJson == null) return [];
    final decoded = jsonDecode(cartJson) as List<dynamic>;
    return decoded.map((item) => CartItem.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> _saveCart(List<CartItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = jsonEncode(items.map((item) => item.toJson()).toList());
    await prefs.setString(_cartKey, cartJson);
  }

  Future<List<CartItem>> addToCart(Product product, {int quantity = 1}) async {
    final items = await fetchCartItems();
    final index = items.indexWhere((item) => item.product.id == product.id);
    if (index != -1) {
      final existing = items[index];
      items[index] = existing.copyWith(quantity: existing.quantity + quantity);
    } else {
      items.add(
        CartItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          product: product,
          quantity: quantity,
        ),
      );
    }
    await _saveCart(items);
    return items;
  }

  Future<List<CartItem>> updateQuantity(String cartItemId, int newQuantity) async {
    final items = await fetchCartItems();
    final index = items.indexWhere((item) => item.id == cartItemId);
    if (index == -1) return items;
    if (newQuantity <= 0) {
      items.removeAt(index);
    } else {
      items[index] = items[index].copyWith(quantity: newQuantity);
    }
    await _saveCart(items);
    return items;
  }

  Future<List<CartItem>> removeItem(String cartItemId) async {
    final items = await fetchCartItems()..removeWhere((item) => item.id == cartItemId);
    await _saveCart(items);
    return items;
  }

  Future<List<CartItem>> clearCart() async {
    await _saveCart([]);
    return [];
  }
}

