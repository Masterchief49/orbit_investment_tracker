import 'package:orbit_investment_tracker/core/error/exceptions.dart';
import 'package:orbit_investment_tracker/features/home/data/models/portfolio_dashboard_model.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/entities/portfolio_holdings.dart';

class HoldingItemModel extends HoldingItem {
  const HoldingItemModel({
    required super.schemeCode,
    required super.schemeName,
    required super.category,
    required super.subCategory,
    required super.folioNumber,
    required super.units,
    required super.currentNav,
    required super.navDate,
    required super.investedAmount,
    required super.currentValue,
    required super.returns,
    required super.absoluteReturnPercent,
    required super.hasActiveSip,
  });

  factory HoldingItemModel.fromJson(Map<String, dynamic> json) {
    return HoldingItemModel(
      schemeCode: json['schemeCode']?.toString() ?? '',
      schemeName: json['schemeName']?.toString() ?? '',
      category: json['category']?.toString() ?? 'OTHER',
      subCategory: json['subCategory']?.toString() ?? '',
      folioNumber: json['folioNumber']?.toString() ?? '',
      units: (json['units'] as num?)?.toDouble() ?? 0.0,
      currentNav: (json['currentNav'] as num?)?.toDouble() ?? 0.0,
      navDate: json['navDate']?.toString() ?? '',
      investedAmount: (json['investedAmount'] as num?)?.toDouble() ?? 0.0,
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0.0,
      returns: (json['returns'] as num?)?.toDouble() ?? 0.0,
      absoluteReturnPercent:
          (json['absoluteReturnPercent'] as num?)?.toDouble() ?? 0.0,
      hasActiveSip: (json['hasActiveSip'] as bool?) ?? false,
    );
  }
}

class PortfolioHoldingsModel extends PortfolioHoldings {
  const PortfolioHoldingsModel({
    required super.asOnDate,
    required super.summary,
    required super.holdings,
    super.isFromCache,
  });

  factory PortfolioHoldingsModel.fromJson(
    Map<String, dynamic> json, {
    bool isFromCache = false,
  }) {
    final summaryMap = json['summary'];
    final rawHoldings = json['holdings'];
    if (summaryMap is! Map || rawHoldings is! List) {
      throw const ParseException('Invalid portfolio holdings payload');
    }

    final holdings = rawHoldings
        .whereType<Map>()
        .map((e) => HoldingItemModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return PortfolioHoldingsModel(
      asOnDate: json['asOnDate']?.toString() ?? '',
      summary: PortfolioSummaryModel.fromJson(
        Map<String, dynamic>.from(summaryMap),
      ),
      holdings: holdings,
      isFromCache: isFromCache,
    );
  }
}
