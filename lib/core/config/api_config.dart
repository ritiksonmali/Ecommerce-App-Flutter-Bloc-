class ApiConfig {
  // Platzi Fake Store API Base URL (updated to correct URL)
  static const String baseUrl = 'https://fakeapi.platzi.com/api/v1';
  
  // Authentication endpoints
  static const String login = '/auth/login';
  static const String signup = '/auth/signup';
  static const String refreshToken = '/auth/refresh-token';
  static const String profile = '/auth/profile';
  
  // Endpoints
  static const String products = '/products';
  static const String categories = '/categories';
  static const String users = '/users';
  static const String files = '/files';
  
  // Product endpoints
  static String productById(int id) => '$products/$id';
  static String productBySlug(String slug) => '$products/slug/$slug';
  static String productsByCategory(int categoryId) => '$categories/$categoryId/products';
  static String productsWithPagination({int offset = 0, int limit = 20}) => 
      '$products?offset=$offset&limit=$limit';
  static String relatedProductsById(int id) => '$products/$id/related';
  static String relatedProductsBySlug(String slug) => '$products/slug/$slug/related';
  
  // Category endpoints
  static String categoryById(int id) => '$categories/$id';
  static String categoryBySlug(String slug) => '$categories/slug/$slug';
  
  // User endpoints
  static String userById(int id) => '$users/$id';
  
  // File upload endpoint
  static const String uploadFile = '$files/upload';
  
  // HTTP Configuration
  static const int connectTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
  
  // Default headers
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
