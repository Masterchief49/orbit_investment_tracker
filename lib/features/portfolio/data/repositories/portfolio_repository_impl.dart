import 'package:orbit_investment_tracker/core/constants/api_constants.dart';
import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/core/network/api_client.dart';
import 'package:orbit_investment_tracker/core/network/cache_fetch_helper.dart';
import 'package:orbit_investment_tracker/core/security/encrypted_cache_service.dart';
import 'package:orbit_investment_tracker/features/portfolio/data/models/portfolio_holdings_model.dart';
import 'package:orbit_investment_tracker/features/portfolio/data/models/scheme_detail_model.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/entities/portfolio_holdings.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/entities/scheme_detail.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/repositories/portfolio_repository.dart';

class PortfolioRepositoryImpl implements PortfolioRepository {
  PortfolioRepositoryImpl({
    required this._apiClient,
    required this._encryptedCache,
  });

  final ApiClient _apiClient;
  final EncryptedCacheService _encryptedCache;

  @override
  Future<({PortfolioHoldings? holdings, Failure? failure})>
  getPortfolioHoldings() async {
    final result = await fetchWithEncryptedFallback<PortfolioHoldings>(
      cache: _encryptedCache,
      cacheKey: 'cache_portfolio_holdings',
      remoteFetch: () => _apiClient.getJson(ApiConstants.portfolioHoldings),
      parser: (json, {isFromCache = false}) =>
          PortfolioHoldingsModel.fromJson(json, isFromCache: isFromCache),
    );
    return (holdings: result.data, failure: result.failure);
  }

  @override
  Future<({SchemeDetail? detail, Failure? failure})> getSchemeDetail({
    required String schemeCode,
    required String folioNumber,
  }) async {
    final result = await fetchWithEncryptedFallback<SchemeDetail>(
      cache: _encryptedCache,
      cacheKey: 'cache_scheme_${schemeCode}_$folioNumber',
      remoteFetch: () => _apiClient.getJson(
        '${ApiConstants.schemeDetails}/$schemeCode',
        queryParameters: {'folioNumber': folioNumber},
      ),
      parser: (json, {isFromCache = false}) =>
          SchemeDetailModel.fromJson(json, isFromCache: isFromCache),
    );
    return (detail: result.data, failure: result.failure);
  }
}
