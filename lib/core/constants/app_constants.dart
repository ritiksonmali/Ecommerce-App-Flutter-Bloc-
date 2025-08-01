class AppConstants {
  // API Endpoints
  static const String baseUrl = 'https://api.ecommerce.com';
  static const String productsEndpoint = '/products';
  static const String ordersEndpoint = '/orders';
  static const String usersEndpoint = '/users';
  
  // Cache Keys
  static const String productsKey = 'products';
  static const String cartKey = 'cart';
  static const String userKey = 'user';
  static const String ordersKey = 'orders';
  
  // App Config
  static const String appName = 'SR Mart';
  static const String appVersion = '1.0.0';
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 12.0;
  
  // Shipping
  static const double freeShippingThreshold = 50.0;
  static const double standardShippingCost = 5.99;
  static const double expressShippingCost = 12.99;
  
  // Order Status Messages
  static const Map<String, String> orderStatusMessages = {
    'pending': 'Your order is being processed',
    'processing': 'Your order is being prepared',
    'shipped': 'Your order is on the way',
    'delivered': 'Your order has been delivered',
    'cancelled': 'Your order has been cancelled',
  };
}
