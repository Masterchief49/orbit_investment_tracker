import 'package:intl/intl.dart';

abstract final class Formatters {
  static final DateFormat _displayDateFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _shortDateFormat = DateFormat('dd MMM');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, hh:mm a');

  static String currency(
    double amount, {
    bool showSign = false,
    bool masked = false,
  }) {
    if (masked) {
      return '₹ ••••••';
    }
    final isNegative = amount < 0;
    final absValue = amount.abs();
    final fixed = absValue.toStringAsFixed(2);
    final parts = fixed.split('.');
    final grouped = _indianGroupDigits(parts[0]);
    final prefix = isNegative
        ? '-₹'
        : showSign
        ? '+₹'
        : '₹';
    return '$prefix$grouped.${parts[1]}';
  }

  static String wholeRupees(num amount, {bool masked = false}) {
    if (masked) {
      return '₹ ••••••';
    }
    final isNegative = amount < 0;
    final rounded = amount.abs().round();
    final grouped = _indianGroupDigits(rounded.toString());
    return '${isNegative ? '-' : ''}₹$grouped';
  }

  /// Formats plain Indian grouped integer without currency symbol.
  static String indianNumber(num value) {
    final isNegative = value < 0;
    final grouped = _indianGroupDigits(value.abs().round().toString());
    return '${isNegative ? '-' : ''}$grouped';
  }

  static String _indianGroupDigits(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    var remaining = digits.substring(0, digits.length - 3);
    final buffer = StringBuffer();
    while (remaining.length > 2) {
      buffer.write(',${remaining.substring(remaining.length - 2)}');
      remaining = remaining.substring(0, remaining.length - 2);
    }
    final reversedPairs = buffer.toString().split(',').where((e) => e.isNotEmpty).toList().reversed.join(',');
    if (reversedPairs.isEmpty) {
      return '$remaining,$lastThree';
    }
    return '$remaining,$reversedPairs,$lastThree';
  }

  static String signedPercent(double value, {bool masked = false}) {
    if (masked) return '••.••%';
    final sign = value >= 0 ? '+' : '-';
    return '$sign${value.abs().toStringAsFixed(2)}%';
  }

  static String percent(double value) => '${value.toStringAsFixed(2)}%';

  static String nav(double value) => '₹${value.toStringAsFixed(4)}';

  static String units(double value) => value.toStringAsFixed(3);

  static String date(String? rawDate, {String fallback = '—'}) {
    if (rawDate == null || rawDate.trim().isEmpty) return fallback;
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return rawDate;
    return _displayDateFormat.format(parsed);
  }

  static String shortDate(String? rawDate, {String fallback = '—'}) {
    if (rawDate == null || rawDate.trim().isEmpty) return fallback;
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return rawDate;
    return _shortDateFormat.format(parsed);
  }

  static String dateTime(String? rawTimestamp, {String fallback = '—'}) {
    if (rawTimestamp == null || rawTimestamp.trim().isEmpty) return fallback;
    final parsed = DateTime.tryParse(rawTimestamp)?.toLocal();
    if (parsed == null) return rawTimestamp;
    return _dateTimeFormat.format(parsed);
  }

  static String transactionTypeLabel(String raw) {
    return switch (raw.toUpperCase()) {
      'PURCHASE' => 'Purchase',
      'SIP' => 'SIP',
      'REDEMPTION' => 'Redemption',
      'SWITCH_IN' => 'Switch In',
      'SWITCH_OUT' => 'Switch Out',
      _ => 'Other',
    };
  }

  static String transactionStatusLabel(String raw) {
    return switch (raw.toUpperCase()) {
      'SUCCESS' => 'Successful',
      'PENDING' => 'Pending',
      'FAILED' => 'Failed',
      _ => 'Other',
    };
  }

  static String categoryLabel(String raw) {
    return switch (raw.toUpperCase()) {
      'EQUITY' => 'Equity',
      'DEBT' => 'Debt',
      'HYBRID' => 'Hybrid',
      'COMMODITY' => 'Commodity',
      'LIQUID' => 'Liquid',
      _ => 'Other',
    };
  }

  static String planLabel(String raw) {
    return switch (raw.toUpperCase()) {
      'DIRECT' => 'Direct',
      'REGULAR' => 'Regular',
      _ => 'Other',
    };
  }

  static String optionLabel(String raw) {
    return switch (raw.toUpperCase()) {
      'GROWTH' => 'Growth',
      'IDCW' => 'IDCW',
      _ => 'Other',
    };
  }

  static String riskLevelLabel(String raw) {
    return switch (raw.toUpperCase()) {
      'LOW' => 'Low',
      'LOW_TO_MODERATE' => 'Low to Moderate',
      'MODERATE' => 'Moderate',
      'MODERATELY_HIGH' => 'Moderately High',
      'HIGH' => 'High',
      'VERY_HIGH' => 'Very High',
      _ => 'Other',
    };
  }

  static String frequencyLabel(String raw) {
    return switch (raw.toUpperCase()) {
      'MONTHLY' => 'Monthly',
      'QUARTERLY' => 'Quarterly',
      'WEEKLY' => 'Weekly',
      _ => 'Other',
    };
  }

  static String paymentModeLabel(String raw) {
    return switch (raw.toUpperCase()) {
      'MANDATE' => 'Bank Mandate',
      'UPI' => 'UPI',
      'NET_BANKING' => 'Net Banking',
      'NEFT' => 'NEFT / RTGS',
      _ => 'Other',
    };
  }
}
