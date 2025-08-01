import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/exceptions/app_exceptions.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../core/services/token_storage_service.dart';
import '../../../data/models/user.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  final TokenStorageService _tokenStorage;

  AuthBloc({
    required AuthRepository authRepository,
    required TokenStorageService tokenStorage,
  })  : _authRepository = authRepository,
        _tokenStorage = tokenStorage,
        super(AuthInitial()) {
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<LoginEvent>(_onLogin);
    on<SignupEvent>(_onSignup);
    on<LogoutEvent>(_onLogout);
    on<RefreshTokenEvent>(_onRefreshToken);
    on<UpdateUserEvent>(_onUpdateUser);
    on<DeleteAccountEvent>(_onDeleteAccount);
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(AuthLoading());
      
      // Check if we have stored tokens
      final accessToken = await _tokenStorage.getAccessToken();
      final userData = await _tokenStorage.getUserData();
      
      if (accessToken != null && userData != null) {
        // Try to validate the token by making a profile request
        try {
          final user = await _authRepository.getProfile();
          emit(AuthAuthenticated(user: user, accessToken: accessToken));
        } catch (e) {
          // Token might be expired, try to refresh
          try {
            final refreshToken = await _tokenStorage.getRefreshToken();
            if (refreshToken != null) {
              final authResponse = await _authRepository.refreshToken(refreshToken);
              final user = await _authRepository.getProfile();
              emit(AuthAuthenticated(user: user, accessToken: authResponse.access_token));
            } else {
              await _tokenStorage.clearTokens();
              emit(AuthUnauthenticated());
            }
          } catch (refreshError) {
            await _tokenStorage.clearTokens();
            emit(AuthUnauthenticated());
          }
        }
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthError(message: 'Failed to check authentication status: ${e.toString()}'));
    }
  }

  Future<void> _onLogin(
    LoginEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(AuthLoading());
      
      final authResponse = await _authRepository.login(
        email: event.email,
        password: event.password,
      );
      
      // Get user profile after successful login
      final user = await _authRepository.getProfile();
      
      emit(AuthAuthenticated(
        user: user,
        accessToken: authResponse.access_token,
      ));
    } on ValidationException catch (e) {
      emit(AuthValidationError(e.errors));
    } on AppException catch (e) {
      emit(AuthError(message: e.message));
    } catch (e) {
      emit(AuthError(message: 'Login failed: ${e.toString()}'));
    }
  }

  Future<void> _onSignup(
    SignupEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(AuthLoading());
      
      final authResponse = await _authRepository.signup(
        name: event.name,
        email: event.email,
        password: event.password,
        avatar: event.avatar,
      );
      
      // Get user profile after successful signup
      final user = await _authRepository.getProfile();
      
      emit(AuthAuthenticated(
        user: user,
        accessToken: authResponse.access_token,
      ));
    } on ValidationException catch (e) {
      emit(AuthValidationError(e.errors));
    } on AppException catch (e) {
      emit(AuthError(message: e.message));
    } catch (e) {
      emit(AuthError(message: 'Signup failed: ${e.toString()}'));
    }
  }

  Future<void> _onLogout(
    LogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(AuthLoading());
      
      // Call logout API endpoint if available
      try {
        await _authRepository.logout();
      } catch (e) {
        // Continue with local logout even if API call fails
        print('Logout API call failed: $e');
      }
      
      // Clear local tokens
      await _tokenStorage.clearTokens();
      
      emit(AuthUnauthenticated());
    } catch (e) {
      // Even if logout fails, clear local state
      await _tokenStorage.clearTokens();
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onRefreshToken(
    RefreshTokenEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null) {
        emit(AuthUnauthenticated());
        return;
      }
      
      final authResponse = await _authRepository.refreshToken(refreshToken);
      final user = await _authRepository.getProfile();
      
      emit(AuthAuthenticated(
        user: user,
        accessToken: authResponse.access_token,
      ));
    } catch (e) {
      await _tokenStorage.clearTokens();
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onUpdateUser(
    UpdateUserEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! AuthAuthenticated) {
        emit(AuthError(message: 'User not authenticated'));
        return;
      }
      
      emit(AuthLoading());
      
      final updatedUser = await _authRepository.updateProfile(
        name: event.name,
        email: event.email,
        avatar: event.avatar,
      );
      
      emit(AuthAuthenticated(
        user: updatedUser,
        accessToken: currentState.accessToken,
      ));
    } on ValidationException catch (e) {
      emit(AuthValidationError(e.errors));
    } on AppException catch (e) {
      emit(AuthError(message: e.message));
    } catch (e) {
      emit(AuthError(message: 'Profile update failed: ${e.toString()}'));
    }
  }

  Future<void> _onDeleteAccount(
    DeleteAccountEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! AuthAuthenticated) {
        emit(AuthError(message: 'User not authenticated'));
        return;
      }
      
      emit(AuthLoading());
      
      await _authRepository.deleteAccount();
      await _tokenStorage.clearTokens();
      
      emit(AuthUnauthenticated());
    } on AppException catch (e) {
      emit(AuthError(message: e.message));
    } catch (e) {
      emit(AuthError(message: 'Account deletion failed: ${e.toString()}'));
    }
  }

  // Helper method to get current user
  User? get currentUser {
    final currentState = state;
    if (currentState is AuthAuthenticated) {
      return currentState.user;
    }
    return null;
  }

  // Helper method to check if user is authenticated
  bool get isAuthenticated {
    return state is AuthAuthenticated;
  }

  // Helper method to get current access token
  String? get accessToken {
    final currentState = state;
    if (currentState is AuthAuthenticated) {
      return currentState.accessToken;
    }
    return null;
  }
}
