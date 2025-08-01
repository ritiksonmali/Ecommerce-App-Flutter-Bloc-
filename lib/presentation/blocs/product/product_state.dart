import 'package:equatable/equatable.dart';
import '../../../data/models/product.dart';
import '../../../data/models/category.dart';

abstract class ProductState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<Product> products;
  final int? categoryId;
  final bool hasMore;

  ProductLoaded(this.products, {this.categoryId, this.hasMore = true});

  @override
  List<Object?> get props => [products, categoryId, hasMore];
}

class ProductDetailsLoaded extends ProductState {
  final Product product;

  ProductDetailsLoaded(this.product);

  @override
  List<Object?> get props => [product];
}

class ProductSearchResults extends ProductState {
  final List<Product> products;
  final String query;

  ProductSearchResults(this.products, this.query);

  @override
  List<Object?> get props => [products, query];
}

class CategoriesLoaded extends ProductState {
  final List<Category> categories;

  CategoriesLoaded(this.categories);

  @override
  List<Object?> get props => [categories];
}

class RelatedProductsLoaded extends ProductState {
  final List<Product> relatedProducts;
  final int productId;

  RelatedProductsLoaded(this.relatedProducts, this.productId);

  @override
  List<Object?> get props => [relatedProducts, productId];
}

class ProductError extends ProductState {
  final String message;

  ProductError(this.message);

  @override
  List<Object?> get props => [message];
}