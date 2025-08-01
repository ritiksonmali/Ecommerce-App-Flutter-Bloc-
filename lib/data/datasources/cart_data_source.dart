import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';

abstract class CartDataSource {
  Future<List<CartItem>> getCartItems();
  Future<void> addToCart(CartItem item);
  Future<void> updateCartItem(CartItem item);
  Future<void> removeFromCart(String itemId);
  Future<void> clearCart();
}

class LocalCartDataSource implements CartDataSource {
  static const String _cartKey = 'cart_items';

  @override
  Future<List<CartItem>> getCartItems() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = prefs.getString(_cartKey);
    
    if (cartJson == null) return [];
    
    final List<dynamic> cartList = json.decode(cartJson);
    return cartList.map((item) => CartItem.fromJson(item)).toList();
  }

  @override
  Future<void> addToCart(CartItem item) async {
    final items = await getCartItems();
    
    // Check if item already exists
    final existingIndex = items.indexWhere((i) => 
        i.productId == item.productId && 
        i.selectedSize == item.selectedSize && 
        i.selectedColor == item.selectedColor);
    
    if (existingIndex != -1) {
      // Update quantity if item exists
      items[existingIndex] = items[existingIndex].copyWith(
        quantity: items[existingIndex].quantity + item.quantity,
      );
    } else {
      // Add new item
      items.add(item);
    }
    
    await _saveCart(items);
  }

  @override
  Future<void> updateCartItem(CartItem item) async {
    final items = await getCartItems();
    final index = items.indexWhere((i) => i.id == item.id);
    
    if (index != -1) {
      items[index] = item;
      await _saveCart(items);
    }
  }

  @override
  Future<void> removeFromCart(String itemId) async {
    final items = await getCartItems();
    items.removeWhere((item) => item.id == itemId);
    await _saveCart(items);
  }

  @override
  Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
  }

  Future<void> _saveCart(List<CartItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = json.encode(items.map((item) => item.toJson()).toList());
    await prefs.setString(_cartKey, cartJson);
  }
}
