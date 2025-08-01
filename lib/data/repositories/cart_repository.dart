import '../models/cart_item.dart';
import '../models/product.dart';
import '../datasources/cart_data_source.dart';
import '../../core/exceptions/app_exceptions.dart';
import 'package:uuid/uuid.dart';

abstract class CartRepository {
  Future<List<CartItem>> getCartItems();
  Future<void> addToCart(Product product, {int quantity = 1, String? selectedSize, String? selectedColor});
  Future<void> updateCartItemQuantity(String itemId, int quantity);
  Future<void> removeFromCart(String itemId);
  Future<void> clearCart();
  Future<double> getTotalAmount();
  Future<int> getTotalItemCount();
}

class CartRepositoryImpl implements CartRepository {
  final CartDataSource _dataSource;
  final _uuid = const Uuid();

  CartRepositoryImpl(this._dataSource);

  @override
  Future<List<CartItem>> getCartItems() async {
    try {
      return await _dataSource.getCartItems();
    } catch (e) {
      throw CacheException('Failed to fetch cart items: ${e.toString()}');
    }
  }

  @override
  Future<void> addToCart(Product product, {int quantity = 1, String? selectedSize, String? selectedColor}) async {
    try {
      if (product.stock < quantity) {
        throw InsufficientStockException();
      }

      final cartItem = CartItem(
        id: _uuid.v4(),
        productId: product.id, // Now using int directly instead of toString()
        productName: product.name, // Uses getter for title
        productPrice: product.price,
        productImageUrl: product.imageUrl, // Uses getter for first image
        quantity: quantity,
        selectedSize: selectedSize,
        selectedColor: selectedColor,
      );

      await _dataSource.addToCart(cartItem);
    } catch (e) {
      if (e is InsufficientStockException) rethrow;
      throw CacheException('Failed to add item to cart: ${e.toString()}');
    }
  }

  @override
  Future<void> updateCartItemQuantity(String itemId, int quantity) async {
    try {
      if (quantity <= 0) {
        await removeFromCart(itemId);
        return;
      }

      final items = await getCartItems();
      final item = items.firstWhere((item) => item.id == itemId);
      final updatedItem = item.copyWith(quantity: quantity);
      
      await _dataSource.updateCartItem(updatedItem);
    } catch (e) {
      throw CacheException('Failed to update cart item: ${e.toString()}');
    }
  }

  @override
  Future<void> removeFromCart(String itemId) async {
    try {
      await _dataSource.removeFromCart(itemId);
    } catch (e) {
      throw CacheException('Failed to remove item from cart: ${e.toString()}');
    }
  }

  @override
  Future<void> clearCart() async {
    try {
      await _dataSource.clearCart();
    } catch (e) {
      throw CacheException('Failed to clear cart: ${e.toString()}');
    }
  }

  @override
  Future<double> getTotalAmount() async {
    try {
      final items = await getCartItems();
      double total = 0.0;
      for (final item in items) {
        total += item.totalPrice;
      }
      return total;
    } catch (e) {
      throw CacheException('Failed to calculate total amount: ${e.toString()}');
    }
  }

  @override
  Future<int> getTotalItemCount() async {
    try {
      final items = await getCartItems();
      int count = 0;
      for (final item in items) {
        count += item.quantity;
      }
      return count;
    } catch (e) {
      throw CacheException('Failed to calculate item count: ${e.toString()}');
    }
  }
}
