import 'package:equatable/equatable.dart';

class SchemeHoldingInfo extends Equatable {
  const SchemeHoldingInfo({
    required this.folioNumber,
    required this.units,
    required this.averageNav,
    required this.currentNav,
    required this.navDate,
    required this.investedAmount,
    required this.currentValue,
    required this.returns,
    required this.absoluteReturnPercent,
  });

  final String folioNumber;
  final double units;
  final double averageNav;
  final double currentNav;
  final String navDate;
  final double investedAmount;
  final double currentValue;
  final double returns;
  final double absoluteReturnPercent;

  @override
  List<Object?> get props => [
    folioNumber,
    units,
    averageNav,
    currentNav,
    navDate,
    investedAmount,
    currentValue,
    returns,
    absoluteReturnPercent,
  ];
}

class FundInfo extends Equatable {
  const FundInfo({
    required this.benchmark,
    required this.fundManager,
    required this.expenseRatioPercent,
    required this.exitLoad,
    required this.minSipAmount,
    required this.minLumpsumAmount,
  });

  final String benchmark;
  final String fundManager;
  final double expenseRatioPercent;
  final String exitLoad;
  final double minSipAmount;
  final double minLumpsumAmount;

  @override
  List<Object?> get props => [
    benchmark,
    fundManager,
    expenseRatioPercent,
    exitLoad,
    minSipAmount,
    minLumpsumAmount,
  ];
}

class SchemeActiveSip extends Equatable {
  const SchemeActiveSip({
    required this.sipId,
    required this.amount,
    required this.frequency,
    required this.nextInstalmentDate,
  });

  final String sipId;
  final double amount;
  final String frequency;
  final String nextInstalmentDate;

  @override
  List<Object?> get props => [sipId, amount, frequency, nextInstalmentDate];
}

class NavHistoryPoint extends Equatable {
  const NavHistoryPoint({required this.date, required this.nav});

  final String date;
  final double nav;

  @override
  List<Object?> get props => [date, nav];
}

class SchemeDetail extends Equatable {
  const SchemeDetail({
    required this.schemeCode,
    required this.schemeName,
    required this.category,
    required this.subCategory,
    required this.plan,
    required this.option,
    required this.riskLevel,
    required this.holding,
    required this.fundInfo,
    this.activeSip,
    required this.navHistory,
    this.isFromCache = false,
  });

  final String schemeCode;
  final String schemeName;
  final String category;
  final String subCategory;
  final String plan;
  final String option;
  final String riskLevel;
  final SchemeHoldingInfo holding;
  final FundInfo fundInfo;
  final SchemeActiveSip? activeSip;
  final List<NavHistoryPoint> navHistory;
  final bool isFromCache;

  @override
  List<Object?> get props => [
    schemeCode,
    schemeName,
    category,
    subCategory,
    plan,
    option,
    riskLevel,
    holding,
    fundInfo,
    activeSip,
    navHistory,
    isFromCache,
  ];
}
