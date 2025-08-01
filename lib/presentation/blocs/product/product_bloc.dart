import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../core/exceptions/app_exceptions.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository _repository;

  ProductBloc(this._repository) : super(ProductInitial()) {
    on<LoadProductsEvent>(_onLoadProducts);
    on<LoadProductsByCategoryEvent>(_onLoadProductsByCategory);
    on<LoadProductDetailsEvent>(_onLoadProductDetails);
    on<LoadProductBySlugEvent>(_onLoadProductBySlug);
    on<SearchProductsEvent>(_onSearchProducts);
    on<LoadCategoriesEvent>(_onLoadCategories);
    on<LoadRelatedProductsEvent>(_onLoadRelatedProducts);
    on<RefreshProductsEvent>(_onRefreshProducts);
  }

  Future<void> _onLoadProducts(LoadProductsEvent event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    try {
      final products = await _repository.getProducts(offset: event.offset, limit: event.limit);
      emit(ProductLoaded(products, hasMore: products.length == event.limit));
    } on AppException catch (e) {
      emit(ProductError(e.message));
    } catch (e) {
      emit(ProductError('An unexpected error occurred'));
    }
  }

  Future<void> _onLoadProductsByCategory(
    LoadProductsByCategoryEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());
    try {
      final products = await _repository.getProductsByCategory(
        event.categoryId,
        offset: event.offset,
        limit: event.limit,
      );
      emit(ProductLoaded(
        products,
        categoryId: event.categoryId,
        hasMore: products.length == event.limit,
      ));
    } on AppException catch (e) {
      emit(ProductError(e.message));
    } catch (e) {
      emit(ProductError('An unexpected error occurred'));
    }
  }

  Future<void> _onLoadProductDetails(
    LoadProductDetailsEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());
    try {
      final product = await _repository.getProductById(event.productId);
      emit(ProductDetailsLoaded(product));
    } on AppException catch (e) {
      emit(ProductError(e.message));
    } catch (e) {
      emit(ProductError('An unexpected error occurred'));
    }
  }

  Future<void> _onLoadProductBySlug(
    LoadProductBySlugEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());
    try {
      final product = await _repository.getProductBySlug(event.slug);
      emit(ProductDetailsLoaded(product));
    } on AppException catch (e) {
      emit(ProductError(e.message));
    } catch (e) {
      emit(ProductError('An unexpected error occurred'));
    }
  }

  Future<void> _onSearchProducts(
    SearchProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    if (event.query.trim().isEmpty) {
      emit(ProductSearchResults([], event.query));
      return;
    }

    emit(ProductLoading());
    try {
      final products = await _repository.searchProducts(event.query);
      emit(ProductSearchResults(products, event.query));
    } on AppException catch (e) {
      emit(ProductError(e.message));
    } catch (e) {
      emit(ProductError('An unexpected error occurred'));
    }
  }

  Future<void> _onLoadCategories(
    LoadCategoriesEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());
    try {
      final categories = await _repository.getCategories();
      emit(CategoriesLoaded(categories));
    } on AppException catch (e) {
      emit(ProductError(e.message));
    } catch (e) {
      emit(ProductError('An unexpected error occurred'));
    }
  }

  Future<void> _onLoadRelatedProducts(
    LoadRelatedProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());
    try {
      final relatedProducts = await _repository.getRelatedProducts(event.productId);
      emit(RelatedProductsLoaded(relatedProducts, event.productId));
    } on AppException catch (e) {
      emit(ProductError(e.message));
    } catch (e) {
      emit(ProductError('An unexpected error occurred'));
    }
  }

  Future<void> _onRefreshProducts(
    RefreshProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    try {
      final products = await _repository.getProducts(offset: event.offset, limit: event.limit);
      emit(ProductLoaded(products, hasMore: products.length == event.limit));
    } on AppException catch (e) {
      emit(ProductError(e.message));
    } catch (e) {
      emit(ProductError('An unexpected error occurred'));
    }
  }
}