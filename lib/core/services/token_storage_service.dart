import 'package:shared_preferences/shared_preferences.dart';

class TokenStorageService {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userDataKey = 'user_data';

  // Store access token
  Future<void> storeAccessToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, token);
    print('🔑 TokenStorage: Access token stored');
  }

  // Store refresh token
  Future<void> storeRefreshToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_refreshTokenKey, token);
    print('🔑 TokenStorage: Refresh token stored');
  }

  // Get access token
  Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_accessTokenKey);
    if (token != null) {
      print('🔑 TokenStorage: Access token retrieved');
    }
    return token;
  }

  // Get refresh token
  Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_refreshTokenKey);
    if (token != null) {
      print('🔑 TokenStorage: Refresh token retrieved');
    }
    return token;
  }

  // Store user data
  Future<void> storeUserData(String userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userDataKey, userData);
    print('👤 TokenStorage: User data stored');
  }

  // Get user data
  Future<String?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userDataKey);
    if (userData != null) {
      print('👤 TokenStorage: User data retrieved');
    }
    return userData;
  }

  // Clear all tokens and user data
  Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userDataKey);
    print('🧹 TokenStorage: All tokens and user data cleared');
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final accessToken = await getAccessToken();
    final isLoggedIn = accessToken != null && accessToken.isNotEmpty;
    print('🔍 TokenStorage: User logged in status: $isLoggedIn');
    return isLoggedIn;
  }
}
