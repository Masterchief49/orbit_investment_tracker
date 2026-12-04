import 'package:equatable/equatable.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/active_sip.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/portfolio_dashboard.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/entities/transaction_item.dart';

enum SectionStatus { initial, loading, success, empty, error }

class SectionState<T> extends Equatable {
  const SectionState({
    this.status = SectionStatus.initial,
    this.data,
    this.errorMessage,
  });

  final SectionStatus status;
  final T? data;
  final String? errorMessage;

  SectionState<T> copyWith({
    SectionStatus? status,
    T? data,
    String? Function()? errorMessage,
  }) {
    return SectionState<T>(
      status: status ?? this.status,
      data: data ?? this.data,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, data, errorMessage];
}

class HomeState extends Equatable {
  const HomeState({
    this.dashboard = const SectionState<PortfolioDashboard>(),
    this.sips = const SectionState<ActiveSipsSummary>(),
    this.recentTransactions = const SectionState<List<TransactionItem>>(),
    this.isAmountMasked = false,
  });

  final SectionState<PortfolioDashboard> dashboard;
  final SectionState<ActiveSipsSummary> sips;
  final SectionState<List<TransactionItem>> recentTransactions;
  final bool isAmountMasked;

  bool get anyFromCache =>
      (dashboard.data?.isFromCache ?? false) ||
      (sips.data?.isFromCache ?? false);

  HomeState copyWith({
    SectionState<PortfolioDashboard>? dashboard,
    SectionState<ActiveSipsSummary>? sips,
    SectionState<List<TransactionItem>>? recentTransactions,
    bool? isAmountMasked,
  }) {
    return HomeState(
      dashboard: dashboard ?? this.dashboard,
      sips: sips ?? this.sips,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      isAmountMasked: isAmountMasked ?? this.isAmountMasked,
    );
  }

  @override
  List<Object?> get props => [
    dashboard,
    sips,
    recentTransactions,
    isAmountMasked,
  ];
}
