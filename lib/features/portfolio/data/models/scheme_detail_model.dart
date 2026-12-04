import 'package:orbit_investment_tracker/core/error/exceptions.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/entities/scheme_detail.dart';

class SchemeDetailModel extends SchemeDetail {
  const SchemeDetailModel({
    required super.schemeCode,
    required super.schemeName,
    required super.category,
    required super.subCategory,
    required super.plan,
    required super.option,
    required super.riskLevel,
    required super.holding,
    required super.fundInfo,
    super.activeSip,
    required super.navHistory,
    super.isFromCache,
  });

  factory SchemeDetailModel.fromJson(
    Map<String, dynamic> json, {
    bool isFromCache = false,
  }) {
    final holdingMap = json['holding'];
    final fundInfoMap = json['fundInfo'];
    if (holdingMap is! Map || fundInfoMap is! Map) {
      throw const ParseException('Invalid scheme detail payload');
    }

    final sipMap = json['activeSip'];
    final rawNavHistory = json['navHistory'] is List
        ? json['navHistory'] as List
        : const <dynamic>[];

    return SchemeDetailModel(
      schemeCode: json['schemeCode']?.toString() ?? '',
      schemeName: json['schemeName']?.toString() ?? '',
      category: json['category']?.toString() ?? 'OTHER',
      subCategory: json['subCategory']?.toString() ?? '',
      plan: json['plan']?.toString() ?? 'OTHER',
      option: json['option']?.toString() ?? 'OTHER',
      riskLevel: json['riskLevel']?.toString() ?? 'OTHER',
      holding: SchemeHoldingInfo(
        folioNumber: holdingMap['folioNumber']?.toString() ?? '',
        units: (holdingMap['units'] as num?)?.toDouble() ?? 0.0,
        averageNav: (holdingMap['averageNav'] as num?)?.toDouble() ?? 0.0,
        currentNav: (holdingMap['currentNav'] as num?)?.toDouble() ?? 0.0,
        navDate: holdingMap['navDate']?.toString() ?? '',
        investedAmount:
            (holdingMap['investedAmount'] as num?)?.toDouble() ?? 0.0,
        currentValue: (holdingMap['currentValue'] as num?)?.toDouble() ?? 0.0,
        returns: (holdingMap['returns'] as num?)?.toDouble() ?? 0.0,
        absoluteReturnPercent:
            (holdingMap['absoluteReturnPercent'] as num?)?.toDouble() ?? 0.0,
      ),
      fundInfo: FundInfo(
        benchmark: fundInfoMap['benchmark']?.toString() ?? '',
        fundManager: fundInfoMap['fundManager']?.toString() ?? '',
        expenseRatioPercent:
            (fundInfoMap['expenseRatioPercent'] as num?)?.toDouble() ?? 0.0,
        exitLoad: fundInfoMap['exitLoad']?.toString() ?? 'Nil',
        minSipAmount: (fundInfoMap['minSipAmount'] as num?)?.toDouble() ?? 0.0,
        minLumpsumAmount:
            (fundInfoMap['minLumpsumAmount'] as num?)?.toDouble() ?? 0.0,
      ),
      activeSip: sipMap is Map
          ? SchemeActiveSip(
              sipId: sipMap['sipId']?.toString() ?? '',
              amount: (sipMap['amount'] as num?)?.toDouble() ?? 0.0,
              frequency: sipMap['frequency']?.toString() ?? 'MONTHLY',
              nextInstalmentDate: sipMap['nextInstalmentDate']?.toString() ?? '',
            )
          : null,
      navHistory: rawNavHistory
          .whereType<Map>()
          .map(
            (e) => NavHistoryPoint(
              date: e['date']?.toString() ?? '',
              nav: (e['nav'] as num?)?.toDouble() ?? 0.0,
            ),
          )
          .toList(),
      isFromCache: isFromCache,
    );
  }
}
