import 'package:equatable/equatable.dart';

class TransactionCharges extends Equatable {
  const TransactionCharges({
    required this.stampDuty,
    required this.stt,
    required this.exitLoad,
    required this.totalCharges,
  });

  final double stampDuty;
  final double stt;
  final double exitLoad;
  final double totalCharges;

  @override
  List<Object?> get props => [stampDuty, stt, exitLoad, totalCharges];
}

class StatusHistoryStep extends Equatable {
  const StatusHistoryStep({required this.label, required this.timestamp});

  final String label;
  final String timestamp;

  @override
  List<Object?> get props => [label, timestamp];
}

class TransactionDetail extends Equatable {
  const TransactionDetail({
    required this.transactionId,
    required this.schemeCode,
    required this.schemeName,
    required this.category,
    required this.folioNumber,
    required this.transactionType,
    this.sipId,
    this.instalmentNumber,
    required this.transactionDate,
    required this.status,
    required this.statusMessage,
    required this.amount,
    this.nav,
    this.navDate,
    this.units,
    required this.charges,
    required this.netAmount,
    required this.paymentMode,
    required this.bankName,
    required this.maskedAccountNumber,
    this.failureReason,
    required this.statusHistory,
    this.isFromCache = false,
  });

  final String transactionId;
  final String schemeCode;
  final String schemeName;
  final String category;
  final String folioNumber;
  final String transactionType;
  final String? sipId;
  final int? instalmentNumber;
  final String transactionDate;
  final String status;
  final String statusMessage;
  final double amount;
  final double? nav;
  final String? navDate;
  final double? units;
  final TransactionCharges charges;
  final double netAmount;
  final String paymentMode;
  final String bankName;
  final String maskedAccountNumber;
  final String? failureReason;
  final List<StatusHistoryStep> statusHistory;
  final bool isFromCache;

  @override
  List<Object?> get props => [
    transactionId,
    schemeCode,
    schemeName,
    category,
    folioNumber,
    transactionType,
    sipId,
    instalmentNumber,
    transactionDate,
    status,
    statusMessage,
    amount,
    nav,
    navDate,
    units,
    charges,
    netAmount,
    paymentMode,
    bankName,
    maskedAccountNumber,
    failureReason,
    statusHistory,
    isFromCache,
  ];
}
