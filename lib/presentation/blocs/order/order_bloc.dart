import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/cart_repository.dart';
import '../../../core/exceptions/app_exceptions.dart';
import 'order_event.dart';
import 'order_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository _orderRepository;
  final CartRepository _cartRepository;

  OrderBloc(this._orderRepository, this._cartRepository) : super(OrderInitial()) {
    on<LoadOrdersEvent>(_onLoadOrders);
    on<CreateOrderEvent>(_onCreateOrder);
    on<LoadOrderDetailsEvent>(_onLoadOrderDetails);
    on<UpdateOrderStatusEvent>(_onUpdateOrderStatus);
  }

  Future<void> _onLoadOrders(LoadOrdersEvent event, Emitter<OrderState> emit) async {
    emit(OrderLoading());
    try {
      final orders = await _orderRepository.getOrders();
      emit(OrdersLoaded(orders));
    } on AppException catch (e) {
      emit(OrderError(e.message));
    } catch (e) {
      emit(OrderError('An unexpected error occurred'));
    }
  }

  Future<void> _onCreateOrder(CreateOrderEvent event, Emitter<OrderState> emit) async {
    emit(OrderLoading());
    try {
      final cartItems = await _cartRepository.getCartItems();
      
      if (cartItems.isEmpty) {
        emit(OrderError('Cart is empty'));
        return;
      }

      final order = await _orderRepository.createOrder(
        cartItems,
        event.shippingAddress,
        event.paymentMethod,
      );

      // Clear cart after successful order creation
      await _cartRepository.clearCart();
      
      emit(OrderCreated(order));
    } on AppException catch (e) {
      emit(OrderError(e.message));
    } catch (e) {
      emit(OrderError('Failed to create order'));
    }
  }

  Future<void> _onLoadOrderDetails(
    LoadOrderDetailsEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());
    try {
      final order = await _orderRepository.getOrderById(event.orderId);
      emit(OrderDetailsLoaded(order));
    } on AppException catch (e) {
      emit(OrderError(e.message));
    } catch (e) {
      emit(OrderError('An unexpected error occurred'));
    }
  }

  Future<void> _onUpdateOrderStatus(
    UpdateOrderStatusEvent event,
    Emitter<OrderState> emit,
  ) async {
    try {
      await _orderRepository.updateOrderStatus(event.orderId, event.status);
      emit(OrderStatusUpdated('Order status updated successfully'));
      
      // Reload orders to show updated status
      add(LoadOrdersEvent());
    } on AppException catch (e) {
      emit(OrderError(e.message));
    } catch (e) {
      emit(OrderError('Failed to update order status'));
    }
  }
}