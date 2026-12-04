import 'package:orbit_investment_tracker/core/constants/api_constants.dart';
import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/core/network/api_client.dart';
import 'package:orbit_investment_tracker/core/network/cache_fetch_helper.dart';
import 'package:orbit_investment_tracker/core/security/encrypted_cache_service.dart';
import 'package:orbit_investment_tracker/features/home/data/models/active_sip_model.dart';
import 'package:orbit_investment_tracker/features/home/data/models/portfolio_dashboard_model.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/active_sip.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/portfolio_dashboard.dart';
import 'package:orbit_investment_tracker/features/home/domain/repositories/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl({
    required this._apiClient,
    required this._encryptedCache,
  });

  final ApiClient _apiClient;
  final EncryptedCacheService _encryptedCache;

  static const String _dashboardCacheKey = 'cache_home_dashboard';
  static const String _sipsCacheKey = 'cache_home_active_sips';

  @override
  Future<({PortfolioDashboard? data, Failure? failure})>
  getPortfolioDashboard() {
    return fetchWithEncryptedFallback<PortfolioDashboard>(
      cache: _encryptedCache,
      cacheKey: _dashboardCacheKey,
      remoteFetch: () => _apiClient.getJson(ApiConstants.dashboardSummary),
      parser: (json, {isFromCache = false}) =>
          PortfolioDashboardModel.fromJson(json, isFromCache: isFromCache),
    );
  }

  @override
  Future<({ActiveSipsSummary? data, Failure? failure})> getActiveSips() {
    return fetchWithEncryptedFallback<ActiveSipsSummary>(
      cache: _encryptedCache,
      cacheKey: _sipsCacheKey,
      remoteFetch: () => _apiClient.getJson(ApiConstants.activeSips),
      parser: (json, {isFromCache = false}) =>
          ActiveSipsSummaryModel.fromJson(json, isFromCache: isFromCache),
    );
  }
}
