import 'package:equatable/equatable.dart';
import '../../../data/models/order.dart';

abstract class OrderEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadOrdersEvent extends OrderEvent {}

class CreateOrderEvent extends OrderEvent {
  final String shippingAddress;
  final String paymentMethod;

  CreateOrderEvent({
    required this.shippingAddress,
    required this.paymentMethod,
  });

  @override
  List<Object?> get props => [shippingAddress, paymentMethod];
}

class LoadOrderDetailsEvent extends OrderEvent {
  final String orderId;

  LoadOrderDetailsEvent(this.orderId);

  @override
  List<Object?> get props => [orderId];
}

class UpdateOrderStatusEvent extends OrderEvent {
  final String orderId;
  final OrderStatus status;

  UpdateOrderStatusEvent(this.orderId, this.status);

  @override
  List<Object?> get props => [orderId, status];
}