import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ecommerce_bloc/presentation/blocs/cart/cart_bloc.dart';
import 'package:ecommerce_bloc/presentation/blocs/cart/cart_event.dart';
import 'package:ecommerce_bloc/presentation/blocs/cart/cart_state.dart';
import 'package:ecommerce_bloc/data/repositories/cart_repository.dart';
import 'package:ecommerce_bloc/data/models/cart_item.dart';
import 'package:ecommerce_bloc/data/models/product.dart';
import 'package:ecommerce_bloc/data/models/category.dart';
import 'package:ecommerce_bloc/core/exceptions/app_exceptions.dart';

class MockCartRepository extends Mock implements CartRepository {}

void main() {
  late CartBloc cartBloc;
  late MockCartRepository mockCartRepository;

  setUp(() {
    mockCartRepository = MockCartRepository();
    cartBloc = CartBloc(mockCartRepository);
  });

  tearDown(() {
    cartBloc.close();
  });

  group('CartBloc', () {
    const testCategory = Category(
      id: 1,
      name: 'Electronics',
      slug: 'electronics',
      image: 'https://example.com/category.jpg',
    );

    const testProduct = Product(
      id: 1,
      title: 'Test Product',
      slug: 'test-product',
      description: 'Test Description',
      price: 10.99,
      images: ['https://example.com/image.jpg'],
      category: testCategory,
    );

    const testCartItem = CartItem(
      id: '1',
      productId: 1, // Changed from String to int
      productName: 'Test Product',
      productPrice: 10.99,
      productImageUrl: 'https://example.com/image.jpg',
      quantity: 2,
    );

    final testCartItems = [testCartItem];

    test('initial state is CartInitial', () {
      expect(cartBloc.state, CartInitial());
    });

    group('LoadCartEvent', () {
      blocTest<CartBloc, CartState>(
        'emits [CartLoading, CartLoaded] when cart is loaded successfully',
        build: () {
          when(() => mockCartRepository.getCartItems())
              .thenAnswer((_) async => testCartItems);
          return cartBloc;
        },
        act: (bloc) => bloc.add(LoadCartEvent()),
        expect: () => [
          CartLoading(),
          CartLoaded(
            items: testCartItems,
            totalAmount: 21.98,
            totalItemCount: 2,
          ),
        ],
        verify: (_) {
          verify(() => mockCartRepository.getCartItems()).called(1);
        },
      );

      blocTest<CartBloc, CartState>(
        'emits [CartLoading, CartLoaded] with empty cart when no items',
        build: () {
          when(() => mockCartRepository.getCartItems())
              .thenAnswer((_) async => <CartItem>[]);
          return cartBloc;
        },
        act: (bloc) => bloc.add(LoadCartEvent()),
        expect: () => [
          CartLoading(),
          CartLoaded(
            items: <CartItem>[],
            totalAmount: 0.0,
            totalItemCount: 0,
          ),
        ],
      );

      blocTest<CartBloc, CartState>(
        'emits [CartLoading, CartError] when loading cart fails',
        build: () {
          when(() => mockCartRepository.getCartItems())
              .thenThrow(const CacheException('Failed to load cart'));
          return cartBloc;
        },
        act: (bloc) => bloc.add(LoadCartEvent()),
        expect: () => [
          CartLoading(),
          CartError('Failed to load cart'),
        ],
      );
    });

    group('AddToCartEvent', () {
      blocTest<CartBloc, CartState>(
        'emits [CartLoading, CartLoaded] when product is added to cart successfully',
        build: () {
          when(() => mockCartRepository.addToCart(testProduct, quantity: 1))
              .thenAnswer((_) async {});
          when(() => mockCartRepository.getCartItems())
              .thenAnswer((_) async => testCartItems);
          return cartBloc;
        },
        act: (bloc) => bloc.add(AddToCartEvent(testProduct, quantity: 1)),
        expect: () => [
          CartLoading(),
          CartLoaded(
            items: testCartItems,
            totalAmount: 21.98,
            totalItemCount: 2,
          ),
        ],
        verify: (_) {
          verify(() => mockCartRepository.addToCart(testProduct, quantity: 1)).called(1);
          verify(() => mockCartRepository.getCartItems()).called(1);
        },
      );

      blocTest<CartBloc, CartState>(
        'emits [CartLoading, CartError] when adding to cart fails',
        build: () {
          when(() => mockCartRepository.addToCart(testProduct, quantity: 1))
              .thenThrow(const CacheException('Failed to add to cart'));
          return cartBloc;
        },
        act: (bloc) => bloc.add(AddToCartEvent(testProduct, quantity: 1)),
        expect: () => [
          CartLoading(),
          CartError('Failed to add to cart'),
        ],
      );

      blocTest<CartBloc, CartState>(
        'emits [CartLoading, CartError] when quantity is invalid',
        build: () => cartBloc,
        act: (bloc) => bloc.add(AddToCartEvent(testProduct, quantity: 0)),
        expect: () => [
          CartLoading(),
          CartError('Quantity must be greater than 0'),
        ],
        verify: (_) {
          verifyNever(() => mockCartRepository.addToCart(any(), quantity: any(named: 'quantity')));
        },
      );

      blocTest<CartBloc, CartState>(
        'emits [CartLoading, CartError] when quantity exceeds stock',
        build: () => cartBloc,
        act: (bloc) => bloc.add(AddToCartEvent(testProduct, quantity: 15)), // Changed to 15 since default stock is 10
        expect: () => [
          CartLoading(),
          CartError('Quantity cannot exceed available stock (${testProduct.stock})'),
        ],
        verify: (_) {
          verifyNever(() => mockCartRepository.addToCart(any(), quantity: any(named: 'quantity')));
        },
      );
    });

    group('RemoveFromCartEvent', () {
      blocTest<CartBloc, CartState>(
        'emits [CartLoading, CartLoaded] when item is removed from cart successfully',
        build: () {
          when(() => mockCartRepository.removeFromCart('1'))
              .thenAnswer((_) async {});
          when(() => mockCartRepository.getCartItems())
              .thenAnswer((_) async => <CartItem>[]);
          return cartBloc;
        },
        act: (bloc) => bloc.add(RemoveFromCartEvent('1')),
        expect: () => [
          CartLoading(),
          CartLoaded(
            items: <CartItem>[],
            totalAmount: 0.0,
            totalItemCount: 0,
          ),
        ],
        verify: (_) {
          verify(() => mockCartRepository.removeFromCart('1')).called(1);
          verify(() => mockCartRepository.getCartItems()).called(1);
        },
      );

      blocTest<CartBloc, CartState>(
        'emits [CartLoading, CartError] when removing from cart fails',
        build: () {
          when(() => mockCartRepository.removeFromCart('1'))
              .thenThrow(const CacheException('Failed to remove from cart'));
          return cartBloc;
        },
        act: (bloc) => bloc.add(RemoveFromCartEvent('1')),
        expect: () => [
          CartLoading(),
          CartError('Failed to remove from cart'),
        ],
      );
    });

    group('UpdateCartItemQuantityEvent', () {
      blocTest<CartBloc, CartState>(
        'emits [CartLoading, CartLoaded] when quantity is updated successfully',
        build: () {
          when(() => mockCartRepository.updateCartItemQuantity('1', 3))
              .thenAnswer((_) async {});
          when(() => mockCartRepository.getCartItems())
              .thenAnswer((_) async => [testCartItem.copyWith(quantity: 3)]);
          return cartBloc;
        },
        act: (bloc) => bloc.add(UpdateCartItemQuantityEvent('1', 3)),
        expect: () => [
          CartLoading(),
          CartLoaded(
            items: [testCartItem.copyWith(quantity: 3)],
            totalAmount: 32.97,
            totalItemCount: 3,
          ),
        ],
        verify: (_) {
          verify(() => mockCartRepository.updateCartItemQuantity('1', 3)).called(1);
          verify(() => mockCartRepository.getCartItems()).called(1);
        },
      );

      blocTest<CartBloc, CartState>(
        'emits [CartLoading, CartError] when quantity is invalid',
        build: () => cartBloc,
        act: (bloc) => bloc.add(UpdateCartItemQuantityEvent('1', 0)),
        expect: () => [
          CartLoading(),
          CartError('Quantity must be greater than 0'),
        ],
        verify: (_) {
          verifyNever(() => mockCartRepository.updateCartItemQuantity(any(), any()));
        },
      );

      blocTest<CartBloc, CartState>(
        'emits [CartLoading, CartError] when updating quantity fails',
        build: () {
          when(() => mockCartRepository.updateCartItemQuantity('1', 3))
              .thenThrow(const CacheException('Failed to update quantity'));
          return cartBloc;
        },
        act: (bloc) => bloc.add(UpdateCartItemQuantityEvent('1', 3)),
        expect: () => [
          CartLoading(),
          CartError('Failed to update quantity'),
        ],
      );
    });

    group('ClearCartEvent', () {
      blocTest<CartBloc, CartState>(
        'emits [CartLoading, CartLoaded] when cart is cleared successfully',
        build: () {
          when(() => mockCartRepository.clearCart())
              .thenAnswer((_) async {});
          when(() => mockCartRepository.getCartItems())
              .thenAnswer((_) async => <CartItem>[]);
          return cartBloc;
        },
        act: (bloc) => bloc.add(ClearCartEvent()),
        expect: () => [
          CartLoading(),
          CartLoaded(
            items: <CartItem>[],
            totalAmount: 0.0,
            totalItemCount: 0,
          ),
        ],
        verify: (_) {
          verify(() => mockCartRepository.clearCart()).called(1);
          verify(() => mockCartRepository.getCartItems()).called(1);
        },
      );

      blocTest<CartBloc, CartState>(
        'emits [CartLoading, CartError] when clearing cart fails',
        build: () {
          when(() => mockCartRepository.clearCart())
              .thenThrow(const CacheException('Failed to clear cart'));
          return cartBloc;
        },
        act: (bloc) => bloc.add(ClearCartEvent()),
        expect: () => [
          CartLoading(),
          CartError('Failed to clear cart'),
        ],
      );
    });
  });
}
