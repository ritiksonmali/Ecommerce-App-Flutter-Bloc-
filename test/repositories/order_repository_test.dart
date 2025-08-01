import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ecommerce_bloc/data/repositories/order_repository.dart';
import 'package:ecommerce_bloc/data/datasources/order_data_source.dart';
import 'package:ecommerce_bloc/data/models/order.dart';
import 'package:ecommerce_bloc/data/models/cart_item.dart';
import 'package:ecommerce_bloc/core/exceptions/app_exceptions.dart';

class MockOrderDataSource extends Mock implements OrderDataSource {}

void main() {
  late OrderRepository repository;
  late MockOrderDataSource mockDataSource;

  setUp(() {
    mockDataSource = MockOrderDataSource();
    repository = OrderRepositoryImpl(mockDataSource);
  });

  group('OrderRepository', () {
    final testCartItems = [
      const CartItem(
        id: '1',
        productId: 1,
        productName: 'Test Product 1',
        productPrice: 10.99,
        productImageUrl: 'https://example.com/image1.jpg',
        quantity: 2,
      ),
      const CartItem(
        id: '2',
        productId: 2,
        productName: 'Test Product 2',
        productPrice: 15.99,
        productImageUrl: 'https://example.com/image2.jpg',
        quantity: 1,
      ),
    ];

    final testOrder = Order(
      id: '1',
      items: testCartItems,
      totalAmount: 37.97,
      shippingAddress: '123 Test St, Test City',
      paymentMethod: 'Credit Card',
      createdAt: DateTime.now(),
      status: OrderStatus.pending,
      trackingNumber: 'TRK123456789',
      estimatedDelivery: DateTime.now().add(const Duration(days: 5)),
    );

    group('getOrders', () {
      test('should return list of orders when call to data source is successful', () async {
        // arrange
        final orders = [testOrder];
        when(() => mockDataSource.getOrders()).thenAnswer((_) async => orders);

        // act
        final result = await repository.getOrders();

        // assert
        expect(result, orders);
        verify(() => mockDataSource.getOrders()).called(1);
      });

      test('should throw CacheException when call to data source fails', () async {
        // arrange
        when(() => mockDataSource.getOrders()).thenThrow(Exception('Cache error'));

        // act & assert
        expect(() => repository.getOrders(), throwsA(isA<CacheException>()));
        verify(() => mockDataSource.getOrders()).called(1);
      });
    });

    group('createOrder', () {
      test('should create order when inputs are valid', () async {
        // arrange
        const shippingAddress = '123 Test St, Test City';
        const paymentMethod = 'Credit Card';
        when(() => mockDataSource.createOrder(testCartItems, shippingAddress, paymentMethod))
            .thenAnswer((_) async => testOrder);

        // act
        final result = await repository.createOrder(testCartItems, shippingAddress, paymentMethod);

        // assert
        expect(result, testOrder);
        verify(() => mockDataSource.createOrder(testCartItems, shippingAddress, paymentMethod))
            .called(1);
      });

      test('should throw CartEmptyException when items list is empty', () async {
        // arrange
        const shippingAddress = '123 Test St, Test City';
        const paymentMethod = 'Credit Card';

        // act & assert
        expect(
          () => repository.createOrder([], shippingAddress, paymentMethod),
          throwsA(isA<CartEmptyException>()),
        );
        verifyNever(() => mockDataSource.createOrder(any(), any(), any()));
      });

      test('should throw ValidationException when shipping address is empty', () async {
        // arrange
        const shippingAddress = '';
        const paymentMethod = 'Credit Card';

        // act & assert
        expect(
          () => repository.createOrder(testCartItems, shippingAddress, paymentMethod),
          throwsA(isA<ValidationException>()),
        );
        verifyNever(() => mockDataSource.createOrder(any(), any(), any()));
      });

      test('should throw ValidationException when shipping address is only whitespace', () async {
        // arrange
        const shippingAddress = '   ';
        const paymentMethod = 'Credit Card';

        // act & assert
        expect(
          () => repository.createOrder(testCartItems, shippingAddress, paymentMethod),
          throwsA(isA<ValidationException>()),
        );
        verifyNever(() => mockDataSource.createOrder(any(), any(), any()));
      });

      test('should throw ValidationException when payment method is empty', () async {
        // arrange
        const shippingAddress = '123 Test St, Test City';
        const paymentMethod = '';

        // act & assert
        expect(
          () => repository.createOrder(testCartItems, shippingAddress, paymentMethod),
          throwsA(isA<ValidationException>()),
        );
        verifyNever(() => mockDataSource.createOrder(any(), any(), any()));
      });

      test('should throw ValidationException when payment method is only whitespace', () async {
        // arrange
        const shippingAddress = '123 Test St, Test City';
        const paymentMethod = '   ';

        // act & assert
        expect(
          () => repository.createOrder(testCartItems, shippingAddress, paymentMethod),
          throwsA(isA<ValidationException>()),
        );
        verifyNever(() => mockDataSource.createOrder(any(), any(), any()));
      });

      test('should throw ServerException when call to data source fails', () async {
        // arrange
        const shippingAddress = '123 Test St, Test City';
        const paymentMethod = 'Credit Card';
        when(() => mockDataSource.createOrder(testCartItems, shippingAddress, paymentMethod))
            .thenThrow(Exception('Server error'));

        // act & assert
        expect(
          () => repository.createOrder(testCartItems, shippingAddress, paymentMethod),
          throwsA(isA<ServerException>()),
        );
      });
    });

    group('getOrderById', () {
      test('should return order when call to data source is successful', () async {
        // arrange
        const orderId = '1';
        when(() => mockDataSource.getOrderById(orderId))
            .thenAnswer((_) async => testOrder);

        // act
        final result = await repository.getOrderById(orderId);

        // assert
        expect(result, testOrder);
        verify(() => mockDataSource.getOrderById(orderId)).called(1);
      });

      test('should throw OrderNotFoundException when order is not found', () async {
        // arrange
        const orderId = 'non-existent';
        when(() => mockDataSource.getOrderById(orderId))
            .thenThrow(Exception('Order not found'));

        // act & assert
        expect(() => repository.getOrderById(orderId), throwsA(isA<OrderNotFoundException>()));
        verify(() => mockDataSource.getOrderById(orderId)).called(1);
      });
    });

    group('updateOrderStatus', () {
      test('should update order status when call to data source is successful', () async {
        // arrange
        const orderId = '1';
        const status = OrderStatus.shipped;
        when(() => mockDataSource.updateOrderStatus(orderId, status))
            .thenAnswer((_) async => {});

        // act
        await repository.updateOrderStatus(orderId, status);

        // assert
        verify(() => mockDataSource.updateOrderStatus(orderId, status)).called(1);
      });

      test('should throw ServerException when call to data source fails', () async {
        // arrange
        const orderId = '1';
        const status = OrderStatus.shipped;
        when(() => mockDataSource.updateOrderStatus(orderId, status))
            .thenThrow(Exception('Server error'));

        // act & assert
        expect(
          () => repository.updateOrderStatus(orderId, status),
          throwsA(isA<ServerException>()),
        );
      });
    });
  });
}
