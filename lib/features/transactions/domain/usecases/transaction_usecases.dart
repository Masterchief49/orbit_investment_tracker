import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/entities/transaction_detail.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/entities/transaction_item.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/repositories/transaction_repository.dart';

class GetTransactionsUseCase {
  const GetTransactionsUseCase(this._repository);
  final TransactionRepository _repository;

  Future<({TransactionPage? pageData, Failure? failure})> call({
    int page = 1,
    int limit = 10,
    String? typeFilter,
    String? statusFilter,
  }) => _repository.getTransactions(
    page: page,
    limit: limit,
    typeFilter: typeFilter,
    statusFilter: statusFilter,
  );
}

class GetTransactionDetailUseCase {
  const GetTransactionDetailUseCase(this._repository);
  final TransactionRepository _repository;

  Future<({TransactionDetail? detail, Failure? failure})> call(
    String transactionId,
  ) => _repository.getTransactionDetail(transactionId);
}
