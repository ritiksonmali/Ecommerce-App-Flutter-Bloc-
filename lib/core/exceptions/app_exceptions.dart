abstract class AppException implements Exception {
  const AppException(this.message);
  final String message;
}

class NetworkException extends AppException {
  const NetworkException(super.message);
}

class ServerException extends AppException {
  const ServerException(super.message);
}

class CacheException extends AppException {
  const CacheException(super.message);
}

class ValidationException extends AppException {
  final Map<String, String> errors;
  
  const ValidationException(super.message, {this.errors = const {}});
  
  // Constructor for multiple field errors
  const ValidationException.fields(this.errors) : super('Validation failed');
}

class ProductNotFoundException extends AppException {
  const ProductNotFoundException() : super('Product not found');
}

class InsufficientStockException extends AppException {
  const InsufficientStockException() : super('Insufficient stock available');
}

class CartEmptyException extends AppException {
  const CartEmptyException() : super('Cart is empty');
}

class PaymentException extends AppException {
  const PaymentException(super.message);
}

class OrderNotFoundException extends AppException {
  const OrderNotFoundException() : super('Order not found');
}

class BadRequestException extends AppException {
  const BadRequestException(super.message);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException(super.message);
}

class ForbiddenException extends AppException {
  const ForbiddenException(super.message);
}

class AuthenticationException extends AppException {
  const AuthenticationException(super.message);
}