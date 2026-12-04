import 'package:orbit_investment_tracker/core/error/exceptions.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/entities/transaction_detail.dart';

class TransactionDetailModel extends TransactionDetail {
  const TransactionDetailModel({
    required super.transactionId,
    required super.schemeCode,
    required super.schemeName,
    required super.category,
    required super.folioNumber,
    required super.transactionType,
    super.sipId,
    super.instalmentNumber,
    required super.transactionDate,
    required super.status,
    required super.statusMessage,
    required super.amount,
    super.nav,
    super.navDate,
    super.units,
    required super.charges,
    required super.netAmount,
    required super.paymentMode,
    required super.bankName,
    required super.maskedAccountNumber,
    super.failureReason,
    required super.statusHistory,
    super.isFromCache,
  });

  factory TransactionDetailModel.fromJson(
    Map<String, dynamic> json, {
    bool isFromCache = false,
  }) {
    final id = json['transactionId']?.toString() ?? '';
    if (id.isEmpty) {
      throw const ParseException('Missing transactionId in detail payload');
    }

    final rawCharges = json['charges'] is Map
        ? Map<String, dynamic>.from(json['charges'] as Map)
        : const <String, dynamic>{};

    final rawHistory = json['statusHistory'] is List
        ? json['statusHistory'] as List
        : const <dynamic>[];

    return TransactionDetailModel(
      transactionId: id,
      schemeCode: json['schemeCode']?.toString() ?? '',
      schemeName: json['schemeName']?.toString() ?? '',
      category: json['category']?.toString() ?? 'OTHER',
      folioNumber: json['folioNumber']?.toString() ?? '',
      transactionType: json['transactionType']?.toString() ?? 'OTHER',
      sipId: json['sipId']?.toString(),
      instalmentNumber: (json['instalmentNumber'] as num?)?.toInt(),
      transactionDate: json['transactionDate']?.toString() ?? '',
      status: json['status']?.toString() ?? 'OTHER',
      statusMessage: json['statusMessage']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      nav: (json['nav'] as num?)?.toDouble(),
      navDate: json['navDate']?.toString(),
      units: (json['units'] as num?)?.toDouble(),
      charges: TransactionCharges(
        stampDuty: (rawCharges['stampDuty'] as num?)?.toDouble() ?? 0.0,
        stt: (rawCharges['stt'] as num?)?.toDouble() ?? 0.0,
        exitLoad: (rawCharges['exitLoad'] as num?)?.toDouble() ?? 0.0,
        totalCharges: (rawCharges['totalCharges'] as num?)?.toDouble() ?? 0.0,
      ),
      netAmount: (json['netAmount'] as num?)?.toDouble() ?? 0.0,
      paymentMode: json['paymentMode']?.toString() ?? 'OTHER',
      bankName: json['bankName']?.toString() ?? '',
      maskedAccountNumber: json['maskedAccountNumber']?.toString() ?? '',
      failureReason: json['failureReason']?.toString(),
      statusHistory: rawHistory
          .whereType<Map>()
          .map(
            (e) => StatusHistoryStep(
              label: e['label']?.toString() ?? '',
              timestamp: e['timestamp']?.toString() ?? '',
            ),
          )
          .toList(),
      isFromCache: isFromCache,
    );
  }
}
