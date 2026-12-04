import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orbit_investment_tracker/core/constants/app_colors.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/di/injection_container.dart';
import 'package:orbit_investment_tracker/core/widgets/state_views.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/entities/transaction_item.dart';
import 'package:orbit_investment_tracker/features/transactions/presentation/bloc/transaction_history_bloc.dart';
import 'package:orbit_investment_tracker/features/transactions/presentation/pages/transaction_detail_page.dart';
import 'package:orbit_investment_tracker/features/transactions/presentation/widgets/transaction_row.dart';

class TransactionHistoryPage extends StatelessWidget {
  const TransactionHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<TransactionHistoryBloc>()..add(const TransactionHistoryStarted()),
      child: const _TransactionHistoryView(),
    );
  }
}

class _TransactionHistoryView extends StatefulWidget {
  const _TransactionHistoryView();

  @override
  State<_TransactionHistoryView> createState() =>
      _TransactionHistoryViewState();
}

class _TransactionHistoryViewState extends State<_TransactionHistoryView> {
  final _scrollController = ScrollController();

  static const _typeFilters = <(String?, String)>[
    (null, 'All Types'),
    ('SIP', 'SIP'),
    ('PURCHASE', 'Purchase'),
    ('REDEMPTION', 'Redemption'),
    ('SWITCH_IN', 'Switch In'),
    ('SWITCH_OUT', 'Switch Out'),
  ];

  static const _statusFilters = <(String?, String)>[
    (null, 'All Status'),
    ('SUCCESS', 'Successful'),
    ('PENDING', 'Pending'),
    ('FAILED', 'Failed'),
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<TransactionHistoryBloc>().add(
        const TransactionHistoryLoadMoreRequested(),
      );
    }
  }

  void _openDetail(TransactionItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionDetailPage(
          transactionId: item.transactionId,
          previewItem: item,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.transactionHistoryTitle)),
      body: BlocBuilder<TransactionHistoryBloc, TransactionHistoryState>(
        builder: (context, state) {
          return Column(
            children: [
              _FilterChipsBar(
                selectedType: state.typeFilter,
                selectedStatus: state.statusFilter,
                typeFilters: _typeFilters,
                statusFilters: _statusFilters,
              ),
              Expanded(child: _buildBody(context, state)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, TransactionHistoryState state) {
    switch (state.status) {
      case TransactionHistoryStatus.initial:
      case TransactionHistoryStatus.loading:
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 8,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, _) => const SkeletonBox(height: 68),
        );

      case TransactionHistoryStatus.error:
        return FullScreenErrorView(
          message: state.errorMessage ?? AppStrings.errUnexpected,
          onRetry: () => context.read<TransactionHistoryBloc>().add(
            const TransactionHistoryStarted(),
          ),
        );

      case TransactionHistoryStatus.empty:
        return RefreshIndicator(
          onRefresh: () async {
            context.read<TransactionHistoryBloc>().add(
              const TransactionHistoryRefreshed(),
            );
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: 100),
              EmptyStateView(
                message: AppStrings.noTransactionsYet,
                icon: Icons.receipt_long_outlined,
              ),
            ],
          ),
        );

      case TransactionHistoryStatus.success:
        return RefreshIndicator(
          onRefresh: () async {
            context.read<TransactionHistoryBloc>().add(
              const TransactionHistoryRefreshed(),
            );
          },
          child: ListView.builder(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: state.items.length + (state.isFromCache ? 2 : 1),
            itemBuilder: (context, index) {
              if (state.isFromCache && index == 0) {
                return OfflineCacheBanner(
                  onRetry: () => context.read<TransactionHistoryBloc>().add(
                    const TransactionHistoryRefreshed(),
                  ),
                );
              }
              final itemIndex = state.isFromCache ? index - 1 : index;

              if (itemIndex < state.items.length) {
                final item = state.items[itemIndex];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: TransactionRow(
                      transaction: item,
                      onTap: () => _openDetail(item),
                    ),
                  ),
                );
              }

              return _PaginationFooter(state: state);
            },
          ),
        );
    }
  }
}

class _FilterChipsBar extends StatelessWidget {
  const _FilterChipsBar({
    required this.selectedType,
    required this.selectedStatus,
    required this.typeFilters,
    required this.statusFilters,
  });

  final String? selectedType;
  final String? selectedStatus;
  final List<(String?, String)> typeFilters;
  final List<(String?, String)> statusFilters;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TransactionHistoryBloc>();
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Column(
        children: [
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: typeFilters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final (value, label) = typeFilters[index];
                final isSelected = selectedType == value;
                return ChoiceChip(
                  label: Text(label),
                  selected: isSelected,
                  onSelected: (_) {
                    bloc.add(
                      TransactionHistoryFilterChanged(
                        typeFilter: value,
                        clearType: value == null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: statusFilters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final (value, label) = statusFilters[index];
                final isSelected = selectedStatus == value;
                return FilterChip(
                  label: Text(label),
                  selected: isSelected,
                  onSelected: (_) {
                    bloc.add(
                      TransactionHistoryFilterChanged(
                        statusFilter: value,
                        clearStatus: value == null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({required this.state});
  final TransactionHistoryState state;

  @override
  Widget build(BuildContext context) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }

    if (state.loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.lossRed,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    state.loadMoreError!,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                TextButton(
                  onPressed: () => context.read<TransactionHistoryBloc>().add(
                    const TransactionHistoryLoadMoreRequested(),
                  ),
                  child: const Text(AppStrings.retry),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!state.hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Center(
          child: Text(
            AppStrings.endOfList,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
