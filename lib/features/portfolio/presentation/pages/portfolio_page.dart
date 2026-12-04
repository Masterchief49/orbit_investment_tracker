import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orbit_investment_tracker/core/constants/app_colors.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/utils/formatters.dart';
import 'package:orbit_investment_tracker/core/widgets/state_views.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/portfolio_dashboard.dart';
import 'package:orbit_investment_tracker/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:orbit_investment_tracker/features/portfolio/presentation/pages/scheme_detail_page.dart';
import 'package:orbit_investment_tracker/features/portfolio/presentation/widgets/holding_card.dart';


class PortfolioPage extends StatelessWidget {
  const PortfolioPage({super.key});

  static const _categories = <(String?, String)>[
    (null, 'All'),
    ('EQUITY', 'Equity'),
    ('DEBT', 'Debt'),
    ('HYBRID', 'Hybrid'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.portfolioTitle)),
      body: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: (context, state) {
          final bloc = context.read<PortfolioBloc>();

          switch (state.status) {
            case PortfolioStatus.initial:
            case PortfolioStatus.loading:
              return ListView(
                padding: const EdgeInsets.all(16),
                children: const [
                  SkeletonBox(height: 150),
                  SizedBox(height: 16),
                  SkeletonBox(height: 130),
                  SizedBox(height: 12),
                  SkeletonBox(height: 130),
                  SizedBox(height: 12),
                  SkeletonBox(height: 130),
                ],
              );

            case PortfolioStatus.error:
              return FullScreenErrorView(
                message: state.errorMessage ?? AppStrings.errUnexpected,
                onRetry: () => bloc.add(const PortfolioStarted()),
              );

            case PortfolioStatus.empty:
              return RefreshIndicator(
                onRefresh: () async => bloc.add(const PortfolioRefreshed()),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 110),
                    EmptyStateView(
                      message: AppStrings.noInvestmentsYet,
                      icon: Icons.account_balance_wallet_outlined,
                    ),
                  ],
                ),
              );

            case PortfolioStatus.success:
              return RefreshIndicator(
                onRefresh: () async => bloc.add(const PortfolioRefreshed()),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      sliver: SliverList.list(
                        children: [
                          if (state.isFromCache)
                            OfflineCacheBanner(
                              onRetry: () =>
                                  bloc.add(const PortfolioRefreshed()),
                            ),
                          if (state.summary != null) ...[
                            _PortfolioSummaryHeader(
                              summary: state.summary!,
                              asOnDate: state.asOnDate,
                            ),
                            const SizedBox(height: 16),
                          ],
                          // Category filter & sort bar (POR-05)
                          Row(
                            children: [
                              Expanded(
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: _categories.map((cat) {
                                      final (code, label) = cat;
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          right: 8,
                                        ),
                                        child: ChoiceChip(
                                          label: Text(label),
                                          selected:
                                              state.selectedCategory == code,
                                          onSelected: (_) => bloc.add(
                                            PortfolioCategoryFilterChanged(
                                              code,
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                              PopupMenuButton<PortfolioSortOption>(
                                tooltip: 'Sort holdings',
                                initialValue: state.sortOption,
                                onSelected: (opt) =>
                                    bloc.add(PortfolioSortChanged(opt)),
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: PortfolioSortOption.currentValueDesc,
                                    child: Text('Value (High to Low)'),
                                  ),
                                  PopupMenuItem(
                                    value:
                                        PortfolioSortOption.returnsPercentDesc,
                                    child: Text('Returns % (High to Low)'),
                                  ),
                                  PopupMenuItem(
                                    value: PortfolioSortOption.schemeNameAsc,
                                    child: Text('Scheme Name (A–Z)'),
                                  ),
                                ],
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.outline.withValues(
                                        alpha: 0.35,
                                      ),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.sort_rounded, size: 18),
                                      SizedBox(width: 4),
                                      Text(
                                        'Sort',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (state.visibleHoldings.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 40),
                              child: EmptyStateView(
                                message: 'No holdings match this category.',
                                icon: Icons.filter_list_off_rounded,
                              ),
                            )
                          else
                            ...state.visibleHoldings.map(
                              (holding) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: HoldingCard(
                                  holding: holding,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => SchemeDetailPage(
                                          schemeCode: holding.schemeCode,
                                          folioNumber: holding.folioNumber,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
          }
        },
      ),
    );
  }
}

class _PortfolioSummaryHeader extends StatelessWidget {
  const _PortfolioSummaryHeader({
    required this.summary,
    required this.asOnDate,
  });

  final PortfolioSummary summary;
  final String asOnDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isGain = summary.returns >= 0;
    final returnColor = isGain ? AppColors.gainGreen : AppColors.lossRed;

    return Card(
      color: isDark
          ? AppColors.darkCardBackground
          : AppColors.lightCardBackground,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Portfolio Value',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                if (asOnDate.isNotEmpty)
                  Text(
                    'As on ${Formatters.date(asOnDate)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.65,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              Formatters.currency(summary.currentValue),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.primaryNavy,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Invested Amount',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.68,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        Formatters.currency(summary.investedAmount),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Overall Returns',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.68,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${Formatters.currency(summary.returns, showSign: true)} (${Formatters.signedPercent(summary.absoluteReturnPercent)})',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: returnColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 22),
            Row(
              children: [
                _CountChip(
                  icon: Icons.layers_outlined,
                  label: '${summary.schemeCount} Schemes',
                ),
                const SizedBox(width: 10),
                _CountChip(
                  icon: Icons.folder_outlined,
                  label: '${summary.folioCount} Folios',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
