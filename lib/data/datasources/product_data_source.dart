import '../models/product.dart';
import '../models/category.dart';
import '../../core/services/http_service.dart';
import '../../core/config/api_config.dart';

abstract class ProductDataSource {
  Future<List<Product>> getProducts({int offset = 0, int limit = 20});
  Future<List<Product>> getProductsByCategory(int categoryId, {int offset = 0, int limit = 20});
  Future<Product> getProductById(int id);
  Future<Product> getProductBySlug(String slug);
  Future<List<Product>> searchProducts(String query);
  Future<List<Category>> getCategories();
  Future<List<Product>> getRelatedProducts(int productId);
}

class ApiProductDataSource implements ProductDataSource {
  final HttpService _httpService;

  ApiProductDataSource(this._httpService);

  @override
  Future<List<Product>> getProducts({int offset = 0, int limit = 20}) async {
    print('🌐 ApiProductDataSource: Fetching products from API (offset: $offset, limit: $limit)');
    final response = await _httpService.get(
      ApiConfig.productsWithPagination(offset: offset, limit: limit),
    );
    
    final List<dynamic> productsJson = response.data as List<dynamic>;
    final products = productsJson.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();
    print('✅ ApiProductDataSource: Successfully fetched ${products.length} products from API');
    return products;
  }

  @override
  Future<List<Product>> getProductsByCategory(int categoryId, {int offset = 0, int limit = 20}) async {
    final response = await _httpService.get(
      '${ApiConfig.productsByCategory(categoryId)}?offset=$offset&limit=$limit',
    );
    
    final List<dynamic> productsJson = response.data as List<dynamic>;
    return productsJson.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();
  }

  @override
  Future<Product> getProductById(int id) async {
    final response = await _httpService.get(ApiConfig.productById(id));
    return Product.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Product> getProductBySlug(String slug) async {
    final response = await _httpService.get(ApiConfig.productBySlug(slug));
    return Product.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<Product>> searchProducts(String query) async {
    // Platzi API doesn't have direct search, so we'll get all products and filter
    final products = await getProducts(limit: 100);
    final lowercaseQuery = query.toLowerCase();
    
    return products.where((product) =>
        product.title.toLowerCase().contains(lowercaseQuery) ||
        product.description.toLowerCase().contains(lowercaseQuery) ||
        product.category.name.toLowerCase().contains(lowercaseQuery)
    ).toList();
  }

  @override
  Future<List<Category>> getCategories() async {
    print('🌐 ApiProductDataSource: Fetching categories from API');
    final response = await _httpService.get(ApiConfig.categories);
    final List<dynamic> categoriesJson = response.data as List<dynamic>;
    final categories = categoriesJson.map((json) => Category.fromJson(json as Map<String, dynamic>)).toList();
    print('✅ ApiProductDataSource: Successfully fetched ${categories.length} categories from API');
    return categories;
  }

  @override
  Future<List<Product>> getRelatedProducts(int productId) async {
    final response = await _httpService.get(ApiConfig.relatedProductsById(productId));
    final List<dynamic> productsJson = response.data as List<dynamic>;
    return productsJson.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();
  }
}

class MockProductDataSource implements ProductDataSource {
  @override
  Future<List<Product>> getProducts({int offset = 0, int limit = 20}) async {
    throw UnimplementedError('Mock data source removed - use ApiProductDataSource instead');
  }

  @override
  Future<List<Product>> getProductsByCategory(int categoryId, {int offset = 0, int limit = 20}) async {
    throw UnimplementedError('Mock data source removed - use ApiProductDataSource instead');
  }

  @override
  Future<Product> getProductById(int id) async {
    throw UnimplementedError('Mock data source removed - use ApiProductDataSource instead');
  }

  @override
  Future<Product> getProductBySlug(String slug) async {
    throw UnimplementedError('Mock data source removed - use ApiProductDataSource instead');
  }

  @override
  Future<List<Product>> searchProducts(String query) async {
    throw UnimplementedError('Mock data source removed - use ApiProductDataSource instead');
  }

  @override
  Future<List<Category>> getCategories() async {
    throw UnimplementedError('Mock data source removed - use ApiProductDataSource instead');
  }

  @override
  Future<List<Product>> getRelatedProducts(int productId) async {
    throw UnimplementedError('Mock data source removed - use ApiProductDataSource instead');
  }
}
