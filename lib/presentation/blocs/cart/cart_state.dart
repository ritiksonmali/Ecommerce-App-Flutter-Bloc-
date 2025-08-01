import 'package:equatable/equatable.dart';
import '../../../data/models/cart_item.dart';

abstract class CartState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartLoaded extends CartState {
  final List<CartItem> items;
  final double totalAmount;
  final int totalItemCount;

  CartLoaded({
    required this.items,
    required this.totalAmount,
    required this.totalItemCount,
  });

  @override
  List<Object?> get props => [items, totalAmount, totalItemCount];

  bool get isEmpty => items.isEmpty;
}

class CartItemAdded extends CartState {
  final String message;

  CartItemAdded(this.message);

  @override
  List<Object?> get props => [message];
}

class CartError extends CartState {
  final String message;

  CartError(this.message);

  @override
  List<Object?> get props => [message];
}