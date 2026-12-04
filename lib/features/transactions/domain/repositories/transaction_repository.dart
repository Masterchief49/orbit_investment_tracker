import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/entities/transaction_detail.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/entities/transaction_item.dart';

abstract interface class TransactionRepository {
  Future<({TransactionPage? pageData, Failure? failure})> getTransactions({
    int page = 1,
    int limit = 10,
    String? typeFilter,
    String? statusFilter,
  });

  Future<({TransactionDetail? detail, Failure? failure})> getTransactionDetail(
    String transactionId,
  );
}
