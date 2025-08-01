import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class CheckAuthStatusEvent extends AuthEvent {}

class LoginEvent extends AuthEvent {
  final String email;
  final String password;

  LoginEvent({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

class SignupEvent extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String? avatar;

  SignupEvent({
    required this.name,
    required this.email,
    required this.password,
    this.avatar,
  });

  @override
  List<Object?> get props => [name, email, password, avatar];
}

class LogoutEvent extends AuthEvent {}

class RefreshTokenEvent extends AuthEvent {}

class UpdateUserEvent extends AuthEvent {
  final String? name;
  final String? email;
  final String? avatar;

  UpdateUserEvent({
    this.name,
    this.email,
    this.avatar,
  });

  @override
  List<Object?> get props => [name, email, avatar];
}

class DeleteAccountEvent extends AuthEvent {}
