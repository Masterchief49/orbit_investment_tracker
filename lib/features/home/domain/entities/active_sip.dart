import 'package:equatable/equatable.dart';

class ActiveSip extends Equatable {
  const ActiveSip({
    required this.sipId,
    required this.schemeCode,
    required this.schemeName,
    required this.folioNumber,
    required this.amount,
    required this.frequency,
    required this.startDate,
    required this.endDate,
    required this.nextInstalmentDate,
    required this.instalmentsPaid,
    required this.totalInstalments,
    required this.status,
  });

  final String sipId;
  final String schemeCode;
  final String schemeName;
  final String folioNumber;
  final double amount;
  final String frequency;
  final String startDate;
  final String endDate;
  final String nextInstalmentDate;
  final int instalmentsPaid;
  final int totalInstalments;
  final String status;

  bool isDueSoon({DateTime? now}) {
    final parsed = DateTime.tryParse(nextInstalmentDate);
    if (parsed == null) return false;
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final dueDay = DateTime(parsed.year, parsed.month, parsed.day);
    final diff = dueDay.difference(today).inDays;
    return diff >= 0 && diff <= 7;
  }

  @override
  List<Object?> get props => [
    sipId,
    schemeCode,
    schemeName,
    folioNumber,
    amount,
    frequency,
    startDate,
    endDate,
    nextInstalmentDate,
    instalmentsPaid,
    totalInstalments,
    status,
  ];
}

class ActiveSipsSummary extends Equatable {
  const ActiveSipsSummary({
    required this.activeSipCount,
    required this.totalMonthlyAmount,
    required this.sips,
    this.isFromCache = false,
  });

  final int activeSipCount;
  final double totalMonthlyAmount;
  final List<ActiveSip> sips;
  final bool isFromCache;

  ActiveSipsSummary copyWith({bool? isFromCache}) => ActiveSipsSummary(
    activeSipCount: activeSipCount,
    totalMonthlyAmount: totalMonthlyAmount,
    sips: sips,
    isFromCache: isFromCache ?? this.isFromCache,
  );

  @override
  List<Object?> get props => [
    activeSipCount,
    totalMonthlyAmount,
    sips,
    isFromCache,
  ];
}
