import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/cart_repository.dart';
import '../../../core/exceptions/app_exceptions.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository _repository;

  CartBloc(this._repository) : super(CartInitial()) {
    on<LoadCartEvent>(_onLoadCart);
    on<AddToCartEvent>(_onAddToCart);
    on<UpdateCartItemQuantityEvent>(_onUpdateCartItemQuantity);
    on<RemoveFromCartEvent>(_onRemoveFromCart);
    on<ClearCartEvent>(_onClearCart);
  }

  Future<void> _onLoadCart(LoadCartEvent event, Emitter<CartState> emit) async {
    emit(CartLoading());
    try {
      final items = await _repository.getCartItems();
      final totalAmount = await _repository.getTotalAmount();
      final totalItemCount = await _repository.getTotalItemCount();
      
      emit(CartLoaded(
        items: items,
        totalAmount: totalAmount,
        totalItemCount: totalItemCount,
      ));
    } on AppException catch (e) {
      emit(CartError(e.message));
    } catch (e) {
      emit(CartError('An unexpected error occurred'));
    }
  }

  Future<void> _onAddToCart(AddToCartEvent event, Emitter<CartState> emit) async {
    try {
      await _repository.addToCart(
        event.product,
        quantity: event.quantity,
        selectedSize: event.selectedSize,
        selectedColor: event.selectedColor,
      );
      
      emit(CartItemAdded('${event.product.name} added to cart'));
      
      // Reload cart to show updated state
      add(LoadCartEvent());
    } on AppException catch (e) {
      emit(CartError(e.message));
    } catch (e) {
      emit(CartError('Failed to add item to cart'));
    }
  }

  Future<void> _onUpdateCartItemQuantity(
    UpdateCartItemQuantityEvent event,
    Emitter<CartState> emit,
  ) async {
    try {
      await _repository.updateCartItemQuantity(event.itemId, event.quantity);
      add(LoadCartEvent());
    } on AppException catch (e) {
      emit(CartError(e.message));
    } catch (e) {
      emit(CartError('Failed to update cart item'));
    }
  }

  Future<void> _onRemoveFromCart(
    RemoveFromCartEvent event,
    Emitter<CartState> emit,
  ) async {
    try {
      await _repository.removeFromCart(event.itemId);
      add(LoadCartEvent());
    } on AppException catch (e) {
      emit(CartError(e.message));
    } catch (e) {
      emit(CartError('Failed to remove item from cart'));
    }
  }

  Future<void> _onClearCart(ClearCartEvent event, Emitter<CartState> emit) async {
    try {
      await _repository.clearCart();
      emit(CartLoaded(items: [], totalAmount: 0.0, totalItemCount: 0));
    } on AppException catch (e) {
      emit(CartError(e.message));
    } catch (e) {
      emit(CartError('Failed to clear cart'));
    }
  }
}