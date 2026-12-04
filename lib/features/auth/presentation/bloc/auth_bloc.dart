import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/features/auth/domain/usecases/auth_usecases.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required this._loginUseCase,
    required this._getActiveSessionUseCase,
    required this._logoutUseCase,
  }) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginSubmitted>(_onLoginSubmitted);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  final LoginUseCase _loginUseCase;
  final GetActiveSessionUseCase _getActiveSessionUseCase;
  final LogoutUseCase _logoutUseCase;

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthChecking());
    final session = await _getActiveSessionUseCase();
    if (session != null) {
      emit(AuthAuthenticated(session));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onLoginSubmitted(
    AuthLoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthSubmitting) return;

    emit(const AuthSubmitting());
    final result = await _loginUseCase(
      username: event.username,
      password: event.password,
    );

    if (result.session != null) {
      emit(AuthAuthenticated(result.session!));
      return;
    }

    final failure = result.failure;
    emit(
      AuthUnauthenticated(
        errorMessage: failure?.message ?? 'Unable to sign in right now.',
        clearPassword: failure is AuthFailure,
      ),
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _logoutUseCase();
    emit(const AuthUnauthenticated());
  }
}
