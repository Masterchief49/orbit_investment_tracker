import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/core/network/mock_data.dart';
import 'package:orbit_investment_tracker/core/theme/theme_cubit.dart';
import 'package:orbit_investment_tracker/features/auth/domain/entities/auth_session.dart';
import 'package:orbit_investment_tracker/features/auth/domain/usecases/auth_usecases.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:orbit_investment_tracker/features/calculator/presentation/bloc/calculator_cubit.dart';
import 'package:orbit_investment_tracker/features/home/data/models/portfolio_dashboard_model.dart';
import 'package:orbit_investment_tracker/features/home/domain/usecases/home_usecases.dart';
import 'package:orbit_investment_tracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:orbit_investment_tracker/features/home/presentation/bloc/home_event.dart';
import 'package:orbit_investment_tracker/features/home/presentation/pages/home_dashboard_page.dart';
import 'package:orbit_investment_tracker/features/shell/presentation/bloc/navigation_cubit.dart';
import 'package:orbit_investment_tracker/features/transactions/data/models/transaction_item_model.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/usecases/transaction_usecases.dart';

class _MockLogin extends Mock implements LoginUseCase {}

class _MockGetSession extends Mock implements GetActiveSessionUseCase {}

class _MockLogout extends Mock implements LogoutUseCase {}

class _MockGetDashboard extends Mock implements GetPortfolioDashboardUseCase {}

class _MockGetSips extends Mock implements GetActiveSipsUseCase {}

class _MockGetTxns extends Mock implements GetTransactionsUseCase {}

void main() {
  testWidgets(
    'HomeDashboardPage renders summary & transactions even when Active SIPs fails',
    (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final getDashboard = _MockGetDashboard();
      final getSips = _MockGetSips();
      final getTxns = _MockGetTxns();

      final dashboard = PortfolioDashboardModel.fromJson(
        MockData.portfolioSummaryResponse(),
      );
      final txnPage = TransactionPageModel.fromJson({
        'page': 1,
        'limit': 5,
        'totalCount': 5,
        'hasMore': true,
        'items': MockData.transactionListItems().take(5).toList(),
      });

      when(
        () => getDashboard(),
      ).thenAnswer((_) async => (data: dashboard, failure: null));
      when(
        () => getSips(),
      ).thenAnswer((_) async => (data: null, failure: const ServerFailure()));
      when(
        () => getTxns(page: 1, limit: 5),
      ).thenAnswer((_) async => (pageData: txnPage, failure: null));

      final authBloc = AuthBloc(
        loginUseCase: _MockLogin(),
        getActiveSessionUseCase: _MockGetSession(),
        logoutUseCase: _MockLogout(),
      )..emit(
          const AuthAuthenticated(
            AuthSession(
              investorId: 'INV100245',
              investorName: 'Demo Investor',
              token: 'tok',
            ),
          ),
        );

      final homeBloc = HomeBloc(
        getDashboard: getDashboard,
        getActiveSips: getSips,
        getTransactions: getTxns,
      )..add(const HomeStarted());

      final navCubit = NavigationCubit();
      final themeCubit = ThemeCubit();
      final calcCubit = CalculatorCubit();

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(create: (_) => authBloc),
            BlocProvider<HomeBloc>(create: (_) => homeBloc),
            BlocProvider<NavigationCubit>(create: (_) => navCubit),
            BlocProvider<ThemeCubit>(create: (_) => themeCubit),
            BlocProvider<CalculatorCubit>(create: (_) => calcCubit),
          ],
          child: const MaterialApp(home: HomeDashboardPage()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Hello, Demo Investor'), findsOneWidget);
      expect(find.text('₹5,10,273.22'), findsOneWidget);
      expect(find.text(AppStrings.errServer), findsOneWidget);
      expect(find.text(AppStrings.retry), findsOneWidget);
    },
  );
}
