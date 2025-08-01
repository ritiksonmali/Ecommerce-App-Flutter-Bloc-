import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/dependency_injection.dart';
import '../../../core/utils/formatter.dart';
import '../../blocs/order/order_bloc.dart';
import '../../blocs/order/order_event.dart';
import '../../blocs/order/order_state.dart';
import '../../blocs/cart/cart_bloc.dart';
import '../../blocs/cart/cart_event.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/app_scaffold.dart';

class CheckoutPage extends StatelessWidget {
  final String shippingAddress;
  final String paymentMethod;

  const CheckoutPage({
    super.key,
    required this.shippingAddress,
    required this.paymentMethod,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<OrderBloc>()),
        BlocProvider(create: (_) => getIt<CartBloc>()),
      ],
      child: CheckoutView(
        shippingAddress: shippingAddress,
        paymentMethod: paymentMethod,
      ),
    );
  }
}

class CheckoutView extends StatefulWidget {
  final String shippingAddress;
  final String paymentMethod;

  const CheckoutView({
    super.key,
    required this.shippingAddress,
    required this.paymentMethod,
  });

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    _placeOrder();
  }

  void _placeOrder() {
    setState(() {
      isProcessing = true;
    });

    context.read<OrderBloc>().add(CreateOrderEvent(
      shippingAddress: widget.shippingAddress,
      paymentMethod: widget.paymentMethod,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Processing Order',
      showBackButton: !isProcessing,
      onBackPressed: isProcessing ? null : () => context.go('/cart'),
      body: BlocListener<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is OrderCreated) {
            // Clear cart
            context.read<CartBloc>().add(ClearCartEvent());
            
            // Show success and navigate to order details
            _showSuccessDialog(context, state.order.id);
          } else if (state is OrderError) {
            setState(() {
              isProcessing = false;
            });
            
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: BlocBuilder<OrderBloc, OrderState>(
          builder: (context, state) {
            if (state is OrderLoading || isProcessing) {
              return _buildProcessingView(context);
            } else if (state is OrderError) {
              return _buildErrorView(context, state.message);
            }
            
            return _buildProcessingView(context);
          },
        ),
      ),
    );
  }

  Widget _buildProcessingView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const LoadingWidget(),
          const SizedBox(height: 24),
          Text(
            'Processing your order...',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Text(
            'Please wait while we confirm your order',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32),
          // Payment processing animation
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.payment,
                  size: 48,
                  color: Colors.blue[600],
                ),
                const SizedBox(height: 16),
                Text(
                  'Payment Method: ${widget.paymentMethod}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Shipping to: ${Formatter.truncateText(widget.shippingAddress, 50)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 24),
            Text(
              'Order Failed',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => context.go('/cart'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[300],
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('Back to Cart'),
                ),
                ElevatedButton(
                  onPressed: _placeOrder,
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessDialog(BuildContext context, String orderId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle,
              size: 64,
              color: Colors.green,
            ),
            const SizedBox(height: 24),
            Text(
              'Order Placed Successfully!',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Your order ${Formatter.formatOrderId(orderId)} has been confirmed.',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'You will receive a confirmation email shortly.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.go('/');
            },
            child: const Text('Continue Shopping'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.go('/orders/$orderId');
            },
            child: const Text('View Order'),
          ),
        ],
      ),
    );
  }
}
