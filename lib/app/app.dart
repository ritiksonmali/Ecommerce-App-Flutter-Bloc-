import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import '../core/di/dependency_injection.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_manager.dart' hide ThemeMode;
import '../presentation/blocs/product/product_bloc.dart';
import '../presentation/blocs/cart/cart_bloc.dart';
import '../presentation/blocs/order/order_bloc.dart';
import '../presentation/blocs/auth/auth_bloc.dart';
import '../presentation/blocs/auth/auth_event.dart';
import 'router/app_router.dart';

class EcommerceApp extends StatelessWidget {
  const EcommerceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ThemeManager>(
      create: (_) => getIt<ThemeManager>(),
      child: Consumer<ThemeManager>(
        builder: (context, themeManager, _) {
          return MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>(
                create: (context) => getIt<AuthBloc>()..add(CheckAuthStatusEvent()),
              ),
              BlocProvider<ProductBloc>(
                create: (context) => getIt<ProductBloc>(),
              ),
              BlocProvider<CartBloc>(
                create: (context) => getIt<CartBloc>(),
              ),
              BlocProvider<OrderBloc>(
                create: (context) => getIt<OrderBloc>(),
              ),
            ],
            child: MaterialApp.router(
              title: 'SR Mart',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeManager.isDarkMode 
                  ? ThemeMode.dark 
                  : themeManager.isLightMode 
                      ? ThemeMode.light 
                      : ThemeMode.system,
              routerConfig: AppRouter.router,
            ),
          );
        },
      ),
    );
  }
}