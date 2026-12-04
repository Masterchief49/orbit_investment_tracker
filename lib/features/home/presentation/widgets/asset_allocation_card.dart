import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:orbit_investment_tracker/core/constants/app_colors.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/utils/formatters.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/portfolio_dashboard.dart';


class AssetAllocationCard extends StatelessWidget {
  const AssetAllocationCard({
    super.key,
    required this.allocations,
    required this.isMasked,
  });

  final List<AssetAllocationItem> allocations;
  final bool isMasked;

  Color _colorForCategory(String category) {
    return switch (category.toUpperCase()) {
      'EQUITY' => AppColors.equityColor,
      'DEBT' => AppColors.debtColor,
      'HYBRID' => AppColors.hybridColor,
      _ => AppColors.unknownAllocationColor,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (allocations.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.assetAllocationTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                AppStrings.noAllocationData,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.assetAllocationTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                SizedBox(
                  width: 124,
                  height: 124,
                  child: PieChart(
                    PieChartData(
                      centerSpaceRadius: 34,
                      sectionsSpace: 2,
                      sections: allocations.map((item) {
                        return PieChartSectionData(
                          color: _colorForCategory(item.category),
                          value: item.percentage,
                          radius: 26,
                          showTitle: false,
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: allocations.map((item) {
                      final color = _colorForCategory(item.category);
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    Formatters.currency(
                                      item.currentValue,
                                      masked: isMasked,
                                    ),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.68),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              Formatters.percent(item.percentage),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
