import 'package:equatable/equatable.dart';
import '../../../data/models/user.dart';

abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final User user;
  final String accessToken;

  AuthAuthenticated({
    required this.user,
    required this.accessToken,
  });

  @override
  List<Object?> get props => [user, accessToken];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  final String? errorCode;

  AuthError({
    required this.message,
    this.errorCode,
  });

  @override
  List<Object?> get props => [message, errorCode];
}

class AuthValidationError extends AuthState {
  final Map<String, String> errors;

  AuthValidationError(this.errors);

  @override
  List<Object?> get props => [errors];
}

class AuthSignupSuccess extends AuthState {
  final String message;

  AuthSignupSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthUserUpdated extends AuthState {
  final User user;

  AuthUserUpdated(this.user);

  @override
  List<Object?> get props => [user];
}
