import 'package:orbit_investment_tracker/core/error/error_mapper.dart';
import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/core/security/encrypted_cache_service.dart';
import 'package:orbit_investment_tracker/core/security/input_sanitizer.dart';
import 'package:orbit_investment_tracker/core/security/secure_storage_service.dart';
import 'package:orbit_investment_tracker/core/utils/app_logger.dart';
import 'package:orbit_investment_tracker/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:orbit_investment_tracker/features/auth/domain/entities/auth_session.dart';
import 'package:orbit_investment_tracker/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this._remoteDataSource,
    required this._secureStorage,
    required this._encryptedCache,
  });

  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorageService _secureStorage;
  final EncryptedCacheService _encryptedCache;

  @override
  Future<({AuthSession? session, Failure? failure})> login({
    required String username,
    required String password,
  }) async {
    final cleanUsername = InputSanitizer.sanitizeText(username);
    final cleanPassword = InputSanitizer.sanitizePassword(password);

    try {
      final model = await _remoteDataSource.login(
        username: cleanUsername,
        password: cleanPassword,
      );
      await _secureStorage.saveSession(
        token: model.token,
        investorId: model.investorId,
        investorName: model.investorName,
        expiresAt: model.expiresAt,
      );
      AppLogger.info('AuthRepository', 'Investor authenticated successfully');
      return (session: model, failure: null);
    } catch (e) {
      AppLogger.warn('AuthRepository', 'Authentication attempt failed');
      return (session: null, failure: ErrorMapper.mapException(e));
    }
  }

  @override
  Future<AuthSession?> getActiveSession() async {
    final valid = await _secureStorage.hasValidSession();
    if (!valid) {
      return null;
    }
    final token = await _secureStorage.readToken();
    final investorId = await _secureStorage.readInvestorId();
    final investorName = await _secureStorage.readInvestorName();
    if (token == null || investorId == null) {
      return null;
    }
    return AuthSession(
      investorId: investorId,
      investorName: investorName ?? 'Demo Investor',
      token: token,
    );
  }

  @override
  Future<void> logout() async {
    await _secureStorage.clearSession();
    try {
      await _encryptedCache.clearAll();
    } catch (_) {
      AppLogger.warn('AuthRepository', 'Cache clear skipped during logout');
    }
  }
}
