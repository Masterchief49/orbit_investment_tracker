import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orbit_investment_tracker/core/constants/app_colors.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/di/injection_container.dart';
import 'package:orbit_investment_tracker/core/utils/formatters.dart';
import 'package:orbit_investment_tracker/core/widgets/state_views.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/entities/scheme_detail.dart';
import 'package:orbit_investment_tracker/features/portfolio/presentation/bloc/scheme_detail_bloc.dart';

class SchemeDetailPage extends StatelessWidget {
  const SchemeDetailPage({
    super.key,
    required this.schemeCode,
    required this.folioNumber,
  });

  final String schemeCode;
  final String folioNumber;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SchemeDetailBloc>()
        ..add(
          SchemeDetailRequested(
            schemeCode: schemeCode,
            folioNumber: folioNumber,
          ),
        ),
      child: _SchemeDetailView(
        schemeCode: schemeCode,
        folioNumber: folioNumber,
      ),
    );
  }
}

class _SchemeDetailView extends StatelessWidget {
  const _SchemeDetailView({
    required this.schemeCode,
    required this.folioNumber,
  });

  final String schemeCode;
  final String folioNumber;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.schemeDetailsTitle)),
      body: BlocBuilder<SchemeDetailBloc, SchemeDetailState>(
        builder: (context, state) {
          return switch (state) {
            SchemeDetailLoading() => ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                SkeletonBox(height: 110),
                SizedBox(height: 14),
                SkeletonBox(height: 200),
                SizedBox(height: 14),
                SkeletonBox(height: 170),
              ],
            ),
            SchemeDetailNotFound() => FullScreenErrorView(
              icon: Icons.search_off_rounded,
              message: AppStrings.schemeNotFound,
              actionLabel: 'Go Back',
              onRetry: () => Navigator.of(context).maybePop(),
            ),
            SchemeDetailError(message: final msg) => FullScreenErrorView(
              message: msg,
              onRetry: () => context.read<SchemeDetailBloc>().add(
                SchemeDetailRequested(
                  schemeCode: schemeCode,
                  folioNumber: folioNumber,
                ),
              ),
            ),
            SchemeDetailLoaded(detail: final detail) => _SchemeDetailBody(
              detail: detail,
            ),
          };
        },
      ),
    );
  }
}

class _SchemeDetailBody extends StatelessWidget {
  const _SchemeDetailBody({required this.detail});
  final SchemeDetail detail;

  Color _riskColor(String riskLevel) {
    return switch (riskLevel.toUpperCase()) {
      'LOW' || 'LOW_TO_MODERATE' => AppColors.gainGreen,
      'MODERATE' || 'MODERATELY_HIGH' => AppColors.pendingAmber,
      'HIGH' || 'VERY_HIGH' => AppColors.lossRed,
      _ => AppColors.unknownAllocationColor,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final holding = detail.holding;
    final isGain = holding.returns >= 0;
    final returnColor = isGain ? AppColors.gainGreen : AppColors.lossRed;
    final riskColor = _riskColor(detail.riskLevel);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        if (detail.isFromCache) const OfflineCacheBanner(),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail.schemeName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _TagChip(
                      label:
                          '${Formatters.categoryLabel(detail.category)} · ${detail.subCategory}',
                      color: theme.colorScheme.primary,
                    ),
                    _TagChip(
                      label:
                          '${Formatters.planLabel(detail.plan)} · ${Formatters.optionLabel(detail.option)}',
                      color: AppColors.secondaryBlue,
                    ),
                    _TagChip(
                      label:
                          'Risk: ${Formatters.riskLevelLabel(detail.riskLevel)}',
                      color: riskColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Holding',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                _DetailRow(label: 'Folio Number', value: holding.folioNumber),
                _DetailRow(
                  label: 'Units',
                  value: Formatters.units(holding.units),
                ),
                _DetailRow(
                  label: 'Average NAV',
                  value: Formatters.nav(holding.averageNav),
                ),
                _DetailRow(
                  label: 'Current NAV (${Formatters.date(holding.navDate)})',
                  value: Formatters.nav(holding.currentNav),
                ),
                const Divider(height: 20),
                _DetailRow(
                  label: 'Invested Amount',
                  value: Formatters.currency(holding.investedAmount),
                ),
                _DetailRow(
                  label: 'Current Value',
                  value: Formatters.currency(holding.currentValue),
                  bold: true,
                ),
                _DetailRow(
                  label: 'Returns',
                  value:
                      '${Formatters.currency(holding.returns, showSign: true)} (${Formatters.signedPercent(holding.absoluteReturnPercent)})',
                  valueColor: returnColor,
                  bold: true,
                ),
              ],
            ),
          ),
        ),
        if (detail.activeSip != null) ...[
          const SizedBox(height: 14),
          Card(
            color: AppColors.gainGreen.withValues(alpha: 0.08),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.autorenew_rounded,
                        color: AppColors.gainGreen,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Active SIP',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.gainGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _DetailRow(
                    label: 'Instalment Amount',
                    value: Formatters.currency(detail.activeSip!.amount),
                    bold: true,
                  ),
                  _DetailRow(
                    label: 'Frequency',
                    value: Formatters.frequencyLabel(
                      detail.activeSip!.frequency,
                    ),
                  ),
                  _DetailRow(
                    label: 'Next Instalment Date',
                    value: Formatters.date(
                      detail.activeSip!.nextInstalmentDate,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fund Information',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                _DetailRow(
                  label: 'Benchmark',
                  value: detail.fundInfo.benchmark,
                ),
                _DetailRow(
                  label: 'Fund Manager',
                  value: detail.fundInfo.fundManager,
                ),
                _DetailRow(
                  label: 'Expense Ratio',
                  value: Formatters.percent(
                    detail.fundInfo.expenseRatioPercent,
                  ),
                ),
                _DetailRow(
                  label: 'Exit Load',
                  value: detail.fundInfo.exitLoad,
                ),
                _DetailRow(
                  label: 'Min. SIP Amount',
                  value: Formatters.currency(detail.fundInfo.minSipAmount),
                ),
                _DetailRow(
                  label: 'Min. Lumpsum Amount',
                  value: Formatters.currency(detail.fundInfo.minLumpsumAmount),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
