import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Widget? drawer;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final PreferredSizeWidget? bottom;

  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.drawer,
    this.showBackButton = true,
    this.onBackPressed,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final bool canPop = context.canPop();
    final String currentPath = GoRouterState.of(context).uri.path;
    final bool isDashboard = currentPath == '/';
    final bool isMainRoute = currentPath == '/' || 
                            currentPath == '/orders' || 
                            currentPath == '/profile';

    // Don't show back button on main routes (dashboard, orders, profile)
    final bool shouldShowBackButton = showBackButton && 
                                    !isMainRoute && 
                                    (currentPath.startsWith('/products') || 
                                     currentPath.startsWith('/cart') || 
                                     currentPath.startsWith('/orders/'));

    return PopScope(
      canPop: isDashboard,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !isDashboard) {
          if (onBackPressed != null) {
            onBackPressed!();
          } else if (canPop) {
            context.pop();
          } else {
            context.go('/');
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          centerTitle: true,
          elevation: 0,
          leading: shouldShowBackButton
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    if (onBackPressed != null) {
                      onBackPressed!();
                    } else if (canPop) {
                      context.pop();
                    } else {
                      context.go('/');
                    }
                  },
                )
              : null,
          actions: actions,
          bottom: bottom,
        ),
        body: body,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: bottomNavigationBar,
        drawer: drawer,
      ),
    );
  }
}
