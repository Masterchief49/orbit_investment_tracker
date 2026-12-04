import 'package:flutter/material.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/widgets/state_views.dart';
import 'package:orbit_investment_tracker/features/home/presentation/bloc/home_state.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/entities/transaction_item.dart';
import 'package:orbit_investment_tracker/features/transactions/presentation/widgets/transaction_row.dart';


class RecentTransactionsSection extends StatelessWidget {
  const RecentTransactionsSection({
    super.key,
    required this.sectionState,
    required this.isMasked,
    required this.onRetry,
    required this.onViewAll,
    required this.onTapTransaction,
  });

  final SectionState<List<TransactionItem>> sectionState;
  final bool isMasked;
  final VoidCallback onRetry;
  final VoidCallback onViewAll;
  final ValueChanged<TransactionItem> onTapTransaction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.recentTransactionsTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            TextButton(
              onPressed: onViewAll,
              child: const Text(AppStrings.viewAll),
            ),
          ],
        ),
        const SizedBox(height: 4),
        switch (sectionState.status) {
          SectionStatus.initial || SectionStatus.loading => const Column(
            children: [
              SkeletonBox(height: 64),
              SizedBox(height: 8),
              SkeletonBox(height: 64),
              SizedBox(height: 8),
              SkeletonBox(height: 64),
            ],
          ),
          SectionStatus.error => SectionErrorCard(
            message: sectionState.errorMessage ?? AppStrings.errUnexpected,
            onRetry: onRetry,
          ),
          SectionStatus.empty => const Card(
            child: EmptyStateView(
              message: AppStrings.noTransactionsYet,
              icon: Icons.receipt_long_outlined,
            ),
          ),
          SectionStatus.success => Card(
            child: Column(
              children: [
                for (var i = 0; i < sectionState.data!.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                  TransactionRow(
                    transaction: sectionState.data![i],
                    masked: isMasked,
                    onTap: () => onTapTransaction(sectionState.data![i]),
                  ),
                ],
              ],
            ),
          ),
        },
      ],
    );
  }
}
