import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ecommerce_bloc/data/repositories/cart_repository.dart';
import 'package:ecommerce_bloc/data/datasources/cart_data_source.dart';
import 'package:ecommerce_bloc/data/models/cart_item.dart';
import 'package:ecommerce_bloc/data/models/product.dart';
import 'package:ecommerce_bloc/data/models/category.dart';
import 'package:ecommerce_bloc/core/exceptions/app_exceptions.dart';

class MockCartDataSource extends Mock implements CartDataSource {}

void main() {
  late CartRepository repository;
  late MockCartDataSource mockDataSource;

  setUp(() {
    mockDataSource = MockCartDataSource();
    repository = CartRepositoryImpl(mockDataSource);
  });

  group('CartRepository', () {
    const testCategory = Category(
      id: 1,
      name: 'Electronics',
      slug: 'electronics',
      image: 'https://example.com/category.jpg',
    );

    final testProduct = const Product(
      id: 1, // Changed from String to int
      title: 'Test Product',
      slug: 'test-product',
      description: 'Test Description',
      price: 10.99,
      images: ['https://example.com/image.jpg'],
      category: testCategory,
    );

    final testCartItems = [
      const CartItem(
        id: '1',
        productId: 1, // Changed from String to int
        productName: 'Test Product',
        productPrice: 10.99,
        productImageUrl: 'https://example.com/image.jpg',
        quantity: 2,
      ),
      const CartItem(
        id: '2',
        productId: 2, // Changed from String to int
        productName: 'Test Product 2',
        productPrice: 15.99,
        productImageUrl: 'https://example.com/image2.jpg',
        quantity: 1,
      ),
    ];

    group('getCartItems', () {
      test('should return list of cart items when call to data source is successful', () async {
        // arrange
        when(() => mockDataSource.getCartItems()).thenAnswer((_) async => testCartItems);

        // act
        final result = await repository.getCartItems();

        // assert
        expect(result, testCartItems);
        verify(() => mockDataSource.getCartItems()).called(1);
      });

      test('should throw CacheException when call to data source fails', () async {
        // arrange
        when(() => mockDataSource.getCartItems()).thenThrow(Exception('Cache error'));

        // act & assert
        expect(() => repository.getCartItems(), throwsA(isA<CacheException>()));
        verify(() => mockDataSource.getCartItems()).called(1);
      });
    });

    group('addToCart', () {
      test('should add product to cart when stock is sufficient', () async {
        // arrange
        when(() => mockDataSource.addToCart(any())).thenAnswer((_) async => {});

        // act
        await repository.addToCart(testProduct, quantity: 2);

        // assert
        verify(() => mockDataSource.addToCart(any())).called(1);
      });

      test('should throw InsufficientStockException when quantity exceeds stock', () async {
        // arrange
        const insufficientStockProduct = Product(
          id: 1,
          title: 'Test Product',
          slug: 'test-product',
          description: 'Test Description',
          price: 10.99,
          images: ['https://example.com/image.jpg'],
          category: testCategory,
        );

        // act & assert
        expect(
          () => repository.addToCart(insufficientStockProduct, quantity: 15), // Changed to 15 since default stock is 10
          throwsA(isA<InsufficientStockException>()),
        );
        verifyNever(() => mockDataSource.addToCart(any()));
      });

      test('should throw CacheException when call to data source fails', () async {
        // arrange
        when(() => mockDataSource.addToCart(any())).thenThrow(Exception('Cache error'));

        // act & assert
        expect(
          () => repository.addToCart(testProduct, quantity: 1),
          throwsA(isA<CacheException>()),
        );
      });
    });

    group('updateCartItemQuantity', () {
      test('should update item quantity when quantity is positive', () async {
        // arrange
        const itemId = '1';
        const quantity = 3;
        when(() => mockDataSource.getCartItems()).thenAnswer((_) async => testCartItems);
        when(() => mockDataSource.updateCartItem(any())).thenAnswer((_) async => {});

        // act
        await repository.updateCartItemQuantity(itemId, quantity);

        // assert
        verify(() => mockDataSource.updateCartItem(any())).called(1);
      });

      test('should remove item when quantity is zero', () async {
        // arrange
        const itemId = '1';
        const quantity = 0;
        when(() => mockDataSource.removeFromCart(itemId)).thenAnswer((_) async => {});

        // act
        await repository.updateCartItemQuantity(itemId, quantity);

        // assert
        verify(() => mockDataSource.removeFromCart(itemId)).called(1);
        verifyNever(() => mockDataSource.updateCartItem(any()));
      });

      test('should remove item when quantity is negative', () async {
        // arrange
        const itemId = '1';
        const quantity = -1;
        when(() => mockDataSource.removeFromCart(itemId)).thenAnswer((_) async => {});

        // act
        await repository.updateCartItemQuantity(itemId, quantity);

        // assert
        verify(() => mockDataSource.removeFromCart(itemId)).called(1);
        verifyNever(() => mockDataSource.updateCartItem(any()));
      });
    });

    group('removeFromCart', () {
      test('should remove item from cart', () async {
        // arrange
        const itemId = '1';
        when(() => mockDataSource.removeFromCart(itemId)).thenAnswer((_) async => {});

        // act
        await repository.removeFromCart(itemId);

        // assert
        verify(() => mockDataSource.removeFromCart(itemId)).called(1);
      });

      test('should throw CacheException when call to data source fails', () async {
        // arrange
        const itemId = '1';
        when(() => mockDataSource.removeFromCart(itemId)).thenThrow(Exception('Cache error'));

        // act & assert
        expect(() => repository.removeFromCart(itemId), throwsA(isA<CacheException>()));
      });
    });

    group('clearCart', () {
      test('should clear all items from cart', () async {
        // arrange
        when(() => mockDataSource.clearCart()).thenAnswer((_) async => {});

        // act
        await repository.clearCart();

        // assert
        verify(() => mockDataSource.clearCart()).called(1);
      });

      test('should throw CacheException when call to data source fails', () async {
        // arrange
        when(() => mockDataSource.clearCart()).thenThrow(Exception('Cache error'));

        // act & assert
        expect(() => repository.clearCart(), throwsA(isA<CacheException>()));
      });
    });

    group('getTotalAmount', () {
      test('should return correct total amount', () async {
        // arrange
        when(() => mockDataSource.getCartItems()).thenAnswer((_) async => testCartItems);

        // act
        final result = await repository.getTotalAmount();

        // assert
        expect(result, 37.97); // (10.99 * 2) + (15.99 * 1)
      });

      test('should return zero for empty cart', () async {
        // arrange
        when(() => mockDataSource.getCartItems()).thenAnswer((_) async => []);

        // act
        final result = await repository.getTotalAmount();

        // assert
        expect(result, 0.0);
      });
    });

    group('getTotalItemCount', () {
      test('should return correct total item count', () async {
        // arrange
        when(() => mockDataSource.getCartItems()).thenAnswer((_) async => testCartItems);

        // act
        final result = await repository.getTotalItemCount();

        // assert
        expect(result, 3); // 2 + 1
      });

      test('should return zero for empty cart', () async {
        // arrange
        when(() => mockDataSource.getCartItems()).thenAnswer((_) async => []);

        // act
        final result = await repository.getTotalItemCount();

        // assert
        expect(result, 0);
      });
    });
  });
}
