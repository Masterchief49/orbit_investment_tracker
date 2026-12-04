import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/features/auth/domain/entities/auth_session.dart';
import 'package:orbit_investment_tracker/features/auth/domain/repositories/auth_repository.dart';
import 'package:orbit_investment_tracker/features/auth/domain/usecases/auth_usecases.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/pages/login_page.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthSession?> getActiveSession() async => null;

  @override
  Future<({AuthSession? session, Failure? failure})> login({
    required String username,
    required String password,
  }) async {
    if (username.trim() == 'demo.investor' && password == 'Demo@1234') {
      return (
        session: const AuthSession(
          investorId: 'INV100245',
          investorName: 'Demo Investor',
          token: 'mock_token',
        ),
        failure: null,
      );
    }
    return (session: null, failure: const AuthFailure());
  }

  @override
  Future<void> logout() async {}
}

void main() {
  Widget createSubject(AuthBloc bloc) {
    return MaterialApp(
      home: BlocProvider<AuthBloc>(
        create: (_) => bloc,
        child: const LoginPage(),
      ),
    );
  }

  testWidgets(
    'LoginPage validates empty fields and clears password on invalid credentials',
    (tester) async {
      final repo = _FakeAuthRepository();
      final bloc = AuthBloc(
        loginUseCase: LoginUseCase(repo),
        getActiveSessionUseCase: GetActiveSessionUseCase(repo),
        logoutUseCase: LogoutUseCase(repo),
      );

      await tester.pumpWidget(createSubject(bloc));

      // Empty submit triggers LGN-01 & LGN-02 inline errors
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.errUsernameEmpty), findsOneWidget);
      expect(find.text(AppStrings.errPasswordEmpty), findsOneWidget);

      // Enter valid format but wrong credentials
      await tester.enterText(
        find.byKey(const Key('login_username_field')),
        'demo.investor',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'WrongPass123',
      );
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      // LGN-05: Shows error banner, keeps username, clears password
      expect(find.text(AppStrings.errInvalidCredentials), findsOneWidget);
      expect(find.text('demo.investor'), findsOneWidget);
      expect(find.text('WrongPass123'), findsNothing);
    },
  );
}
