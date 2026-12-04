import 'package:orbit_investment_tracker/core/error/exceptions.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/active_sip.dart';

class ActiveSipsSummaryModel extends ActiveSipsSummary {
  const ActiveSipsSummaryModel({
    required super.activeSipCount,
    required super.totalMonthlyAmount,
    required super.sips,
    super.isFromCache,
  });

  factory ActiveSipsSummaryModel.fromJson(
    Map<String, dynamic> json, {
    bool isFromCache = false,
  }) {
    final summaryMap = json['summary'];
    final rawSips = json['sips'];
    if (summaryMap is! Map || rawSips is! List) {
      throw const ParseException('Invalid active SIPs payload');
    }

    final sips = rawSips.whereType<Map>().map((item) {
      return ActiveSip(
        sipId: item['sipId']?.toString() ?? '',
        schemeCode: item['schemeCode']?.toString() ?? '',
        schemeName: item['schemeName']?.toString() ?? '',
        folioNumber: item['folioNumber']?.toString() ?? '',
        amount: (item['amount'] as num?)?.toDouble() ?? 0.0,
        frequency: item['frequency']?.toString() ?? 'MONTHLY',
        startDate: item['startDate']?.toString() ?? '',
        endDate: item['endDate']?.toString() ?? '',
        nextInstalmentDate: item['nextInstalmentDate']?.toString() ?? '',
        instalmentsPaid: (item['instalmentsPaid'] as num?)?.toInt() ?? 0,
        totalInstalments: (item['totalInstalments'] as num?)?.toInt() ?? 0,
        status: item['status']?.toString() ?? 'ACTIVE',
      );
    }).toList();

    return ActiveSipsSummaryModel(
      activeSipCount:
          (summaryMap['activeSipCount'] as num?)?.toInt() ?? sips.length,
      totalMonthlyAmount:
          (summaryMap['totalMonthlyAmount'] as num?)?.toDouble() ?? 0.0,
      sips: sips,
      isFromCache: isFromCache,
    );
  }
}
