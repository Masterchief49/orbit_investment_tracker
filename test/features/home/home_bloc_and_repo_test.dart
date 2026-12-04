import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:orbit_investment_tracker/core/constants/api_constants.dart';
import 'package:orbit_investment_tracker/core/error/exceptions.dart';
import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/core/network/api_client.dart';
import 'package:orbit_investment_tracker/core/network/mock_data.dart';
import 'package:orbit_investment_tracker/core/security/encrypted_cache_service.dart';
import 'package:orbit_investment_tracker/features/home/data/models/active_sip_model.dart';
import 'package:orbit_investment_tracker/features/home/data/models/portfolio_dashboard_model.dart';
import 'package:orbit_investment_tracker/features/home/data/repositories/home_repository_impl.dart';
import 'package:orbit_investment_tracker/features/home/domain/usecases/home_usecases.dart';
import 'package:orbit_investment_tracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:orbit_investment_tracker/features/home/presentation/bloc/home_event.dart';
import 'package:orbit_investment_tracker/features/home/presentation/bloc/home_state.dart';
import 'package:orbit_investment_tracker/features/transactions/data/models/transaction_item_model.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/usecases/transaction_usecases.dart';

class MockApiClient extends Mock implements ApiClient {}

class MockEncryptedCache extends Mock implements EncryptedCacheService {}

class MockGetDashboard extends Mock implements GetPortfolioDashboardUseCase {}

class MockGetSips extends Mock implements GetActiveSipsUseCase {}

class MockGetTransactions extends Mock implements GetTransactionsUseCase {}

void main() {
  group('HomeRepositoryImpl - Encrypted Offline Fallback', () {
    late MockApiClient apiClient;
    late MockEncryptedCache encryptedCache;
    late HomeRepositoryImpl repository;

    setUp(() {
      apiClient = MockApiClient();
      encryptedCache = MockEncryptedCache();
      repository = HomeRepositoryImpl(
        apiClient: apiClient,
        encryptedCache: encryptedCache,
      );
    });

    test('falls back to encrypted cache when NetworkException occurs', () async {
      when(
        () => apiClient.getJson(ApiConstants.dashboardSummary),
      ).thenThrow(const NetworkException());
      when(
        () => encryptedCache.readJson('cache_home_dashboard'),
      ).thenAnswer((_) async => MockData.portfolioSummaryResponse());

      final result = await repository.getPortfolioDashboard();

      expect(result.failure, isNull);
      expect(result.data, isNotNull);
      expect(result.data!.isFromCache, isTrue);
      expect(result.data!.portfolioSummary.currentValue, 510273.22);
    });
  });

  group('HomeBloc - Independent Concurrent Section States (HOM-15)', () {
    late MockGetDashboard getDashboard;
    late MockGetSips getSips;
    late MockGetTransactions getTransactions;

    final dashboard = PortfolioDashboardModel.fromJson(
      MockData.portfolioSummaryResponse(),
    );
    final sips = ActiveSipsSummaryModel.fromJson(MockData.activeSipsResponse());
    final txnPage = TransactionPageModel.fromJson({
      'page': 1,
      'limit': 5,
      'totalCount': 5,
      'hasMore': true,
      'items': MockData.transactionListItems().take(5).toList(),
    });

    setUp(() {
      getDashboard = MockGetDashboard();
      getSips = MockGetSips();
      getTransactions = MockGetTransactions();
    });

    blocTest<HomeBloc, HomeState>(
      'allows dashboard and transactions to succeed even when SIPs fail, then retries SIPs alone',
      build: () {
        when(() => getDashboard()).thenAnswer(
          (_) async => (data: dashboard, failure: null),
        );
        when(() => getTransactions(page: 1, limit: 5)).thenAnswer(
          (_) async => (pageData: txnPage, failure: null),
        );
        var sipCalls = 0;
        when(() => getSips()).thenAnswer((_) async {
          sipCalls++;
          if (sipCalls == 1) {
            return (data: null, failure: const ServerFailure());
          }
          return (data: sips, failure: null);
        });
        return HomeBloc(
          getDashboard: getDashboard,
          getActiveSips: getSips,
          getTransactions: getTransactions,
        );
      },
      act: (bloc) async {
        bloc.add(const HomeStarted());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const HomeRetrySipsRequested());
      },
      verify: (bloc) {
        expect(bloc.state.dashboard.status, SectionStatus.success);
        expect(bloc.state.recentTransactions.status, SectionStatus.success);
        expect(bloc.state.sips.status, SectionStatus.success);
        verify(() => getDashboard()).called(1);
        verify(() => getTransactions(page: 1, limit: 5)).called(1);
        verify(() => getSips()).called(2);
      },
    );
  });
}
