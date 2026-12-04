import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:orbit_investment_tracker/core/constants/app_colors.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/utils/formatters.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/portfolio_dashboard.dart';


class PortfolioSummaryCard extends StatelessWidget {
  const PortfolioSummaryCard({
    super.key,
    required this.dashboard,
    required this.isMasked,
    required this.onToggleMask,
    required this.onViewPortfolio,
  });

  final PortfolioDashboard dashboard;
  final bool isMasked;
  final VoidCallback onToggleMask;
  final VoidCallback onViewPortfolio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final summary = dashboard.portfolioSummary;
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
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.portfolioSummaryTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'As on ${Formatters.date(dashboard.asOnDate)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.65,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: isMasked ? 'Show amounts' : 'Hide amounts',
                  onPressed: onToggleMask,
                  icon: Icon(
                    isMasked
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Current Value',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              Formatters.currency(summary.currentValue, masked: isMasked),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.primaryNavy,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Invested',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.68,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        Formatters.currency(
                          summary.investedAmount,
                          masked: isMasked,
                        ),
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
                        'Total Returns',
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
                          '${Formatters.currency(summary.returns, showSign: true, masked: isMasked)} (${Formatters.signedPercent(summary.absoluteReturnPercent, masked: isMasked)})',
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
            if (dashboard.performancePoints.length >= 2) ...[
              const SizedBox(height: 18),
              _PerformanceChart(
                points: dashboard.performancePoints,
                period: dashboard.performancePeriod,
                isMasked: isMasked,
              ),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onViewPortfolio,
                icon: const Icon(Icons.pie_chart_outline_rounded, size: 18),
                label: const Text(AppStrings.viewPortfolio),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PerformanceChart extends StatelessWidget {
  const _PerformanceChart({
    required this.points,
    required this.period,
    required this.isMasked,
  });

  final List<PerformancePoint> points;
  final String period;
  final bool isMasked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentSpots = <FlSpot>[];
    final investedSpots = <FlSpot>[];
    var minY = double.infinity;
    var maxY = double.negativeInfinity;

    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      currentSpots.add(FlSpot(i.toDouble(), p.currentValue));
      investedSpots.add(FlSpot(i.toDouble(), p.investedAmount));
      minY = math.min(minY, math.min(p.currentValue, p.investedAmount));
      maxY = math.max(maxY, math.max(p.currentValue, p.investedAmount));
    }

    final padding = math.max((maxY - minY) * 0.12, 1000.0);
    final chartMinY = math.max(0.0, minY - padding);
    final chartMaxY = maxY + padding;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Performance ($period)',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Wrap(
              spacing: 12,
              children: const [
                _LegendDot(color: AppColors.primaryNavy, label: 'Value'),
                _LegendDot(color: AppColors.secondaryBlue, label: 'Invested'),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 168,
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: (points.length - 1).toDouble(),
              minY: chartMinY,
              maxY: chartMaxY,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: (chartMaxY - chartMinY) / 3,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 48,
                    interval: (chartMaxY - chartMinY) / 3,
                    getTitlesWidget: (value, meta) {
                      if (isMasked) {
                        return const Text('•••', style: TextStyle(fontSize: 10));
                      }
                      final lakhs = value / 100000;
                      return Text(
                        '₹${lakhs.toStringAsFixed(1)}L',
                        style: TextStyle(
                          fontSize: 10,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.65,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    interval: math.max(1, (points.length - 1) / 3),
                    getTitlesWidget: (value, meta) {
                      final idx = value.round();
                      if (idx < 0 || idx >= points.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          Formatters.shortDate(points[idx].date),
                          style: TextStyle(
                            fontSize: 10,
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.65,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      final p = points[spot.x.toInt()];
                      final isValueLine = spot.barIndex == 0;
                      final label = isValueLine ? 'Value' : 'Invested';
                      return LineTooltipItem(
                        '${Formatters.date(p.date)}\n$label: ${Formatters.currency(spot.y, masked: isMasked)}',
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: currentSpots,
                  isCurved: true,
                  color: AppColors.primaryNavy,
                  barWidth: 2.8,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppColors.primaryNavy.withValues(alpha: 0.14),
                  ),
                ),
                LineChartBarData(
                  spots: investedSpots,
                  isCurved: true,
                  color: AppColors.secondaryBlue,
                  barWidth: 2.0,
                  dashArray: const [5, 4],
                  dotData: const FlDotData(show: false),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Shaded gap shows cumulative returns over invested capital (${Formatters.shortDate(points.first.date)} – ${Formatters.shortDate(points.last.date)}).',
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 11,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
