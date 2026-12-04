import 'dart:math' as math;

import 'package:orbit_investment_tracker/features/calculator/domain/entities/calculator_result.dart';

abstract final class ReturnsCalculator {
  static const int minSipAmount = 500;
  static const int maxSipAmount = 100000;
  static const int defaultSipAmount = 10000;

  static const int minLumpsumAmount = 1000;
  static const int maxLumpsumAmount = 10000000;
  static const int defaultLumpsumAmount = 100000;

  static const double minReturnPercent = 1.0;
  static const double maxReturnPercent = 30.0;
  static const double defaultReturnPercent = 12.0;

  static const int minYears = 1;
  static const int maxYears = 40;
  static const int defaultYears = 10;

  static String? validateAmount(String raw, CalculatorMode mode) {
    final cleaned = raw.replaceAll(',', '').replaceAll('₹', '').trim();
    if (cleaned.isEmpty) {
      return mode == CalculatorMode.sip
          ? 'Please enter monthly SIP amount'
          : 'Please enter lumpsum investment amount';
    }
    final parsed = int.tryParse(cleaned);
    if (parsed == null) {
      return 'Enter whole rupees only (numbers without decimals)';
    }
    if (mode == CalculatorMode.sip) {
      if (parsed < minSipAmount || parsed > maxSipAmount) {
        return 'Enter an amount between ₹500 and ₹1,00,000';
      }
    } else {
      if (parsed < minLumpsumAmount || parsed > maxLumpsumAmount) {
        return 'Enter an amount between ₹1,000 and ₹1,00,00,000';
      }
    }
    return null;
  }

  static String? validateReturnRate(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) {
      return 'Please enter expected annual return (%)';
    }
    final parsed = double.tryParse(cleaned);
    if (parsed == null || !parsed.isFinite) {
      return 'Enter a valid return percentage';
    }
    if (cleaned.contains('.')) {
      final decimals = cleaned.split('.')[1];
      if (decimals.length > 2) {
        return 'Enter up to 2 decimal places';
      }
    }
    if (parsed < minReturnPercent || parsed > maxReturnPercent) {
      return 'Enter a return rate between 1% and 30%';
    }
    return null;
  }

  static String? validateYears(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) {
      return 'Please enter investment duration';
    }
    final parsed = int.tryParse(cleaned);
    if (parsed == null) {
      return 'Enter duration in whole years only';
    }
    if (parsed < minYears || parsed > maxYears) {
      return 'Enter duration between 1 and 40 years';
    }
    return null;
  }

  static CalculatorResult calculateSip({
    required double monthlyAmount,
    required double annualReturnPercent,
    required int years,
  }) {
    final breakdown = <YearlyGrowthRow>[];
    final monthlyRate = annualReturnPercent / 12.0 / 100.0;

    for (var y = 1; y <= years; y++) {
      final months = y * 12;
      final invested = monthlyAmount * months;
      final maturity =
          monthlyAmount *
          ((math.pow(1 + monthlyRate, months) - 1) / monthlyRate) *
          (1 + monthlyRate);
      breakdown.add(
        YearlyGrowthRow(
          year: y,
          investedAmount: invested,
          estimatedReturns: maturity - invested,
          totalValue: maturity,
        ),
      );
    }

    final finalRow = breakdown.last;
    return CalculatorResult(
      mode: CalculatorMode.sip,
      investedAmount: finalRow.investedAmount,
      estimatedReturns: finalRow.estimatedReturns,
      maturityValue: finalRow.totalValue,
      yearlyBreakdown: breakdown,
    );
  }


  static CalculatorResult calculateLumpsum({
    required double amount,
    required double annualReturnPercent,
    required int years,
  }) {
    final breakdown = <YearlyGrowthRow>[];
    final annualFactor = 1.0 + (annualReturnPercent / 100.0);

    for (var y = 1; y <= years; y++) {
      final maturity = amount * math.pow(annualFactor, y);
      breakdown.add(
        YearlyGrowthRow(
          year: y,
          investedAmount: amount,
          estimatedReturns: maturity - amount,
          totalValue: maturity,
        ),
      );
    }

    final finalRow = breakdown.last;
    return CalculatorResult(
      mode: CalculatorMode.lumpsum,
      investedAmount: finalRow.investedAmount,
      estimatedReturns: finalRow.estimatedReturns,
      maturityValue: finalRow.totalValue,
      yearlyBreakdown: breakdown,
    );
  }
}
