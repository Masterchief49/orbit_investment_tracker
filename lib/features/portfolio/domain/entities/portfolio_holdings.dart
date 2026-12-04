import 'package:equatable/equatable.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/portfolio_dashboard.dart';

class HoldingItem extends Equatable {
  const HoldingItem({
    required this.schemeCode,
    required this.schemeName,
    required this.category,
    required this.subCategory,
    required this.folioNumber,
    required this.units,
    required this.currentNav,
    required this.navDate,
    required this.investedAmount,
    required this.currentValue,
    required this.returns,
    required this.absoluteReturnPercent,
    required this.hasActiveSip,
  });

  final String schemeCode;
  final String schemeName;
  final String category;
  final String subCategory;
  final String folioNumber;
  final double units;
  final double currentNav;
  final String navDate;
  final double investedAmount;
  final double currentValue;
  final double returns;
  final double absoluteReturnPercent;
  final bool hasActiveSip;

  @override
  List<Object?> get props => [
    schemeCode,
    schemeName,
    category,
    subCategory,
    folioNumber,
    units,
    currentNav,
    navDate,
    investedAmount,
    currentValue,
    returns,
    absoluteReturnPercent,
    hasActiveSip,
  ];
}

class PortfolioHoldings extends Equatable {
  const PortfolioHoldings({
    required this.asOnDate,
    required this.summary,
    required this.holdings,
    this.isFromCache = false,
  });

  final String asOnDate;
  final PortfolioSummary summary;
  final List<HoldingItem> holdings;
  final bool isFromCache;

  @override
  List<Object?> get props => [asOnDate, summary, holdings, isFromCache];
}
