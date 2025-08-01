import 'package:ecommerce_bloc/data/datasources/cart_data_source.dart';
import 'package:ecommerce_bloc/data/datasources/order_data_source.dart';
import 'package:ecommerce_bloc/data/datasources/product_data_source.dart';
import 'package:ecommerce_bloc/data/datasources/auth_data_source.dart';
import 'package:ecommerce_bloc/data/repositories/cart_repository.dart';
import 'package:ecommerce_bloc/data/repositories/order_repository.dart';
import 'package:ecommerce_bloc/data/repositories/product_repository.dart';
import 'package:ecommerce_bloc/data/repositories/auth_repository.dart';
import 'package:ecommerce_bloc/presentation/blocs/cart/cart_bloc.dart';
import 'package:ecommerce_bloc/presentation/blocs/order/order_bloc.dart';
import 'package:ecommerce_bloc/presentation/blocs/product/product_bloc.dart';
import 'package:ecommerce_bloc/presentation/blocs/auth/auth_bloc.dart';
import 'package:ecommerce_bloc/core/theme/theme_manager.dart';
import 'package:ecommerce_bloc/core/services/http_service.dart';
import 'package:ecommerce_bloc/core/services/token_storage_service.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

Future<void> setupDependencyInjection() async {
  // Theme Manager
  getIt.registerLazySingleton<ThemeManager>(() => ThemeManager());
  
  // Load theme preferences
  await getIt<ThemeManager>().loadTheme();

  // Core Services
  getIt.registerLazySingleton<TokenStorageService>(() => TokenStorageService());
  getIt.registerLazySingleton<HttpService>(() => HttpService(tokenStorage: getIt<TokenStorageService>()));

  // Data Sources
  // Use ApiProductDataSource for real API integration
  // Switch to MockProductDataSource for testing/development
  getIt.registerLazySingleton<ProductDataSource>(() {
    print('🚀 Registering ApiProductDataSource for real API data');
    return ApiProductDataSource(getIt<HttpService>());
  });
  // getIt.registerLazySingleton<ProductDataSource>(() => MockProductDataSource());
  
  getIt.registerLazySingleton<CartDataSource>(() => LocalCartDataSource());
  getIt.registerLazySingleton<OrderDataSource>(() => LocalOrderDataSource());
  getIt.registerLazySingleton<AuthDataSource>(() => ApiAuthDataSource(
    getIt<HttpService>(),
    getIt<TokenStorageService>(),
  ));

  // Repositories
  getIt.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(getIt<ProductDataSource>()),
  );
  getIt.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(getIt<CartDataSource>()),
  );
  getIt.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(getIt<OrderDataSource>()),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      getIt<AuthDataSource>(),
      getIt<TokenStorageService>(),
    ),
  );

  // Blocs
  getIt.registerFactory(() => ProductBloc(getIt<ProductRepository>()));
  getIt.registerFactory(() => CartBloc(getIt<CartRepository>()));
  getIt.registerFactory(() => OrderBloc(
    getIt<OrderRepository>(),
    getIt<CartRepository>(),
  ));
  getIt.registerFactory(() => AuthBloc(
    authRepository: getIt<AuthRepository>(),
    tokenStorage: getIt<TokenStorageService>(),
  ));
}
