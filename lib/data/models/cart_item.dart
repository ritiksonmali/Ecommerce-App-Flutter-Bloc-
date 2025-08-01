import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cart_item.g.dart';

@JsonSerializable()
class CartItem extends Equatable {
  const CartItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productPrice,
    required this.productImageUrl,
    required this.quantity,
    this.selectedSize,
    this.selectedColor,
  });

  final String id;
  final int productId; // Changed from String to int
  final String productName;
  final double productPrice;
  final String productImageUrl;
  final int quantity;
  final String? selectedSize;
  final String? selectedColor;

  double get totalPrice => productPrice * quantity;

  factory CartItem.fromJson(Map<String, dynamic> json) => _$CartItemFromJson(json);
  
  Map<String, dynamic> toJson() => _$CartItemToJson(this);

  CartItem copyWith({
    String? id,
    int? productId, // Changed from String to int
    String? productName,
    double? productPrice,
    String? productImageUrl,
    int? quantity,
    String? selectedSize,
    String? selectedColor,
  }) {
    return CartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productPrice: productPrice ?? this.productPrice,
      productImageUrl: productImageUrl ?? this.productImageUrl,
      quantity: quantity ?? this.quantity,
      selectedSize: selectedSize ?? this.selectedSize,
      selectedColor: selectedColor ?? this.selectedColor,
    );
  }

  @override
  List<Object?> get props => [
        id,
        productId,
        productName,
        productPrice,
        productImageUrl,
        quantity,
        selectedSize,
        selectedColor,
      ];
}
