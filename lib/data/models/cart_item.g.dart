// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CartItem _$CartItemFromJson(Map<String, dynamic> json) => CartItem(
  id: json['id'] as String,
  productId: (json['productId'] as num).toInt(),
  productName: json['productName'] as String,
  productPrice: (json['productPrice'] as num).toDouble(),
  productImageUrl: json['productImageUrl'] as String,
  quantity: (json['quantity'] as num).toInt(),
  selectedSize: json['selectedSize'] as String?,
  selectedColor: json['selectedColor'] as String?,
);

Map<String, dynamic> _$CartItemToJson(CartItem instance) => <String, dynamic>{
  'id': instance.id,
  'productId': instance.productId,
  'productName': instance.productName,
  'productPrice': instance.productPrice,
  'productImageUrl': instance.productImageUrl,
  'quantity': instance.quantity,
  'selectedSize': instance.selectedSize,
  'selectedColor': instance.selectedColor,
};
