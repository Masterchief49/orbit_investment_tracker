import 'package:flutter/material.dart';
import 'package:orbit_investment_tracker/core/constants/app_colors.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/utils/formatters.dart';
import 'package:orbit_investment_tracker/core/widgets/state_views.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/active_sip.dart';
import 'package:orbit_investment_tracker/features/home/presentation/bloc/home_state.dart';

class ActiveSipsSection extends StatelessWidget {
  const ActiveSipsSection({
    super.key,
    required this.sectionState,
    required this.isMasked,
    required this.onRetry,
    required this.onOpenSipCalculator,
  });

  final SectionState<ActiveSipsSummary> sectionState;
  final bool isMasked;
  final VoidCallback onRetry;
  final VoidCallback onOpenSipCalculator;

  void _showSipDetails(BuildContext context, ActiveSip sip) {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sip.schemeName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'SIP ID: ${sip.sipId} · Folio: ${sip.folioNumber}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
                const Divider(height: 24),
                _SheetRow(
                  label: 'Instalment Amount',
                  value: Formatters.currency(sip.amount, masked: isMasked),
                ),
                _SheetRow(
                  label: 'Frequency',
                  value: Formatters.frequencyLabel(sip.frequency),
                ),
                _SheetRow(
                  label: 'Next Instalment',
                  value: Formatters.date(sip.nextInstalmentDate),
                ),
                _SheetRow(
                  label: 'Start Date',
                  value: Formatters.date(sip.startDate),
                ),
                _SheetRow(
                  label: 'End Date',
                  value: Formatters.date(sip.endDate),
                ),
                _SheetRow(
                  label: 'Instalments Paid',
                  value: '${sip.instalmentsPaid} of ${sip.totalInstalments}',
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: sip.totalInstalments > 0
                      ? sip.instalmentsPaid / sip.totalInstalments
                      : 0,
                  borderRadius: BorderRadius.circular(6),
                  minHeight: 7,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = sectionState.data;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                summary != null
                    ? '${AppStrings.mySipsTitle} (${summary.activeSipCount})'
                    : AppStrings.mySipsTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (summary != null && summary.activeSipCount > 0)
              Text(
                '${Formatters.currency(summary.totalMonthlyAmount, masked: isMasked)}/mo',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        switch (sectionState.status) {
          SectionStatus.initial || SectionStatus.loading => const Column(
            children: [
              SkeletonBox(height: 82),
              SizedBox(height: 8),
              SkeletonBox(height: 82),
            ],
          ),
          SectionStatus.error => SectionErrorCard(
            message: sectionState.errorMessage ?? AppStrings.errUnexpected,
            onRetry: onRetry,
          ),
          SectionStatus.empty => Card(
            child: EmptyStateView(
              icon: Icons.autorenew_rounded,
              message: AppStrings.noActiveSips,
              actionLabel: AppStrings.startSipCalculator,
              onAction: onOpenSipCalculator,
            ),
          ),
          SectionStatus.success => Column(
            children: summary!.sips.map((sip) {
              final dueSoon = sip.isDueSoon();
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _showSipDetails(context, sip),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        sip.schemeName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                    if (dueSoon) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.pendingAmber
                                              .withValues(alpha: 0.16),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: const Text(
                                          'Due soon',
                                          style: TextStyle(
                                            color: AppColors.pendingAmber,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${Formatters.frequencyLabel(sip.frequency)} · Next: ${Formatters.date(sip.nextInstalmentDate)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.68),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                Formatters.currency(
                                  sip.amount,
                                  masked: isMasked,
                                ),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Icon(Icons.chevron_right_rounded, size: 18),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        },
      ],
    );
  }
}

class _SheetRow extends StatelessWidget {
  const _SheetRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.68),
            ),
          ),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
