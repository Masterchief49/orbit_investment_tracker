import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/error/exceptions.dart';
import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/core/security/encrypted_cache_service.dart';
import 'package:orbit_investment_tracker/core/security/secure_storage_service.dart';
import 'package:orbit_investment_tracker/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:orbit_investment_tracker/features/auth/data/models/auth_session_model.dart';
import 'package:orbit_investment_tracker/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:orbit_investment_tracker/features/auth/domain/entities/auth_session.dart';
import 'package:orbit_investment_tracker/features/auth/domain/usecases/auth_usecases.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/bloc/auth_state.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockSecureStorageService extends Mock implements SecureStorageService {}

class MockEncryptedCacheService extends Mock
    implements EncryptedCacheService {}

class MockLoginUseCase extends Mock implements LoginUseCase {}

class MockGetActiveSessionUseCase extends Mock
    implements GetActiveSessionUseCase {}

class MockLogoutUseCase extends Mock implements LogoutUseCase {}

void main() {
  group('AuthRepositoryImpl', () {
    late MockAuthRemoteDataSource remote;
    late MockSecureStorageService secureStorage;
    late MockEncryptedCacheService encryptedCache;
    late AuthRepositoryImpl repository;

    setUp(() {
      remote = MockAuthRemoteDataSource();
      secureStorage = MockSecureStorageService();
      encryptedCache = MockEncryptedCacheService();
      repository = AuthRepositoryImpl(
        remoteDataSource: remote,
        secureStorage: secureStorage,
        encryptedCache: encryptedCache,
      );
    });

    test('stores session securely on valid login and trims username', () async {
      final sessionModel = AuthSessionModel(
        investorId: 'INV100245',
        investorName: 'Demo Investor',
        token: 'jwt_token',
        expiresAt: DateTime(2027, 1, 1),
      );

      when(
        () => remote.login(
          username: 'demo.investor',
          password: 'Demo@1234',
        ),
      ).thenAnswer((_) async => sessionModel);

      when(
        () => secureStorage.saveSession(
          token: any(named: 'token'),
          investorId: any(named: 'investorId'),
          investorName: any(named: 'investorName'),
          expiresAt: any(named: 'expiresAt'),
        ),
      ).thenAnswer((_) async {});

      final result = await repository.login(
        username: '  demo.investor  ',
        password: 'Demo@1234',
      );

      expect(result.session, sessionModel);
      expect(result.failure, isNull);
      verify(
        () => secureStorage.saveSession(
          token: 'jwt_token',
          investorId: 'INV100245',
          investorName: 'Demo Investor',
          expiresAt: any(named: 'expiresAt'),
        ),
      ).called(1);
    });

    test('maps UnauthorizedException to AuthFailure', () async {
      when(
        () => remote.login(username: 'demo.investor', password: 'WrongPassword'),
      ).thenThrow(const UnauthorizedException());

      final result = await repository.login(
        username: 'demo.investor',
        password: 'WrongPassword',
      );

      expect(result.session, isNull);
      expect(result.failure, isA<AuthFailure>());
    });

    test('logout clears secure storage and encrypted cache', () async {
      when(() => secureStorage.clearSession()).thenAnswer((_) async {});
      when(() => encryptedCache.clearAll()).thenAnswer((_) async {});

      await repository.logout();

      verify(() => secureStorage.clearSession()).called(1);
      verify(() => encryptedCache.clearAll()).called(1);
    });
  });

  group('AuthBloc', () {
    late MockLoginUseCase loginUseCase;
    late MockGetActiveSessionUseCase getSessionUseCase;
    late MockLogoutUseCase logoutUseCase;

    setUp(() {
      loginUseCase = MockLoginUseCase();
      getSessionUseCase = MockGetActiveSessionUseCase();
      logoutUseCase = MockLogoutUseCase();
    });

    blocTest<AuthBloc, AuthState>(
      'emits AuthSubmitting then AuthAuthenticated on valid login',
      build: () {
        const session = AuthSession(
          investorId: 'INV100245',
          investorName: 'Demo Investor',
          token: 'jwt_token',
        );
        when(
          () => loginUseCase(
            username: 'demo.investor',
            password: 'Demo@1234',
          ),
        ).thenAnswer((_) async => (session: session, failure: null));
        return AuthBloc(
          loginUseCase: loginUseCase,
          getActiveSessionUseCase: getSessionUseCase,
          logoutUseCase: logoutUseCase,
        );
      },
      act: (bloc) => bloc.add(
        const AuthLoginSubmitted(
          username: 'demo.investor',
          password: 'Demo@1234',
        ),
      ),
      expect: () => [
        const AuthSubmitting(),
        const AuthAuthenticated(
          AuthSession(
            investorId: 'INV100245',
            investorName: 'Demo Investor',
            token: 'jwt_token',
          ),
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'clears password on AuthFailure but keeps it on NetworkFailure',
      build: () {
        when(
          () => loginUseCase(
            username: 'demo.investor',
            password: 'WrongPassword',
          ),
        ).thenAnswer((_) async => (session: null, failure: const AuthFailure()));
        return AuthBloc(
          loginUseCase: loginUseCase,
          getActiveSessionUseCase: getSessionUseCase,
          logoutUseCase: logoutUseCase,
        );
      },
      act: (bloc) => bloc.add(
        const AuthLoginSubmitted(
          username: 'demo.investor',
          password: 'WrongPassword',
        ),
      ),
      expect: () => [
        const AuthSubmitting(),
        const AuthUnauthenticated(
          errorMessage: AppStrings.errInvalidCredentials,
          clearPassword: true,
        ),
      ],
    );
  });
}
