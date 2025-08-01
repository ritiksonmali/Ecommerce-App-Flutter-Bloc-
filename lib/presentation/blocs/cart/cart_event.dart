import 'package:equatable/equatable.dart';
import '../../../data/models/product.dart';

abstract class CartEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadCartEvent extends CartEvent {}

class AddToCartEvent extends CartEvent {
  final Product product;
  final int quantity;
  final String? selectedSize;
  final String? selectedColor;

  AddToCartEvent(
    this.product, {
    this.quantity = 1,
    this.selectedSize,
    this.selectedColor,
  });

  @override
  List<Object?> get props => [product, quantity, selectedSize, selectedColor];
}

class UpdateCartItemQuantityEvent extends CartEvent {
  final String itemId;
  final int quantity;

  UpdateCartItemQuantityEvent(this.itemId, this.quantity);

  @override
  List<Object?> get props => [itemId, quantity];
}

class RemoveFromCartEvent extends CartEvent {
  final String itemId;

  RemoveFromCartEvent(this.itemId);

  @override
  List<Object?> get props => [itemId];
}

class ClearCartEvent extends CartEvent {}