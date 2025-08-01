import '../models/order.dart';
import '../models/cart_item.dart';
import '../datasources/order_data_source.dart';
import '../../core/exceptions/app_exceptions.dart';

abstract class OrderRepository {
  Future<List<Order>> getOrders();
  Future<Order> createOrder(List<CartItem> items, String shippingAddress, String paymentMethod);
  Future<Order> getOrderById(String id);
  Future<void> updateOrderStatus(String orderId, OrderStatus status);
}

class OrderRepositoryImpl implements OrderRepository {
  final OrderDataSource _dataSource;

  OrderRepositoryImpl(this._dataSource);

  @override
  Future<List<Order>> getOrders() async {
    try {
      return await _dataSource.getOrders();
    } catch (e) {
      throw CacheException('Failed to fetch orders: ${e.toString()}');
    }
  }

  @override
  Future<Order> createOrder(List<CartItem> items, String shippingAddress, String paymentMethod) async {
    try {
      if (items.isEmpty) {
        throw CartEmptyException();
      }

      if (shippingAddress.trim().isEmpty) {
        throw ValidationException('Shipping address is required');
      }

      if (paymentMethod.trim().isEmpty) {
        throw ValidationException('Payment method is required');
      }

      return await _dataSource.createOrder(items, shippingAddress, paymentMethod);
    } catch (e) {
      if (e is CartEmptyException || e is ValidationException) rethrow;
      throw ServerException('Failed to create order: ${e.toString()}');
    }
  }

  @override
  Future<Order> getOrderById(String id) async {
    try {
      return await _dataSource.getOrderById(id);
    } catch (e) {
      throw OrderNotFoundException();
    }
  }

  @override
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      await _dataSource.updateOrderStatus(orderId, status);
    } catch (e) {
      throw ServerException('Failed to update order status: ${e.toString()}');
    }
  }
}
