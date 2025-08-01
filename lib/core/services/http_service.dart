import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../exceptions/app_exceptions.dart';
import 'token_storage_service.dart';

class HttpService {
  late final Dio _dio;
  late final TokenStorageService _tokenStorage;

  HttpService({TokenStorageService? tokenStorage}) {
    _tokenStorage = tokenStorage ?? TokenStorageService();
    
    _dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      headers: ApiConfig.headers,
      connectTimeout: Duration(milliseconds: ApiConfig.connectTimeout),
      receiveTimeout: Duration(milliseconds: ApiConfig.receiveTimeout),
      followRedirects: true,
      validateStatus: (status) {
        return status != null && status < 500;
      },
    ));

    // Add logging interceptor
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      requestHeader: true,
      responseHeader: false,
      error: true,
    ));

    // Add JWT authentication interceptor
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Skip auth for login, signup, and refresh token endpoints
        final authSkipPaths = [ApiConfig.login, ApiConfig.signup, ApiConfig.refreshToken];
        final isAuthEndpoint = authSkipPaths.any((path) => options.path.contains(path));
        
        if (!isAuthEndpoint) {
          final accessToken = await _tokenStorage.getAccessToken();
          if (accessToken != null && accessToken.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $accessToken';
            print('🔐 HttpService: Added Bearer token to request: ${options.path}');
          }
        }
        
        handler.next(options);
      },
      onError: (error, handler) async {
        // Handle 401 Unauthorized - try to refresh token
        if (error.response?.statusCode == 401) {
          print('🔄 HttpService: Received 401, attempting token refresh');
          
          final refreshToken = await _tokenStorage.getRefreshToken();
          if (refreshToken != null) {
            try {
              // Try to refresh the token
              final refreshResponse = await _dio.post(
                ApiConfig.refreshToken,
                data: {'refreshToken': refreshToken},
                options: Options(
                  headers: {'Authorization': null}, // Remove auth header for refresh
                ),
              );
              
              if (refreshResponse.statusCode == 200) {
                final newAccessToken = refreshResponse.data['access_token'] as String?;
                final newRefreshToken = refreshResponse.data['refresh_token'] as String?;
                
                if (newAccessToken != null) {
                  await _tokenStorage.storeAccessToken(newAccessToken);
                  if (newRefreshToken != null) {
                    await _tokenStorage.storeRefreshToken(newRefreshToken);
                  }
                  
                  // Retry the original request with new token
                  final originalRequest = error.requestOptions;
                  originalRequest.headers['Authorization'] = 'Bearer $newAccessToken';
                  
                  print('✅ HttpService: Token refreshed, retrying original request');
                  final response = await _dio.fetch(originalRequest);
                  return handler.resolve(response);
                }
              }
            } catch (refreshError) {
              print('❌ HttpService: Token refresh failed: $refreshError');
              await _tokenStorage.clearTokens();
            }
          }
        }
        
        handler.next(error);
      },
      onResponse: (response, handler) {
        print('✅ HttpService: Response received: ${response.statusCode} for ${response.requestOptions.path}');
        handler.next(response);
      },
    ));
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw ServerException('Unexpected error occurred: $e');
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw ServerException('Unexpected error occurred: $e');
    }
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw ServerException('Unexpected error occurred: $e');
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw ServerException('Unexpected error occurred: $e');
    }
  }

  AppException _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException('Connection timeout. Please check your internet connection.');
      
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = error.response?.data?['message'] ?? 'Unknown error occurred';
        
        switch (statusCode) {
          case 400:
            return BadRequestException(message);
          case 401:
            return UnauthorizedException('Authentication required');
          case 403:
            return ForbiddenException('Access denied');
          case 404:
            return ProductNotFoundException();
          case 500:
          case 502:
          case 503:
            return ServerException('Server error. Please try again later.');
          default:
            return ServerException('Error $statusCode: $message');
        }
      
      case DioExceptionType.cancel:
        return NetworkException('Request was cancelled');
      
      case DioExceptionType.connectionError:
        return NetworkException('No internet connection. Please check your network settings.');
      
      case DioExceptionType.unknown:
      default:
        return ServerException('An unexpected error occurred: ${error.message}');
    }
  }
}
