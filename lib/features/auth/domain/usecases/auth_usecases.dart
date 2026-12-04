import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/features/auth/domain/entities/auth_session.dart';
import 'package:orbit_investment_tracker/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);
  final AuthRepository _repository;

  Future<({AuthSession? session, Failure? failure})> call({
    required String username,
    required String password,
  }) => _repository.login(username: username, password: password);
}

class GetActiveSessionUseCase {
  const GetActiveSessionUseCase(this._repository);
  final AuthRepository _repository;

  Future<AuthSession?> call() => _repository.getActiveSession();
}

class LogoutUseCase {
  const LogoutUseCase(this._repository);
  final AuthRepository _repository;

  Future<void> call() => _repository.logout();
}
