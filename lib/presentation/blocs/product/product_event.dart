import 'package:equatable/equatable.dart';

abstract class ProductEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadProductsEvent extends ProductEvent {
  final int offset;
  final int limit;

  LoadProductsEvent({this.offset = 0, this.limit = 20});

  @override
  List<Object?> get props => [offset, limit];
}

class LoadProductsByCategoryEvent extends ProductEvent {
  final int categoryId;
  final int offset;
  final int limit;

  LoadProductsByCategoryEvent(this.categoryId, {this.offset = 0, this.limit = 20});

  @override
  List<Object?> get props => [categoryId, offset, limit];
}

class LoadProductDetailsEvent extends ProductEvent {
  final int productId;

  LoadProductDetailsEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}

class LoadProductBySlugEvent extends ProductEvent {
  final String slug;

  LoadProductBySlugEvent(this.slug);

  @override
  List<Object?> get props => [slug];
}

class SearchProductsEvent extends ProductEvent {
  final String query;

  SearchProductsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class LoadCategoriesEvent extends ProductEvent {}

class LoadRelatedProductsEvent extends ProductEvent {
  final int productId;

  LoadRelatedProductsEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}

class RefreshProductsEvent extends ProductEvent {
  final int offset;
  final int limit;

  RefreshProductsEvent({this.offset = 0, this.limit = 20});

  @override
  List<Object?> get props => [offset, limit];
}