import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/core/network/mock_data.dart';
import 'package:orbit_investment_tracker/features/transactions/data/models/transaction_item_model.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/usecases/transaction_usecases.dart';
import 'package:orbit_investment_tracker/features/transactions/presentation/bloc/transaction_history_bloc.dart';

class MockGetTransactionsUseCase extends Mock
    implements GetTransactionsUseCase {}

void main() {
  group('TransactionHistoryBloc - Pagination & Error Handling', () {
    late MockGetTransactionsUseCase getTransactions;

    final allItems = MockData.transactionListItems()
        .map(TransactionItemModel.fromJson)
        .toList();

    final page1 = TransactionPageModel(
      page: 1,
      limit: 10,
      totalCount: allItems.length,
      hasMore: true,
      items: allItems.sublist(0, 10),
    );

    final page2 = TransactionPageModel(
      page: 2,
      limit: 10,
      totalCount: allItems.length,
      hasMore: true,
      items: allItems.sublist(10, 20),
    );

    setUp(() {
      getTransactions = MockGetTransactionsUseCase();
    });

    blocTest<TransactionHistoryBloc, TransactionHistoryState>(
      'loads page 1, keeps items on page 2 failure, and appends page 2 on retry',
      build: () {
        when(
          () => getTransactions(
            page: 1,
            limit: 10,
            typeFilter: null,
            statusFilter: null,
          ),
        ).thenAnswer((_) async => (pageData: page1, failure: null));

        var p2Attempt = 0;
        when(
          () => getTransactions(
            page: 2,
            limit: 10,
            typeFilter: null,
            statusFilter: null,
          ),
        ).thenAnswer((_) async {
          p2Attempt++;
          if (p2Attempt == 1) {
            return (pageData: null, failure: const NetworkFailure());
          }
          return (pageData: page2, failure: null);
        });

        return TransactionHistoryBloc(getTransactions);
      },
      act: (bloc) async {
        bloc.add(const TransactionHistoryStarted());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(const TransactionHistoryLoadMoreRequested());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(const TransactionHistoryLoadMoreRequested());
      },
      verify: (bloc) {
        expect(bloc.state.status, TransactionHistoryStatus.success);
        expect(bloc.state.items.length, 20);
        expect(bloc.state.currentPage, 2);
        expect(bloc.state.loadMoreError, isNull);
      },
    );
  });
}
