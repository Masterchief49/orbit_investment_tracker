import 'package:orbit_investment_tracker/core/error/exceptions.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/entities/transaction_item.dart';

class TransactionItemModel extends TransactionItem {
  const TransactionItemModel({
    required super.transactionId,
    required super.schemeCode,
    required super.schemeName,
    required super.folioNumber,
    required super.transactionType,
    required super.transactionDate,
    required super.amount,
    required super.status,
  });

  factory TransactionItemModel.fromJson(Map<String, dynamic> json) {
    return TransactionItemModel(
      transactionId: json['transactionId']?.toString() ?? '',
      schemeCode: json['schemeCode']?.toString() ?? '',
      schemeName: json['schemeName']?.toString() ?? '',
      folioNumber: json['folioNumber']?.toString() ?? '',
      transactionType: json['transactionType']?.toString() ?? 'OTHER',
      transactionDate: json['transactionDate']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status']?.toString() ?? 'OTHER',
    );
  }
}

class TransactionPageModel extends TransactionPage {
  const TransactionPageModel({
    required super.page,
    required super.limit,
    required super.totalCount,
    required super.hasMore,
    required super.items,
    super.isFromCache,
  });

  factory TransactionPageModel.fromJson(
    Map<String, dynamic> json, {
    bool isFromCache = false,
  }) {
    final rawItems = json['items'];
    if (rawItems is! List) {
      throw const ParseException('Invalid transaction list payload');
    }

    final items = rawItems
        .whereType<Map>()
        .map((e) => TransactionItemModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return TransactionPageModel(
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 10,
      totalCount: (json['totalCount'] as num?)?.toInt() ?? items.length,
      hasMore: (json['hasMore'] as bool?) ?? false,
      items: items,
      isFromCache: isFromCache,
    );
  }
}
