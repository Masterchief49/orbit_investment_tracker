import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/features/auth/domain/entities/auth_session.dart';

abstract interface class AuthRepository {
  Future<({AuthSession? session, Failure? failure})> login({
    required String username,
    required String password,
  });

  Future<AuthSession?> getActiveSession();

  Future<void> logout();
}
