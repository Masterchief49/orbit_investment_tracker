import 'package:orbit_investment_tracker/core/error/exceptions.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/portfolio_dashboard.dart';

class PortfolioSummaryModel extends PortfolioSummary {
  const PortfolioSummaryModel({
    required super.currentValue,
    required super.investedAmount,
    required super.returns,
    required super.absoluteReturnPercent,
    required super.schemeCount,
    required super.folioCount,
  });

  factory PortfolioSummaryModel.fromJson(Map<String, dynamic> json) {
    return PortfolioSummaryModel(
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0.0,
      investedAmount: (json['investedAmount'] as num?)?.toDouble() ?? 0.0,
      returns: (json['returns'] as num?)?.toDouble() ?? 0.0,
      absoluteReturnPercent:
          (json['absoluteReturnPercent'] as num?)?.toDouble() ?? 0.0,
      schemeCount: (json['schemeCount'] as num?)?.toInt() ?? 0,
      folioCount: (json['folioCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class PortfolioDashboardModel extends PortfolioDashboard {
  const PortfolioDashboardModel({
    required super.investor,
    required super.asOnDate,
    required super.portfolioSummary,
    required super.performancePeriod,
    required super.performancePoints,
    required super.assetAllocation,
    super.isFromCache,
  });

  factory PortfolioDashboardModel.fromJson(
    Map<String, dynamic> json, {
    bool isFromCache = false,
  }) {
    final investorMap = json['investor'];
    final summaryMap = json['portfolioSummary'];
    if (investorMap is! Map || summaryMap is! Map) {
      throw const ParseException('Missing dashboard summary fields');
    }

    final performanceMap = json['performance'];
    final rawPoints = performanceMap is Map && performanceMap['points'] is List
        ? performanceMap['points'] as List
        : const <dynamic>[];

    final points = rawPoints.whereType<Map>().map((item) {
      return PerformancePoint(
        date: item['date']?.toString() ?? '',
        investedAmount: (item['investedAmount'] as num?)?.toDouble() ?? 0.0,
        currentValue: (item['currentValue'] as num?)?.toDouble() ?? 0.0,
      );
    }).toList();

    final rawAllocation = json['assetAllocation'] is List
        ? json['assetAllocation'] as List
        : const <dynamic>[];

    final allocation = rawAllocation.whereType<Map>().map((item) {
      return AssetAllocationItem(
        category: item['category']?.toString() ?? 'OTHER',
        label: item['label']?.toString() ?? 'Other',
        currentValue: (item['currentValue'] as num?)?.toDouble() ?? 0.0,
        percentage: (item['percentage'] as num?)?.toDouble() ?? 0.0,
      );
    }).toList();

    return PortfolioDashboardModel(
      investor: InvestorInfo(
        investorId: investorMap['investorId']?.toString() ?? '',
        name: investorMap['name']?.toString() ?? 'Demo Investor',
      ),
      asOnDate: json['asOnDate']?.toString() ?? '',
      portfolioSummary: PortfolioSummaryModel.fromJson(
        Map<String, dynamic>.from(summaryMap),
      ),
      performancePeriod:
          (performanceMap is Map ? performanceMap['period']?.toString() : null) ??
          '1Y',
      performancePoints: points,
      assetAllocation: allocation,
      isFromCache: isFromCache,
    );
  }
}
