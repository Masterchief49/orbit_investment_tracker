import 'package:orbit_investment_tracker/core/constants/api_constants.dart';
import 'package:orbit_investment_tracker/core/network/api_client.dart';
import 'package:orbit_investment_tracker/features/home/data/models/active_sip_model.dart';
import 'package:orbit_investment_tracker/features/home/data/models/portfolio_dashboard_model.dart';

abstract interface class HomeRemoteDataSource {
  Future<PortfolioDashboardModel> fetchPortfolioDashboard();
  Future<ActiveSipsSummaryModel> fetchActiveSips();
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  HomeRemoteDataSourceImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<PortfolioDashboardModel> fetchPortfolioDashboard() async {
    final json = await _apiClient.getJson(ApiConstants.dashboardSummary);
    return PortfolioDashboardModel.fromJson(json);
  }

  @override
  Future<ActiveSipsSummaryModel> fetchActiveSips() async {
    final json = await _apiClient.getJson(ApiConstants.activeSips);
    return ActiveSipsSummaryModel.fromJson(json);
  }
}
