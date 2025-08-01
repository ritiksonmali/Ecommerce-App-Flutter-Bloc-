import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'category.dart';

part 'product.g.dart';

@JsonSerializable()
class Product extends Equatable {
  const Product({
    required this.id,
    required this.title,
    required this.slug,
    required this.description,
    required this.price,
    required this.images,
    required this.category,
    this.creationAt,
    this.updatedAt,
  });

  final int id;
  final String title;
  final String slug;
  final String description;
  final double price;
  final List<String> images;
  final Category category;
  final String? creationAt;
  final String? updatedAt;

  // Convenience getters for backward compatibility
  String get name => title;
  String get imageUrl => images.isNotEmpty ? images.first : '';
  int get stock => 10; // Default stock since API doesn't provide this
  int get reviews => 0; // Default reviews since API doesn't provide this
  double get rating => 4.0; // Default rating since API doesn't provide this

  factory Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);
  
  Map<String, dynamic> toJson() => _$ProductToJson(this);

  Product copyWith({
    int? id,
    String? title,
    String? slug,
    String? description,
    double? price,
    List<String>? images,
    Category? category,
    String? creationAt,
    String? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      price: price ?? this.price,
      images: images ?? this.images,
      category: category ?? this.category,
      creationAt: creationAt ?? this.creationAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    slug,
    description,
    price,
    images,
    category,
    creationAt,
    updatedAt,
  ];
}