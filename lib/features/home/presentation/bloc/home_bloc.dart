import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/active_sip.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/portfolio_dashboard.dart';
import 'package:orbit_investment_tracker/features/home/domain/usecases/home_usecases.dart';
import 'package:orbit_investment_tracker/features/home/presentation/bloc/home_event.dart';
import 'package:orbit_investment_tracker/features/home/presentation/bloc/home_state.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/entities/transaction_item.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/usecases/transaction_usecases.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    required this._getDashboard,
    required this._getActiveSips,
    required this._getTransactions,
  }) : super(const HomeState()) {
    on<HomeStarted>(_onLoadAll);
    on<HomeRefreshRequested>(_onLoadAll);
    on<HomeRetrySummaryRequested>(_onRetrySummary);
    on<HomeRetrySipsRequested>(_onRetrySips);
    on<HomeRetryTransactionsRequested>(_onRetryTransactions);
    on<HomePrivacyMaskToggled>(_onPrivacyMaskToggled);
  }

  final GetPortfolioDashboardUseCase _getDashboard;
  final GetActiveSipsUseCase _getActiveSips;
  final GetTransactionsUseCase _getTransactions;

  Future<void> _onLoadAll(HomeEvent event, Emitter<HomeState> emit) async {
    emit(
      state.copyWith(
        dashboard: state.dashboard.copyWith(
          status: SectionStatus.loading,
          errorMessage: () => null,
        ),
        sips: state.sips.copyWith(
          status: SectionStatus.loading,
          errorMessage: () => null,
        ),
        recentTransactions: state.recentTransactions.copyWith(
          status: SectionStatus.loading,
          errorMessage: () => null,
        ),
      ),
    );

    // Fire all 3 requests concurrently so each section renders as soon as it resolves.
    await Future.wait([
      _fetchDashboard(emit),
      _fetchSips(emit),
      _fetchRecentTransactions(emit),
    ]);
  }

  Future<void> _onRetrySummary(
    HomeRetrySummaryRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(
      state.copyWith(
        dashboard: state.dashboard.copyWith(
          status: SectionStatus.loading,
          errorMessage: () => null,
        ),
      ),
    );
    await _fetchDashboard(emit);
  }

  Future<void> _onRetrySips(
    HomeRetrySipsRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(
      state.copyWith(
        sips: state.sips.copyWith(
          status: SectionStatus.loading,
          errorMessage: () => null,
        ),
      ),
    );
    await _fetchSips(emit);
  }

  Future<void> _onRetryTransactions(
    HomeRetryTransactionsRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(
      state.copyWith(
        recentTransactions: state.recentTransactions.copyWith(
          status: SectionStatus.loading,
          errorMessage: () => null,
        ),
      ),
    );
    await _fetchRecentTransactions(emit);
  }

  void _onPrivacyMaskToggled(
    HomePrivacyMaskToggled event,
    Emitter<HomeState> emit,
  ) {
    emit(state.copyWith(isAmountMasked: !state.isAmountMasked));
  }

  Future<void> _fetchDashboard(Emitter<HomeState> emit) async {
    final result = await _getDashboard();
    if (result.data != null) {
      emit(
        state.copyWith(
          dashboard: SectionState<PortfolioDashboard>(
            status: SectionStatus.success,
            data: result.data,
          ),
        ),
      );
    } else {
      emit(
        state.copyWith(
          dashboard: SectionState<PortfolioDashboard>(
            status: SectionStatus.error,
            errorMessage: result.failure?.message ?? 'Unable to load summary.',
          ),
        ),
      );
    }
  }

  Future<void> _fetchSips(Emitter<HomeState> emit) async {
    final result = await _getActiveSips();
    if (result.data != null) {
      final isEmpty = result.data!.sips.isEmpty;
      emit(
        state.copyWith(
          sips: SectionState<ActiveSipsSummary>(
            status: isEmpty ? SectionStatus.empty : SectionStatus.success,
            data: result.data,
          ),
        ),
      );
    } else {
      emit(
        state.copyWith(
          sips: SectionState<ActiveSipsSummary>(
            status: SectionStatus.error,
            errorMessage: result.failure?.message ?? 'Unable to load SIPs.',
          ),
        ),
      );
    }
  }

  Future<void> _fetchRecentTransactions(Emitter<HomeState> emit) async {
    final result = await _getTransactions(page: 1, limit: 5);
    if (result.pageData != null) {
      final items = result.pageData!.items.take(5).toList();
      emit(
        state.copyWith(
          recentTransactions: SectionState<List<TransactionItem>>(
            status: items.isEmpty ? SectionStatus.empty : SectionStatus.success,
            data: items,
          ),
        ),
      );
    } else {
      emit(
        state.copyWith(
          recentTransactions: SectionState<List<TransactionItem>>(
            status: SectionStatus.error,
            errorMessage:
                result.failure?.message ?? 'Unable to load recent transactions.',
          ),
        ),
      );
    }
  }
}
