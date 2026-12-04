import 'package:equatable/equatable.dart';

class InvestorInfo extends Equatable {
  const InvestorInfo({required this.investorId, required this.name});

  final String investorId;
  final String name;

  @override
  List<Object?> get props => [investorId, name];
}

class PortfolioSummary extends Equatable {
  const PortfolioSummary({
    required this.currentValue,
    required this.investedAmount,
    required this.returns,
    required this.absoluteReturnPercent,
    required this.schemeCount,
    required this.folioCount,
  });

  final double currentValue;
  final double investedAmount;
  final double returns;
  final double absoluteReturnPercent;
  final int schemeCount;
  final int folioCount;

  @override
  List<Object?> get props => [
    currentValue,
    investedAmount,
    returns,
    absoluteReturnPercent,
    schemeCount,
    folioCount,
  ];
}

class PerformancePoint extends Equatable {
  const PerformancePoint({
    required this.date,
    required this.investedAmount,
    required this.currentValue,
  });

  final String date;
  final double investedAmount;
  final double currentValue;

  @override
  List<Object?> get props => [date, investedAmount, currentValue];
}

class AssetAllocationItem extends Equatable {
  const AssetAllocationItem({
    required this.category,
    required this.label,
    required this.currentValue,
    required this.percentage,
  });

  final String category;
  final String label;
  final double currentValue;
  final double percentage;

  @override
  List<Object?> get props => [category, label, currentValue, percentage];
}

class PortfolioDashboard extends Equatable {
  const PortfolioDashboard({
    required this.investor,
    required this.asOnDate,
    required this.portfolioSummary,
    required this.performancePeriod,
    required this.performancePoints,
    required this.assetAllocation,
    this.isFromCache = false,
  });

  final InvestorInfo investor;
  final String asOnDate;
  final PortfolioSummary portfolioSummary;
  final String performancePeriod;
  final List<PerformancePoint> performancePoints;
  final List<AssetAllocationItem> assetAllocation;
  final bool isFromCache;

  PortfolioDashboard copyWith({bool? isFromCache}) => PortfolioDashboard(
    investor: investor,
    asOnDate: asOnDate,
    portfolioSummary: portfolioSummary,
    performancePeriod: performancePeriod,
    performancePoints: performancePoints,
    assetAllocation: assetAllocation,
    isFromCache: isFromCache ?? this.isFromCache,
  );

  @override
  List<Object?> get props => [
    investor,
    asOnDate,
    portfolioSummary,
    performancePeriod,
    performancePoints,
    assetAllocation,
    isFromCache,
  ];
}
