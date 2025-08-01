import '../models/user.dart';
import '../models/auth_response.dart';
import '../datasources/auth_data_source.dart';
import '../../core/exceptions/app_exceptions.dart';
import '../../core/services/token_storage_service.dart';
import 'dart:convert';

abstract class AuthRepository {
  Future<AuthResponse> login({required String email, required String password});
  Future<AuthResponse> signup({required String name, required String email, required String password, String? avatar});
  Future<User> getProfile();
  Future<void> logout();
  Future<bool> isLoggedIn();
  Future<User?> getCurrentUser();
  Future<AuthResponse> refreshToken(String refreshToken);
  Future<User> updateProfile({String? name, String? email, String? avatar});
  Future<void> deleteAccount();
}

class AuthRepositoryImpl implements AuthRepository {
  final AuthDataSource _dataSource;
  final TokenStorageService _tokenStorage;

  AuthRepositoryImpl(this._dataSource, this._tokenStorage);

  @override
  Future<AuthResponse> login({required String email, required String password}) async {
    try {
      if (email.trim().isEmpty) {
        throw const ValidationException('Email cannot be empty', errors: {'email': 'Email cannot be empty'});
      }
      if (password.trim().isEmpty) {
        throw const ValidationException('Password cannot be empty', errors: {'password': 'Password cannot be empty'});
      }
      if (!_isValidEmail(email)) {
        throw const ValidationException('Please enter a valid email address', errors: {'email': 'Please enter a valid email address'});
      }

      final loginRequest = LoginRequest(email: email.trim(), password: password);
      final authResponse = await _dataSource.login(loginRequest);
      
      return authResponse;
    } on AppException {
      rethrow;
    } catch (e) {
      throw ServerException('Login failed: ${e.toString()}');
    }
  }

  @override
  Future<AuthResponse> signup({required String name, required String email, required String password, String? avatar}) async {
    try {
      Map<String, String> validationErrors = {};
      
      if (name.trim().isEmpty) {
        validationErrors['name'] = 'Name cannot be empty';
      }
      if (email.trim().isEmpty) {
        validationErrors['email'] = 'Email cannot be empty';
      } else if (!_isValidEmail(email)) {
        validationErrors['email'] = 'Please enter a valid email address';
      }
      if (password.trim().isEmpty) {
        validationErrors['password'] = 'Password cannot be empty';
      } else if (password.length < 6) {
        validationErrors['password'] = 'Password must be at least 6 characters long';
      }
      
      if (validationErrors.isNotEmpty) {
        throw ValidationException.fields(validationErrors);
      }

      final signupRequest = SignupRequest(
        name: name.trim(),
        email: email.trim(),
        password: password,
        avatar: avatar?.isNotEmpty == true ? avatar! : 'https://via.placeholder.com/150',
      );
      
      await _dataSource.signup(signupRequest);
      
      // Return a mock AuthResponse since signup typically returns a User
      // In a real implementation, the API would return tokens directly
      return AuthResponse(
        access_token: 'temp_token', // This should come from the API
        refresh_token: 'temp_refresh', // This should come from the API
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw ServerException('Signup failed: ${e.toString()}');
    }
  }

  @override
  Future<User> getProfile() async {
    try {
      final user = await _dataSource.getProfile();
      
      // Update stored user data
      await _tokenStorage.storeUserData(json.encode(user.toJson()));
      
      return user;
    } on AppException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to get profile: ${e.toString()}');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dataSource.logout();
    } catch (e) {
      // Even if logout fails on server, clear local data
      await _tokenStorage.clearTokens();
      throw ServerException('Logout failed: ${e.toString()}');
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    return await _tokenStorage.isLoggedIn();
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      final userData = await _tokenStorage.getUserData();
      if (userData != null) {
        final userJson = json.decode(userData) as Map<String, dynamic>;
        return User.fromJson(userJson);
      }
      return null;
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  @override
  Future<AuthResponse> refreshToken(String refreshToken) async {
    try {
      final authResponse = await _dataSource.refreshToken(refreshToken);
      return authResponse;
    } catch (e) {
      print('Token refresh failed: $e');
      await _tokenStorage.clearTokens();
      throw UnauthorizedException('Token refresh failed');
    }
  }

  @override
  Future<User> updateProfile({String? name, String? email, String? avatar}) async {
    try {
      Map<String, String> validationErrors = {};
      
      if (email != null && email.trim().isNotEmpty && !_isValidEmail(email)) {
        validationErrors['email'] = 'Please enter a valid email address';
      }
      
      if (validationErrors.isNotEmpty) {
        throw ValidationException.fields(validationErrors);
      }

      // For now, get current user and update fields
      // In a real implementation, this would call an API endpoint
      final currentUser = await getCurrentUser();
      if (currentUser == null) {
        throw UnauthorizedException('User not authenticated');
      }
      
      final updatedUser = User(
        id: currentUser.id,
        name: name?.trim() ?? currentUser.name,
        email: email?.trim() ?? currentUser.email,
        avatar: avatar ?? currentUser.avatar,
      );
      
      // Store updated user data
      await _tokenStorage.storeUserData(json.encode(updatedUser.toJson()));
      
      return updatedUser;
    } on AppException {
      rethrow;
    } catch (e) {
      throw ServerException('Profile update failed: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      // In a real implementation, this would call an API endpoint
      // For now, just clear local data
      await _tokenStorage.clearTokens();
    } catch (e) {
      throw ServerException('Account deletion failed: ${e.toString()}');
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}
