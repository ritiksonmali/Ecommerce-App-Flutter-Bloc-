import 'package:ecommerce_bloc/data/models/product.dart';
import 'package:ecommerce_bloc/presentation/pages/dashboard/dashboard_page.dart';
import 'package:ecommerce_bloc/presentation/pages/products/product_page.dart';
import 'package:ecommerce_bloc/presentation/pages/products/product_details_page.dart';
import 'package:ecommerce_bloc/presentation/pages/cart/cart_page.dart';
import 'package:ecommerce_bloc/presentation/pages/checkout/checkout_page.dart';
import 'package:ecommerce_bloc/presentation/pages/order/order_page.dart';
import 'package:ecommerce_bloc/presentation/pages/order/order_details_page.dart';
import 'package:ecommerce_bloc/presentation/pages/profile/profile_page.dart';
import 'package:ecommerce_bloc/presentation/pages/auth/login_page.dart';
import 'package:ecommerce_bloc/presentation/pages/auth/signup_page.dart';
import 'package:ecommerce_bloc/presentation/widgets/main_shell.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

class AppRouter {
  static const String dashboard = '/dashboard';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String products = '/products';
  static const String productDetails = '/products/:productId';
  static const String cart = '/cart';
  static const String checkout = '/cart/checkout';
  static const String orders = '/orders';
  static const String orderDetails = '/orders/:orderId';
  static const String profile = '/profile';

  static final GoRouter router = GoRouter(
    initialLocation: login,
    routes: [
      // Authentication Routes (outside shell)
      GoRoute(
        path: login,
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: signup,
        name: 'signup',
        builder: (context, state) => const SignupPage(),
      ),
      
      // Protected Routes with Shell (bottom navigation)
      ShellRoute(
        builder: (context, state, child) {
          return MainShell(
            location: state.uri.toString(),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: dashboard,
            name: 'dashboard',
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: orders,
            name: 'orders',
            builder: (context, state) => const OrderPage(),
          ),
          GoRoute(
            path: profile,
            name: 'profile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),
      // Routes outside the shell (no bottom navigation)
      GoRoute(
        path: products,
        name: 'products',
        builder: (context, state) {
          final categoryStr = state.uri.queryParameters['category'];
          final category = categoryStr != null ? int.tryParse(categoryStr) : null;
          return ProductPage(category: category);
        },
      ),
      GoRoute(
        path: productDetails,
        name: 'productDetails',
        builder: (context, state) {
          final productIdStr = state.pathParameters['productId']!;
          final productId = int.parse(productIdStr);
          final product = state.extra as Product?;
          return ProductDetailsPage(
            productId: productId,
            product: product,
          );
        },
      ),
      GoRoute(
        path: cart,
        name: 'cart',
        builder: (context, state) => const CartPage(),
      ),
      GoRoute(
        path: checkout,
        name: 'checkout',
        builder: (context, state) {
          final extra = state.extra as Map<String, String>?;
          return CheckoutPage(
            shippingAddress: extra?['address'] ?? '',
            paymentMethod: extra?['paymentMethod'] ?? '',
          );
        },
      ),
      GoRoute(
        path: orderDetails,
        name: 'orderDetails',
        builder: (context, state) {
          final orderId = state.pathParameters['orderId']!;
          return OrderDetailsPage(orderId: orderId);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.uri.toString(),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(login),
              child: const Text('Go to Login'),
            ),
          ],
        ),
      ),
    ),
  );
}
