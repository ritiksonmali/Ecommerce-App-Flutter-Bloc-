import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/order.dart';
import '../models/cart_item.dart';

abstract class OrderDataSource {
  Future<List<Order>> getOrders();
  Future<Order> createOrder(List<CartItem> items, String shippingAddress, String paymentMethod);
  Future<Order> getOrderById(String id);
  Future<void> updateOrderStatus(String orderId, OrderStatus status);
}

class LocalOrderDataSource implements OrderDataSource {
  static const String _ordersKey = 'orders';
  final _uuid = const Uuid();

  @override
  Future<List<Order>> getOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final ordersJson = prefs.getString(_ordersKey);
    
    if (ordersJson == null) return [];
    
    final List<dynamic> ordersList = json.decode(ordersJson);
    return ordersList.map((order) => Order.fromJson(order)).toList();
  }

  @override
  Future<Order> createOrder(List<CartItem> items, String shippingAddress, String paymentMethod) async {
    final totalAmount = items.fold(0.0, (sum, item) => sum + item.totalPrice);
    
    final order = Order(
      id: _uuid.v4(),
      items: items,
      totalAmount: totalAmount,
      shippingAddress: shippingAddress,
      paymentMethod: paymentMethod,
      createdAt: DateTime.now(),
      status: OrderStatus.pending,
      trackingNumber: _generateTrackingNumber(),
      estimatedDelivery: DateTime.now().add(const Duration(days: 5)),
    );

    final orders = await getOrders();
    orders.insert(0, order); // Add to beginning for recent orders first
    await _saveOrders(orders);
    
    return order;
  }

  @override
  Future<Order> getOrderById(String id) async {
    final orders = await getOrders();
    try {
      return orders.firstWhere((order) => order.id == id);
    } catch (e) {
      throw Exception('Order not found');
    }
  }

  @override
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    final orders = await getOrders();
    final index = orders.indexWhere((order) => order.id == orderId);
    
    if (index != -1) {
      orders[index] = orders[index].copyWith(status: status);
      await _saveOrders(orders);
    }
  }

  Future<void> _saveOrders(List<Order> orders) async {
    final prefs = await SharedPreferences.getInstance();
    final ordersJson = json.encode(orders.map((order) => order.toJson()).toList());
    await prefs.setString(_ordersKey, ordersJson);
  }

  String _generateTrackingNumber() {
    final random = DateTime.now().millisecondsSinceEpoch;
    return 'TRK${random.toString().substring(7)}';
  }
}
