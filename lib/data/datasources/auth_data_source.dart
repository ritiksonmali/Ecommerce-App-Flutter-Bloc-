import '../models/user.dart';
import '../models/auth_response.dart';
import '../../core/services/http_service.dart';
import '../../core/config/api_config.dart';
import '../../core/services/token_storage_service.dart';

abstract class AuthDataSource {
  Future<AuthResponse> login(LoginRequest request);
  Future<User> signup(SignupRequest request);
  Future<AuthResponse> refreshToken(String refreshToken);
  Future<User> getProfile();
  Future<void> logout();
}

class ApiAuthDataSource implements AuthDataSource {
  final HttpService _httpService;
  final TokenStorageService _tokenStorage;

  ApiAuthDataSource(this._httpService, this._tokenStorage);

  @override
  Future<AuthResponse> login(LoginRequest request) async {
    print('🔐 AuthDataSource: Attempting login for ${request.email}');
    final response = await _httpService.post(
      ApiConfig.login,
      data: request.toJson(),
    );
    
    final authResponse = AuthResponse.fromJson(response.data as Map<String, dynamic>);
    
    // Store tokens
    await _tokenStorage.storeAccessToken(authResponse.access_token);
    await _tokenStorage.storeRefreshToken(authResponse.refresh_token);
    
    print('✅ AuthDataSource: Login successful, tokens stored');
    return authResponse;
  }

  @override
  Future<User> signup(SignupRequest request) async {
    print('📝 AuthDataSource: Attempting signup for ${request.email}');
    final response = await _httpService.post(
      ApiConfig.signup,
      data: request.toJson(),
    );
    
    final user = User.fromJson(response.data as Map<String, dynamic>);
    print('✅ AuthDataSource: Signup successful for user: ${user.name}');
    return user;
  }

  @override
  Future<AuthResponse> refreshToken(String refreshToken) async {
    print('🔄 AuthDataSource: Refreshing access token');
    final response = await _httpService.post(
      ApiConfig.refreshToken,
      data: RefreshTokenRequest(refreshToken: refreshToken).toJson(),
    );
    
    final authResponse = AuthResponse.fromJson(response.data as Map<String, dynamic>);
    
    // Store new tokens
    await _tokenStorage.storeAccessToken(authResponse.access_token);
    await _tokenStorage.storeRefreshToken(authResponse.refresh_token);
    
    print('✅ AuthDataSource: Token refresh successful');
    return authResponse;
  }

  @override
  Future<User> getProfile() async {
    print('👤 AuthDataSource: Fetching user profile');
    final response = await _httpService.get(ApiConfig.profile);
    final user = User.fromJson(response.data as Map<String, dynamic>);
    print('✅ AuthDataSource: Profile fetched for user: ${user.name}');
    return user;
  }

  @override
  Future<void> logout() async {
    print('🚪 AuthDataSource: Logging out user');
    await _tokenStorage.clearTokens();
    print('✅ AuthDataSource: Logout successful, tokens cleared');
  }
}
