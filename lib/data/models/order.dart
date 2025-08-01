import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'cart_item.dart';

part 'order.g.dart';

enum OrderStatus {
  pending,
  processing,
  shipped,
  delivered,
  cancelled,
}

@JsonSerializable()
class Order extends Equatable {
  const Order({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.shippingAddress,
    required this.paymentMethod,
    required this.createdAt,
    this.status = OrderStatus.pending,
    this.trackingNumber,
    this.estimatedDelivery,
  });

  final String id;
  final List<CartItem> items;
  final double totalAmount;
  final String shippingAddress;
  final String paymentMethod;
  final DateTime createdAt;
  final OrderStatus status;
  final String? trackingNumber;
  final DateTime? estimatedDelivery;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
  
  Map<String, dynamic> toJson() => _$OrderToJson(this);

  Order copyWith({
    String? id,
    List<CartItem>? items,
    double? totalAmount,
    String? shippingAddress,
    String? paymentMethod,
    DateTime? createdAt,
    OrderStatus? status,
    String? trackingNumber,
    DateTime? estimatedDelivery,
  }) {
    return Order(
      id: id ?? this.id,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      estimatedDelivery: estimatedDelivery ?? this.estimatedDelivery,
    );
  }

  @override
  List<Object?> get props => [
        id,
        items,
        totalAmount,
        shippingAddress,
        paymentMethod,
        createdAt,
        status,
        trackingNumber,
        estimatedDelivery,
      ];
}
