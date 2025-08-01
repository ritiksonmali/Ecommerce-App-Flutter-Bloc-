import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ecommerce_bloc/presentation/blocs/order/order_bloc.dart';
import 'package:ecommerce_bloc/presentation/blocs/order/order_event.dart';
import 'package:ecommerce_bloc/presentation/blocs/order/order_state.dart';
import 'package:ecommerce_bloc/data/repositories/order_repository.dart';
import 'package:ecommerce_bloc/data/repositories/cart_repository.dart';
import 'package:ecommerce_bloc/data/models/order.dart';
import 'package:ecommerce_bloc/data/models/cart_item.dart';
import 'package:ecommerce_bloc/core/exceptions/app_exceptions.dart';

class MockOrderRepository extends Mock implements OrderRepository {}
class MockCartRepository extends Mock implements CartRepository {}

void main() {
  late OrderBloc orderBloc;
  late MockOrderRepository mockOrderRepository;
  late MockCartRepository mockCartRepository;

  setUp(() {
    mockOrderRepository = MockOrderRepository();
    mockCartRepository = MockCartRepository();
    orderBloc = OrderBloc(mockOrderRepository, mockCartRepository);
  });

  tearDown(() {
    orderBloc.close();
  });

  group('OrderBloc', () {
    const testCartItem = CartItem(
      id: '1',
      productId: 1,
      productName: 'Test Product',
      productPrice: 10.99,
      productImageUrl: 'https://example.com/image.jpg',
      quantity: 2,
    );

    final testOrder = Order(
      id: '1',
      items: [testCartItem],
      totalAmount: 21.98,
      status: OrderStatus.pending,
      shippingAddress: 'Test Address',
      paymentMethod: 'Credit Card',
      createdAt: DateTime.parse('2024-01-01T00:00:00.000Z'),
    );

    final testOrders = [testOrder];

    test('initial state is OrderInitial', () {
      expect(orderBloc.state, OrderInitial());
    });

    group('LoadOrdersEvent', () {
      blocTest<OrderBloc, OrderState>(
        'emits [OrderLoading, OrdersLoaded] when orders are loaded successfully',
        build: () {
          when(() => mockOrderRepository.getOrders())
              .thenAnswer((_) async => testOrders);
          return orderBloc;
        },
        act: (bloc) => bloc.add(LoadOrdersEvent()),
        expect: () => [
          OrderLoading(),
          OrdersLoaded(testOrders),
        ],
        verify: (_) {
          verify(() => mockOrderRepository.getOrders()).called(1);
        },
      );

      blocTest<OrderBloc, OrderState>(
        'emits [OrderLoading, OrdersLoaded] with empty list when no orders',
        build: () {
          when(() => mockOrderRepository.getOrders())
              .thenAnswer((_) async => <Order>[]);
          return orderBloc;
        },
        act: (bloc) => bloc.add(LoadOrdersEvent()),
        expect: () => [
          OrderLoading(),
          OrdersLoaded(<Order>[]),
        ],
      );

      blocTest<OrderBloc, OrderState>(
        'emits [OrderLoading, OrderError] when loading orders fails',
        build: () {
          when(() => mockOrderRepository.getOrders())
              .thenThrow(const CacheException('Failed to load orders'));
          return orderBloc;
        },
        act: (bloc) => bloc.add(LoadOrdersEvent()),
        expect: () => [
          OrderLoading(),
          OrderError('Failed to load orders'),
        ],
      );
    });

    group('LoadOrderDetailsEvent', () {
      blocTest<OrderBloc, OrderState>(
        'emits [OrderLoading, OrderDetailsLoaded] when order details are loaded successfully',
        build: () {
          when(() => mockOrderRepository.getOrderById('1'))
              .thenAnswer((_) async => testOrder);
          return orderBloc;
        },
        act: (bloc) => bloc.add(LoadOrderDetailsEvent('1')),
        expect: () => [
          OrderLoading(),
          OrderDetailsLoaded(testOrder),
        ],
        verify: (_) {
          verify(() => mockOrderRepository.getOrderById('1')).called(1);
        },
      );

      blocTest<OrderBloc, OrderState>(
        'emits [OrderLoading, OrderError] when order is not found',
        build: () {
          when(() => mockOrderRepository.getOrderById('1'))
              .thenThrow(const OrderNotFoundException());
          return orderBloc;
        },
        act: (bloc) => bloc.add(LoadOrderDetailsEvent('1')),
        expect: () => [
          OrderLoading(),
          OrderError('Order not found'),
        ],
      );

      blocTest<OrderBloc, OrderState>(
        'emits [OrderLoading, OrderError] when loading order details fails',
        build: () {
          when(() => mockOrderRepository.getOrderById('1'))
              .thenThrow(const CacheException('Failed to load order details'));
          return orderBloc;
        },
        act: (bloc) => bloc.add(LoadOrderDetailsEvent('1')),
        expect: () => [
          OrderLoading(),
          OrderError('Failed to load order details'),
        ],
      );
    });

    group('CreateOrderEvent', () {
      blocTest<OrderBloc, OrderState>(
        'emits [OrderLoading, OrderCreated] when order is created successfully',
        build: () {
          when(() => mockCartRepository.getCartItems())
              .thenAnswer((_) async => [testCartItem]);
          when(() => mockOrderRepository.createOrder([testCartItem], 'Test Address', 'Credit Card'))
              .thenAnswer((_) async => testOrder);
          when(() => mockCartRepository.clearCart())
              .thenAnswer((_) async {});
          return orderBloc;
        },
        act: (bloc) => bloc.add(CreateOrderEvent(
          shippingAddress: 'Test Address',
          paymentMethod: 'Credit Card',
        )),
        expect: () => [
          OrderLoading(),
          OrderCreated(testOrder),
        ],
        verify: (_) {
          verify(() => mockCartRepository.getCartItems()).called(1);
          verify(() => mockOrderRepository.createOrder([testCartItem], 'Test Address', 'Credit Card')).called(1);
          verify(() => mockCartRepository.clearCart()).called(1);
        },
      );

      blocTest<OrderBloc, OrderState>(
        'emits [OrderLoading, OrderError] when creating order fails',
        build: () {
          when(() => mockCartRepository.getCartItems())
              .thenAnswer((_) async => [testCartItem]);
          when(() => mockOrderRepository.createOrder([testCartItem], 'Test Address', 'Credit Card'))
              .thenThrow(const CacheException('Failed to create order'));
          return orderBloc;
        },
        act: (bloc) => bloc.add(CreateOrderEvent(
          shippingAddress: 'Test Address',
          paymentMethod: 'Credit Card',
        )),
        expect: () => [
          OrderLoading(),
          OrderError('Failed to create order'),
        ],
      );

      blocTest<OrderBloc, OrderState>(
        'emits [OrderLoading, OrderError] when cart is empty',
        build: () {
          when(() => mockCartRepository.getCartItems())
              .thenAnswer((_) async => <CartItem>[]);
          return orderBloc;
        },
        act: (bloc) => bloc.add(CreateOrderEvent(
          shippingAddress: 'Test Address',
          paymentMethod: 'Credit Card',
        )),
        expect: () => [
          OrderLoading(),
          OrderError('Cart is empty'),
        ],
        verify: (_) {
          verify(() => mockCartRepository.getCartItems()).called(1);
          verifyNever(() => mockOrderRepository.createOrder(any(), any(), any()));
          verifyNever(() => mockCartRepository.clearCart());
        },
      );
    });

    group('UpdateOrderStatusEvent', () {
      blocTest<OrderBloc, OrderState>(
        'emits [OrderLoading, OrderStatusUpdated] when order status is updated successfully',
        build: () {
          when(() => mockOrderRepository.updateOrderStatus('1', OrderStatus.shipped))
              .thenAnswer((_) async {});
          return orderBloc;
        },
        act: (bloc) => bloc.add(UpdateOrderStatusEvent('1', OrderStatus.shipped)),
        expect: () => [
          OrderLoading(),
          OrderStatusUpdated('Order status updated successfully'),
        ],
        verify: (_) {
          verify(() => mockOrderRepository.updateOrderStatus('1', OrderStatus.shipped)).called(1);
        },
      );

      blocTest<OrderBloc, OrderState>(
        'emits [OrderLoading, OrderError] when updating order status fails',
        build: () {
          when(() => mockOrderRepository.updateOrderStatus('1', OrderStatus.shipped))
              .thenThrow(const CacheException('Failed to update order status'));
          return orderBloc;
        },
        act: (bloc) => bloc.add(UpdateOrderStatusEvent('1', OrderStatus.shipped)),
        expect: () => [
          OrderLoading(),
          OrderError('Failed to update order status'),
        ],
      );
    });
  });
}
