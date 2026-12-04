import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/portfolio_dashboard.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/entities/portfolio_holdings.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/usecases/portfolio_usecases.dart';

enum PortfolioSortOption { currentValueDesc, returnsPercentDesc, schemeNameAsc }

sealed class PortfolioEvent extends Equatable {
  const PortfolioEvent();

  @override
  List<Object?> get props => [];
}

final class PortfolioStarted extends PortfolioEvent {
  const PortfolioStarted();
}

final class PortfolioRefreshed extends PortfolioEvent {
  const PortfolioRefreshed();
}

final class PortfolioSortChanged extends PortfolioEvent {
  const PortfolioSortChanged(this.sortOption);
  final PortfolioSortOption sortOption;

  @override
  List<Object?> get props => [sortOption];
}

final class PortfolioCategoryFilterChanged extends PortfolioEvent {
  const PortfolioCategoryFilterChanged(this.category);
  final String? category;

  @override
  List<Object?> get props => [category];
}

enum PortfolioStatus { initial, loading, success, empty, error }

class PortfolioState extends Equatable {
  const PortfolioState({
    this.status = PortfolioStatus.initial,
    this.asOnDate = '',
    this.summary,
    this.allHoldings = const [],
    this.visibleHoldings = const [],
    this.sortOption = PortfolioSortOption.currentValueDesc,
    this.selectedCategory,
    this.errorMessage,
    this.isFromCache = false,
  });

  final PortfolioStatus status;
  final String asOnDate;
  final PortfolioSummary? summary;
  final List<HoldingItem> allHoldings;
  final List<HoldingItem> visibleHoldings;
  final PortfolioSortOption sortOption;
  final String? selectedCategory;
  final String? errorMessage;
  final bool isFromCache;

  PortfolioState copyWith({
    PortfolioStatus? status,
    String? asOnDate,
    PortfolioSummary? summary,
    List<HoldingItem>? allHoldings,
    List<HoldingItem>? visibleHoldings,
    PortfolioSortOption? sortOption,
    String? Function()? selectedCategory,
    String? Function()? errorMessage,
    bool? isFromCache,
  }) {
    return PortfolioState(
      status: status ?? this.status,
      asOnDate: asOnDate ?? this.asOnDate,
      summary: summary ?? this.summary,
      allHoldings: allHoldings ?? this.allHoldings,
      visibleHoldings: visibleHoldings ?? this.visibleHoldings,
      sortOption: sortOption ?? this.sortOption,
      selectedCategory: selectedCategory != null
          ? selectedCategory()
          : this.selectedCategory,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }

  @override
  List<Object?> get props => [
    status,
    asOnDate,
    summary,
    allHoldings,
    visibleHoldings,
    sortOption,
    selectedCategory,
    errorMessage,
    isFromCache,
  ];
}

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  PortfolioBloc(this._getPortfolioHoldings) : super(const PortfolioState()) {
    on<PortfolioStarted>(_onLoad);
    on<PortfolioRefreshed>(_onLoad);
    on<PortfolioSortChanged>(_onSortChanged);
    on<PortfolioCategoryFilterChanged>(_onFilterChanged);
  }

  final GetPortfolioHoldingsUseCase _getPortfolioHoldings;

  Future<void> _onLoad(
    PortfolioEvent event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(
      state.copyWith(
        status: PortfolioStatus.loading,
        errorMessage: () => null,
      ),
    );

    final result = await _getPortfolioHoldings();

    if (result.holdings != null) {
      final data = result.holdings!;
      if (data.holdings.isEmpty) {
        emit(
          state.copyWith(
            status: PortfolioStatus.empty,
            asOnDate: data.asOnDate,
            summary: data.summary,
            allHoldings: const [],
            visibleHoldings: const [],
            isFromCache: data.isFromCache,
          ),
        );
        return;
      }

      final visible = _applyFilterAndSort(
        data.holdings,
        category: state.selectedCategory,
        sortOption: state.sortOption,
      );

      emit(
        state.copyWith(
          status: PortfolioStatus.success,
          asOnDate: data.asOnDate,
          summary: data.summary,
          allHoldings: data.holdings,
          visibleHoldings: visible,
          isFromCache: data.isFromCache,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: PortfolioStatus.error,
          errorMessage: () =>
              result.failure?.message ?? AppStrings.errUnexpected,
        ),
      );
    }
  }

  void _onSortChanged(
    PortfolioSortChanged event,
    Emitter<PortfolioState> emit,
  ) {
    final visible = _applyFilterAndSort(
      state.allHoldings,
      category: state.selectedCategory,
      sortOption: event.sortOption,
    );
    emit(state.copyWith(sortOption: event.sortOption, visibleHoldings: visible));
  }

  void _onFilterChanged(
    PortfolioCategoryFilterChanged event,
    Emitter<PortfolioState> emit,
  ) {
    final visible = _applyFilterAndSort(
      state.allHoldings,
      category: event.category,
      sortOption: state.sortOption,
    );
    emit(
      state.copyWith(
        selectedCategory: () => event.category,
        visibleHoldings: visible,
      ),
    );
  }

  List<HoldingItem> _applyFilterAndSort(
    List<HoldingItem> source, {
    required String? category,
    required PortfolioSortOption sortOption,
  }) {
    final filtered = source.where((item) {
      if (category == null || category.isEmpty) return true;
      return item.category.toUpperCase() == category.toUpperCase();
    }).toList();

    switch (sortOption) {
      case PortfolioSortOption.currentValueDesc:
        filtered.sort((a, b) => b.currentValue.compareTo(a.currentValue));
      case PortfolioSortOption.returnsPercentDesc:
        filtered.sort(
          (a, b) => b.absoluteReturnPercent.compareTo(a.absoluteReturnPercent),
        );
      case PortfolioSortOption.schemeNameAsc:
        filtered.sort((a, b) => a.schemeName.compareTo(b.schemeName));
    }
    return filtered;
  }
}
