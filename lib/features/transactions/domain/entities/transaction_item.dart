import 'package:equatable/equatable.dart';

class TransactionItem extends Equatable {
  const TransactionItem({
    required this.transactionId,
    required this.schemeCode,
    required this.schemeName,
    required this.folioNumber,
    required this.transactionType,
    required this.transactionDate,
    required this.amount,
    required this.status,
  });

  final String transactionId;
  final String schemeCode;
  final String schemeName;
  final String folioNumber;
  final String transactionType;
  final String transactionDate;
  final double amount;
  final String status;

  @override
  List<Object?> get props => [
    transactionId,
    schemeCode,
    schemeName,
    folioNumber,
    transactionType,
    transactionDate,
    amount,
    status,
  ];
}

class TransactionPage extends Equatable {
  const TransactionPage({
    required this.page,
    required this.limit,
    required this.totalCount,
    required this.hasMore,
    required this.items,
    this.isFromCache = false,
  });

  final int page;
  final int limit;
  final int totalCount;
  final bool hasMore;
  final List<TransactionItem> items;
  final bool isFromCache;

  @override
  List<Object?> get props => [
    page,
    limit,
    totalCount,
    hasMore,
    items,
    isFromCache,
  ];
}
