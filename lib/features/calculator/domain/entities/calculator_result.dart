import 'package:equatable/equatable.dart';

enum CalculatorMode { sip, lumpsum }

class YearlyGrowthRow extends Equatable {
  const YearlyGrowthRow({
    required this.year,
    required this.investedAmount,
    required this.estimatedReturns,
    required this.totalValue,
  });

  final int year;
  final double investedAmount;
  final double estimatedReturns;
  final double totalValue;

  int get roundedInvested => investedAmount.round();
  int get roundedReturns => estimatedReturns.round();
  int get roundedTotalValue => totalValue.round();

  @override
  List<Object?> get props => [
    year,
    investedAmount,
    estimatedReturns,
    totalValue,
  ];
}

class CalculatorResult extends Equatable {
  const CalculatorResult({
    required this.mode,
    required this.investedAmount,
    required this.estimatedReturns,
    required this.maturityValue,
    required this.yearlyBreakdown,
  });

  final CalculatorMode mode;
  final double investedAmount;
  final double estimatedReturns;
  final double maturityValue;
  final List<YearlyGrowthRow> yearlyBreakdown;

  int get roundedInvested => investedAmount.round();
  int get roundedReturns => estimatedReturns.round();
  int get roundedMaturity => maturityValue.round();

  @override
  List<Object?> get props => [
    mode,
    investedAmount,
    estimatedReturns,
    maturityValue,
    yearlyBreakdown,
  ];
}
