import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investment_tracker/core/utils/formatters.dart';
import 'package:orbit_investment_tracker/features/calculator/domain/entities/calculator_result.dart';
import 'package:orbit_investment_tracker/features/calculator/domain/services/returns_calculator.dart';

void main() {
  group('ReturnsCalculator - Section 3.8 Reference Test Cases', () {
    test('SIP: 10,000/mo, 12%, 10 yrs', () {
      final result = ReturnsCalculator.calculateSip(
        monthlyAmount: 10000,
        annualReturnPercent: 12,
        years: 10,
      );
      expect(Formatters.wholeRupees(result.roundedInvested), '₹12,00,000');
      expect(Formatters.wholeRupees(result.roundedReturns), '₹11,23,391');
      expect(Formatters.wholeRupees(result.roundedMaturity), '₹23,23,391');
      expect(result.yearlyBreakdown.length, 10);
    });

    test('SIP: 5,000/mo, 10%, 15 yrs', () {
      final result = ReturnsCalculator.calculateSip(
        monthlyAmount: 5000,
        annualReturnPercent: 10,
        years: 15,
      );
      expect(Formatters.wholeRupees(result.roundedInvested), '₹9,00,000');
      expect(Formatters.wholeRupees(result.roundedReturns), '₹11,89,621');
      expect(Formatters.wholeRupees(result.roundedMaturity), '₹20,89,621');
    });

    test('SIP: 2,500/mo, 8%, 5 yrs', () {
      final result = ReturnsCalculator.calculateSip(
        monthlyAmount: 2500,
        annualReturnPercent: 8,
        years: 5,
      );
      expect(Formatters.wholeRupees(result.roundedInvested), '₹1,50,000');
      expect(Formatters.wholeRupees(result.roundedReturns), '₹34,917');
      expect(Formatters.wholeRupees(result.roundedMaturity), '₹1,84,917');
    });

    test('Lumpsum: 1,00,000, 12%, 10 yrs', () {
      final result = ReturnsCalculator.calculateLumpsum(
        amount: 100000,
        annualReturnPercent: 12,
        years: 10,
      );
      expect(Formatters.wholeRupees(result.roundedInvested), '₹1,00,000');
      expect(Formatters.wholeRupees(result.roundedReturns), '₹2,10,585');
      expect(Formatters.wholeRupees(result.roundedMaturity), '₹3,10,585');
    });

    test('Lumpsum: 50,000, 8%, 5 yrs', () {
      final result = ReturnsCalculator.calculateLumpsum(
        amount: 50000,
        annualReturnPercent: 8,
        years: 5,
      );
      expect(Formatters.wholeRupees(result.roundedInvested), '₹50,000');
      expect(Formatters.wholeRupees(result.roundedReturns), '₹23,466');
      expect(Formatters.wholeRupees(result.roundedMaturity), '₹73,466');
    });

    test('Lumpsum: 2,50,000, 10%, 20 yrs', () {
      final result = ReturnsCalculator.calculateLumpsum(
        amount: 250000,
        annualReturnPercent: 10,
        years: 20,
      );
      expect(Formatters.wholeRupees(result.roundedInvested), '₹2,50,000');
      expect(Formatters.wholeRupees(result.roundedReturns), '₹14,31,875');
      expect(Formatters.wholeRupees(result.roundedMaturity), '₹16,81,875');
    });
  });

  group('ReturnsCalculator - Input Validation', () {
    test('rejects out-of-range SIP amount', () {
      expect(
        ReturnsCalculator.validateAmount('400', CalculatorMode.sip),
        'Enter an amount between ₹500 and ₹1,00,000',
      );
      expect(
        ReturnsCalculator.validateAmount('150000', CalculatorMode.sip),
        'Enter an amount between ₹500 and ₹1,00,000',
      );
    });

    test('rejects non-numeric and fractional amount', () {
      expect(
        ReturnsCalculator.validateAmount('abc', CalculatorMode.lumpsum),
        isNotNull,
      );
      expect(
        ReturnsCalculator.validateAmount('5000.50', CalculatorMode.sip),
        isNotNull,
      );
    });

    test('validates return rate range and decimal precision', () {
      expect(ReturnsCalculator.validateReturnRate('12.55'), isNull);
      expect(ReturnsCalculator.validateReturnRate('12.555'), isNotNull);
      expect(ReturnsCalculator.validateReturnRate('35'), isNotNull);
    });

    test('validates whole years within 1..40', () {
      expect(ReturnsCalculator.validateYears('10'), isNull);
      expect(ReturnsCalculator.validateYears('0'), isNotNull);
      expect(ReturnsCalculator.validateYears('41'), isNotNull);
      expect(ReturnsCalculator.validateYears('5.5'), isNotNull);
    });
  });
}
