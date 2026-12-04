import 'package:equatable/equatable.dart';
import 'package:orbit_investment_tracker/features/auth/domain/entities/auth_session.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthChecking extends AuthState {
  const AuthChecking();
}

final class AuthSubmitting extends AuthState {
  const AuthSubmitting();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.session);
  final AuthSession session;

  @override
  List<Object?> get props => [session];
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({this.errorMessage, this.clearPassword = false});

  final String? errorMessage;
  final bool clearPassword;

  @override
  List<Object?> get props => [errorMessage, clearPassword];
}
