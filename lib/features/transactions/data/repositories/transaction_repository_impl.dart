import 'package:orbit_investment_tracker/core/constants/api_constants.dart';
import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/core/network/api_client.dart';
import 'package:orbit_investment_tracker/core/network/cache_fetch_helper.dart';
import 'package:orbit_investment_tracker/core/security/encrypted_cache_service.dart';
import 'package:orbit_investment_tracker/features/transactions/data/models/transaction_detail_model.dart';
import 'package:orbit_investment_tracker/features/transactions/data/models/transaction_item_model.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/entities/transaction_detail.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/entities/transaction_item.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/repositories/transaction_repository.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl({
    required this._apiClient,
    required this._encryptedCache,
  });

  final ApiClient _apiClient;
  final EncryptedCacheService _encryptedCache;

  @override
  Future<({TransactionPage? pageData, Failure? failure})> getTransactions({
    int page = 1,
    int limit = ApiConstants.defaultTransactionPageSize,
    String? typeFilter,
    String? statusFilter,
  }) async {
    final isDefaultFirstPage =
        page == 1 &&
        (typeFilter == null || typeFilter.isEmpty) &&
        (statusFilter == null || statusFilter.isEmpty);

    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (typeFilter != null && typeFilter.isNotEmpty) 'type': typeFilter,
      if (statusFilter != null && statusFilter.isNotEmpty)
        'status': statusFilter,
    };

    final cacheKey = 'cache_txns_p${page}_l$limit';

    final result = await fetchWithEncryptedFallback<TransactionPage>(
      cache: _encryptedCache,
      cacheKey: cacheKey,
      allowCacheFallback:
          isDefaultFirstPage ||
          (typeFilter == null && statusFilter == null),
      remoteFetch: () =>
          _apiClient.getJson(ApiConstants.transactions, queryParameters: query),
      parser: (json, {isFromCache = false}) =>
          TransactionPageModel.fromJson(json, isFromCache: isFromCache),
    );

    return (pageData: result.data, failure: result.failure);
  }

  @override
  Future<({TransactionDetail? detail, Failure? failure})> getTransactionDetail(
    String transactionId,
  ) async {
    final result = await fetchWithEncryptedFallback<TransactionDetail>(
      cache: _encryptedCache,
      cacheKey: 'cache_txn_detail_$transactionId',
      remoteFetch: () =>
          _apiClient.getJson('${ApiConstants.transactions}/$transactionId'),
      parser: (json, {isFromCache = false}) =>
          TransactionDetailModel.fromJson(json, isFromCache: isFromCache),
    );

    return (detail: result.data, failure: result.failure);
  }
}
