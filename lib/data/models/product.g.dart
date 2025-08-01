// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Product _$ProductFromJson(Map<String, dynamic> json) => Product(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String,
  slug: json['slug'] as String,
  description: json['description'] as String,
  price: (json['price'] as num).toDouble(),
  images: (json['images'] as List<dynamic>).map((e) => e as String).toList(),
  category: Category.fromJson(json['category'] as Map<String, dynamic>),
  creationAt: json['creationAt'] as String?,
  updatedAt: json['updatedAt'] as String?,
);

Map<String, dynamic> _$ProductToJson(Product instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'slug': instance.slug,
  'description': instance.description,
  'price': instance.price,
  'images': instance.images,
  'category': instance.category,
  'creationAt': instance.creationAt,
  'updatedAt': instance.updatedAt,
};
