import '../models/product.dart';
import '../models/category.dart';
import '../datasources/product_data_source.dart';
import '../../core/exceptions/app_exceptions.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts({int offset = 0, int limit = 20});
  Future<List<Product>> getProductsByCategory(int categoryId, {int offset = 0, int limit = 20});
  Future<Product> getProductById(int id);
  Future<Product> getProductBySlug(String slug);
  Future<List<Product>> searchProducts(String query);
  Future<List<Category>> getCategories();
  Future<List<Product>> getRelatedProducts(int productId);
}

class ProductRepositoryImpl implements ProductRepository {
  final ProductDataSource _dataSource;

  ProductRepositoryImpl(this._dataSource);

  @override
  Future<List<Product>> getProducts({int offset = 0, int limit = 20}) async {
    try {
      return await _dataSource.getProducts(offset: offset, limit: limit);
    } catch (e) {
      throw ServerException('Failed to fetch products: ${e.toString()}');
    }
  }

  @override
  Future<List<Product>> getProductsByCategory(int categoryId, {int offset = 0, int limit = 20}) async {
    try {
      return await _dataSource.getProductsByCategory(categoryId, offset: offset, limit: limit);
    } catch (e) {
      throw ServerException('Failed to fetch products by category: ${e.toString()}');
    }
  }

  @override
  Future<Product> getProductById(int id) async {
    try {
      return await _dataSource.getProductById(id);
    } catch (e) {
      throw ProductNotFoundException();
    }
  }

  @override
  Future<Product> getProductBySlug(String slug) async {
    try {
      return await _dataSource.getProductBySlug(slug);
    } catch (e) {
      throw ProductNotFoundException();
    }
  }

  @override
  Future<List<Product>> searchProducts(String query) async {
    try {
      if (query.trim().isEmpty) {
        return [];
      }
      return await _dataSource.searchProducts(query);
    } catch (e) {
      throw ServerException('Failed to search products: ${e.toString()}');
    }
  }

  @override
  Future<List<Category>> getCategories() async {
    try {
      return await _dataSource.getCategories();
    } catch (e) {
      throw ServerException('Failed to fetch categories: ${e.toString()}');
    }
  }

  @override
  Future<List<Product>> getRelatedProducts(int productId) async {
    try {
      return await _dataSource.getRelatedProducts(productId);
    } catch (e) {
      throw ServerException('Failed to fetch related products: ${e.toString()}');
    }
  }
}
