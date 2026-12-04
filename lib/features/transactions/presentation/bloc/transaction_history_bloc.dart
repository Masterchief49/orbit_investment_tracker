import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orbit_investment_tracker/core/constants/api_constants.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/entities/transaction_item.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/usecases/transaction_usecases.dart';

sealed class TransactionHistoryEvent extends Equatable {
  const TransactionHistoryEvent();

  @override
  List<Object?> get props => [];
}

final class TransactionHistoryStarted extends TransactionHistoryEvent {
  const TransactionHistoryStarted();
}

final class TransactionHistoryRefreshed extends TransactionHistoryEvent {
  const TransactionHistoryRefreshed();
}

final class TransactionHistoryLoadMoreRequested
    extends TransactionHistoryEvent {
  const TransactionHistoryLoadMoreRequested();
}

final class TransactionHistoryFilterChanged extends TransactionHistoryEvent {
  const TransactionHistoryFilterChanged({
    this.typeFilter,
    this.statusFilter,
    this.clearType = false,
    this.clearStatus = false,
  });

  final String? typeFilter;
  final String? statusFilter;
  final bool clearType;
  final bool clearStatus;

  @override
  List<Object?> get props => [
    typeFilter,
    statusFilter,
    clearType,
    clearStatus,
  ];
}

enum TransactionHistoryStatus { initial, loading, success, empty, error }

class TransactionHistoryState extends Equatable {
  const TransactionHistoryState({
    this.status = TransactionHistoryStatus.initial,
    this.items = const [],
    this.currentPage = 1,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.loadMoreError,
    this.errorMessage,
    this.typeFilter,
    this.statusFilter,
    this.isFromCache = false,
  });

  final TransactionHistoryStatus status;
  final List<TransactionItem> items;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final String? loadMoreError;
  final String? errorMessage;
  final String? typeFilter;
  final String? statusFilter;
  final bool isFromCache;

  TransactionHistoryState copyWith({
    TransactionHistoryStatus? status,
    List<TransactionItem>? items,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    String? Function()? loadMoreError,
    String? Function()? errorMessage,
    String? Function()? typeFilter,
    String? Function()? statusFilter,
    bool? isFromCache,
  }) {
    return TransactionHistoryState(
      status: status ?? this.status,
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: loadMoreError != null
          ? loadMoreError()
          : this.loadMoreError,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      typeFilter: typeFilter != null ? typeFilter() : this.typeFilter,
      statusFilter: statusFilter != null ? statusFilter() : this.statusFilter,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    currentPage,
    hasMore,
    isLoadingMore,
    loadMoreError,
    errorMessage,
    typeFilter,
    statusFilter,
    isFromCache,
  ];
}

class TransactionHistoryBloc
    extends Bloc<TransactionHistoryEvent, TransactionHistoryState> {
  TransactionHistoryBloc(this._getTransactions)
    : super(const TransactionHistoryState()) {
    on<TransactionHistoryStarted>(_onFetchFirstPage);
    on<TransactionHistoryRefreshed>(_onFetchFirstPage);
    on<TransactionHistoryLoadMoreRequested>(_onLoadMore);
    on<TransactionHistoryFilterChanged>(_onFilterChanged);
  }

  final GetTransactionsUseCase _getTransactions;
  int? _inFlightPage;

  Future<void> _onFetchFirstPage(
    TransactionHistoryEvent event,
    Emitter<TransactionHistoryState> emit,
  ) async {
    _inFlightPage = 1;
    emit(
      state.copyWith(
        status: TransactionHistoryStatus.loading,
        currentPage: 1,
        hasMore: true,
        isLoadingMore: false,
        loadMoreError: () => null,
        errorMessage: () => null,
      ),
    );

    final result = await _getTransactions(
      page: 1,
      limit: ApiConstants.defaultTransactionPageSize,
      typeFilter: state.typeFilter,
      statusFilter: state.statusFilter,
    );
    _inFlightPage = null;

    if (result.pageData != null) {
      final page = result.pageData!;
      emit(
        state.copyWith(
          status: page.items.isEmpty
              ? TransactionHistoryStatus.empty
              : TransactionHistoryStatus.success,
          items: page.items,
          currentPage: 1,
          hasMore: page.hasMore,
          isFromCache: page.isFromCache,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: TransactionHistoryStatus.error,
          items: const [],
          errorMessage: () =>
              result.failure?.message ?? 'Failed to load transactions.',
        ),
      );
    }
  }

  Future<void> _onLoadMore(
    TransactionHistoryLoadMoreRequested event,
    Emitter<TransactionHistoryState> emit,
  ) async {
    final nextPage = state.currentPage + 1;
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status == TransactionHistoryStatus.loading ||
        _inFlightPage == nextPage) {
      return;
    }

    _inFlightPage = nextPage;
    emit(
      state.copyWith(isLoadingMore: true, loadMoreError: () => null),
    );

    final result = await _getTransactions(
      page: nextPage,
      limit: ApiConstants.defaultTransactionPageSize,
      typeFilter: state.typeFilter,
      statusFilter: state.statusFilter,
    );
    _inFlightPage = null;

    if (result.pageData != null) {
      final page = result.pageData!;
      final existingIds = state.items.map((e) => e.transactionId).toSet();
      final dedupedNew = page.items
          .where((e) => !existingIds.contains(e.transactionId))
          .toList();

      emit(
        state.copyWith(
          status: TransactionHistoryStatus.success,
          items: [...state.items, ...dedupedNew],
          currentPage: page.page,
          hasMore: page.hasMore,
          isLoadingMore: false,
          loadMoreError: () => null,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isLoadingMore: false,
          loadMoreError: () =>
              result.failure?.message ?? 'Failed to load more transactions.',
        ),
      );
    }
  }

  Future<void> _onFilterChanged(
    TransactionHistoryFilterChanged event,
    Emitter<TransactionHistoryState> emit,
  ) async {
    final nextType = event.clearType
        ? null
        : (event.typeFilter ?? state.typeFilter);
    final nextStatus = event.clearStatus
        ? null
        : (event.statusFilter ?? state.statusFilter);

    emit(
      state.copyWith(
        typeFilter: () => nextType,
        statusFilter: () => nextStatus,
      ),
    );

    await _onFetchFirstPage(event, emit);
  }
}
