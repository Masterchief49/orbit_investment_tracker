import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orbit_investment_tracker/core/constants/app_colors.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/utils/formatters.dart';
import 'package:orbit_investment_tracker/features/calculator/domain/entities/calculator_result.dart';
import 'package:orbit_investment_tracker/features/calculator/domain/services/returns_calculator.dart';
import 'package:orbit_investment_tracker/features/calculator/presentation/bloc/calculator_cubit.dart';

class ReturnsCalculatorPage extends StatefulWidget {
  const ReturnsCalculatorPage({super.key});

  @override
  State<ReturnsCalculatorPage> createState() => _ReturnsCalculatorPageState();
}

class _ReturnsCalculatorPageState extends State<ReturnsCalculatorPage> {
  late final TextEditingController _sipAmountCtrl;
  late final TextEditingController _sipReturnCtrl;
  late final TextEditingController _sipYearsCtrl;

  late final TextEditingController _lumpAmountCtrl;
  late final TextEditingController _lumpReturnCtrl;
  late final TextEditingController _lumpYearsCtrl;

  bool _showYearlyTable = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<CalculatorCubit>().state;
    _sipAmountCtrl = TextEditingController(text: state.sipInputs.amountText);
    _sipReturnCtrl = TextEditingController(text: state.sipInputs.returnText);
    _sipYearsCtrl = TextEditingController(text: state.sipInputs.yearsText);

    _lumpAmountCtrl = TextEditingController(
      text: state.lumpsumInputs.amountText,
    );
    _lumpReturnCtrl = TextEditingController(
      text: state.lumpsumInputs.returnText,
    );
    _lumpYearsCtrl = TextEditingController(
      text: state.lumpsumInputs.yearsText,
    );
  }

  @override
  void dispose() {
    _sipAmountCtrl.dispose();
    _sipReturnCtrl.dispose();
    _sipYearsCtrl.dispose();
    _lumpAmountCtrl.dispose();
    _lumpReturnCtrl.dispose();
    _lumpYearsCtrl.dispose();
    super.dispose();
  }

  void _syncControllersFromSlider(
    CalculatorMode mode, {
    String? amount,
    String? returnRate,
    String? years,
  }) {
    final isSip = mode == CalculatorMode.sip;
    if (amount != null) {
      final ctrl = isSip ? _sipAmountCtrl : _lumpAmountCtrl;
      ctrl.value = TextEditingValue(
        text: amount,
        selection: TextSelection.collapsed(offset: amount.length),
      );
      context.read<CalculatorCubit>().updateAmount(amount);
    }
    if (returnRate != null) {
      final ctrl = isSip ? _sipReturnCtrl : _lumpReturnCtrl;
      ctrl.value = TextEditingValue(
        text: returnRate,
        selection: TextSelection.collapsed(offset: returnRate.length),
      );
      context.read<CalculatorCubit>().updateReturnRate(returnRate);
    }
    if (years != null) {
      final ctrl = isSip ? _sipYearsCtrl : _lumpYearsCtrl;
      ctrl.value = TextEditingValue(
        text: years,
        selection: TextSelection.collapsed(offset: years.length),
      );
      context.read<CalculatorCubit>().updateYears(years);
    }
  }

  void _resetCurrentMode(CalculatorMode mode) {
    context.read<CalculatorCubit>().resetActiveMode();
    final isSip = mode == CalculatorMode.sip;
    _syncControllersFromSlider(
      mode,
      amount: isSip
          ? '${ReturnsCalculator.defaultSipAmount}'
          : '${ReturnsCalculator.defaultLumpsumAmount}',
      returnRate: '${ReturnsCalculator.defaultReturnPercent.toInt()}',
      years: '${ReturnsCalculator.defaultYears}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<CalculatorCubit, CalculatorState>(
      builder: (context, state) {
        final cubit = context.read<CalculatorCubit>();
        final isSip = state.mode == CalculatorMode.sip;
        final inputs = state.activeInputs;

        final amountCtrl = isSip ? _sipAmountCtrl : _lumpAmountCtrl;
        final returnCtrl = isSip ? _sipReturnCtrl : _lumpReturnCtrl;
        final yearsCtrl = isSip ? _sipYearsCtrl : _lumpYearsCtrl;

        final minAmt = isSip
            ? ReturnsCalculator.minSipAmount.toDouble()
            : ReturnsCalculator.minLumpsumAmount.toDouble();
        final maxAmt = isSip
            ? ReturnsCalculator.maxSipAmount.toDouble()
            : ReturnsCalculator.maxLumpsumAmount.toDouble();
        final sliderAmt = inputs.numericAmount.clamp(minAmt, maxAmt);
        final sliderRate = inputs.numericReturn.clamp(
          ReturnsCalculator.minReturnPercent,
          ReturnsCalculator.maxReturnPercent,
        );
        final sliderYears = inputs.numericYears
            .toDouble()
            .clamp(
              ReturnsCalculator.minYears.toDouble(),
              ReturnsCalculator.maxYears.toDouble(),
            );

        return Scaffold(
          appBar: AppBar(
            title: const Text(AppStrings.calculatorTitle),
            actions: [
              TextButton(
                onPressed: () => _resetCurrentMode(state.mode),
                child: const Text('Reset'),
              ),
            ],
          ),
          body: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                SegmentedButton<CalculatorMode>(
                  segments: const [
                    ButtonSegment<CalculatorMode>(
                      value: CalculatorMode.sip,
                      label: Text('Monthly SIP'),
                      icon: Icon(Icons.autorenew_rounded),
                    ),
                    ButtonSegment<CalculatorMode>(
                      value: CalculatorMode.lumpsum,
                      label: Text('Lumpsum'),
                      icon: Icon(Icons.savings_outlined),
                    ),
                  ],
                  selected: {state.mode},
                  onSelectionChanged: (selection) {
                    cubit.switchMode(selection.first);
                  },
                ),
                const SizedBox(height: 16),
                // Inputs Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InputWithSlider(
                          key: ValueKey('amount_${state.mode.name}'),
                          label: isSip
                              ? 'Monthly Investment (₹)'
                              : 'Total Investment (₹)',
                          controller: amountCtrl,
                          keyboardType: TextInputType.number,
                          prefixText: '₹ ',
                          errorText: inputs.amountError,
                          sliderValue: sliderAmt,
                          sliderMin: minAmt,
                          sliderMax: maxAmt,
                          divisions: isSip ? 199 : 100,
                          onTextChanged: cubit.updateAmount,
                          onSliderChanged: (v) {
                            final step = isSip ? 500 : 5000;
                            final snapped = ((v / step).round() * step).clamp(
                              minAmt.toInt(),
                              maxAmt.toInt(),
                            );
                            _syncControllersFromSlider(
                              state.mode,
                              amount: '$snapped',
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        _InputWithSlider(
                          key: ValueKey('rate_${state.mode.name}'),
                          label: 'Expected Annual Return (%)',
                          controller: returnCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          suffixText: '%',
                          errorText: inputs.returnError,
                          sliderValue: sliderRate,
                          sliderMin: ReturnsCalculator.minReturnPercent,
                          sliderMax: ReturnsCalculator.maxReturnPercent,
                          divisions: 58,
                          onTextChanged: cubit.updateReturnRate,
                          onSliderChanged: (v) {
                            final rounded = (v * 2).round() / 2.0;
                            final formatted = rounded == rounded.roundToDouble()
                                ? '${rounded.toInt()}'
                                : rounded.toStringAsFixed(1);
                            _syncControllersFromSlider(
                              state.mode,
                              returnRate: formatted,
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        _InputWithSlider(
                          key: ValueKey('years_${state.mode.name}'),
                          label: 'Investment Duration (Years)',
                          controller: yearsCtrl,
                          keyboardType: TextInputType.number,
                          suffixText: 'Yrs',
                          errorText: inputs.yearsError,
                          sliderValue: sliderYears,
                          sliderMin: ReturnsCalculator.minYears.toDouble(),
                          sliderMax: ReturnsCalculator.maxYears.toDouble(),
                          divisions: ReturnsCalculator.maxYears -
                              ReturnsCalculator.minYears,
                          onTextChanged: cubit.updateYears,
                          onSliderChanged: (v) {
                            _syncControllersFromSlider(
                              state.mode,
                              years: '${v.round()}',
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // CAL-03: Do not show results while any input is invalid.
                if (inputs.isValid && inputs.result != null) ...[
                  _ResultsCard(result: inputs.result!),
                  const SizedBox(height: 16),
                  _BreakdownChartCard(result: inputs.result!),
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          title: const Text(
                            'Year-wise Growth Schedule',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          trailing: Icon(
                            _showYearlyTable
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                          ),
                          onTap: () => setState(
                            () => _showYearlyTable = !_showYearlyTable,
                          ),
                        ),
                        if (_showYearlyTable)
                          _YearlyTable(rows: inputs.result!.yearlyBreakdown),
                      ],
                    ),
                  ),
                ] else
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: AppColors.pendingAmber,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Fix the highlighted input values above to view maturity estimates.',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  AppStrings.calculatorDisclaimer,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InputWithSlider extends StatelessWidget {
  const _InputWithSlider({
    super.key,
    required this.label,
    required this.controller,
    required this.keyboardType,
    this.prefixText,
    this.suffixText,
    required this.errorText,
    required this.sliderValue,
    required this.sliderMin,
    required this.sliderMax,
    required this.divisions,
    required this.onTextChanged,
    required this.onSliderChanged,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final String? prefixText;
  final String? suffixText;
  final String? errorText;
  final double sliderValue;
  final double sliderMin;
  final double sliderMax;
  final int divisions;
  final ValueChanged<String> onTextChanged;
  final ValueChanged<double> onSliderChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            prefixText: prefixText,
            suffixText: suffixText,
            errorText: errorText,
            errorMaxLines: 2,
          ),
          onChanged: onTextChanged,
        ),
        Slider(
          value: sliderValue,
          min: sliderMin,
          max: sliderMax,
          divisions: divisions,
          onChanged: onSliderChanged,
        ),
      ],
    );
  }
}

class _ResultsCard extends StatelessWidget {
  const _ResultsCard({required this.result});
  final CalculatorResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      color: isDark
          ? AppColors.darkCardBackground
          : AppColors.lightCardBackground,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Maturity Value',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              Formatters.wholeRupees(result.roundedMaturity),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.primaryNavy,
              ),
            ),
            const Divider(height: 22),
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
                            alpha: 0.7,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          Formatters.wholeRupees(result.roundedInvested),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Estimated Returns',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          Formatters.wholeRupees(result.roundedReturns),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.gainGreen,
                          ),
                        ),
                      ),
                    ],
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

class _BreakdownChartCard extends StatelessWidget {
  const _BreakdownChartCard({required this.result});
  final CalculatorResult result;

  @override
  Widget build(BuildContext context) {
    final total = result.maturityValue <= 0 ? 1.0 : result.maturityValue;
    final investedPct = (result.investedAmount / total) * 100;
    final returnsPct = (result.estimatedReturns / total) * 100;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 112,
              height: 112,
              child: PieChart(
                PieChartData(
                  centerSpaceRadius: 30,
                  sectionsSpace: 2,
                  sections: [
                    PieChartSectionData(
                      value: result.investedAmount,
                      color: AppColors.secondaryBlue,
                      radius: 24,
                      showTitle: false,
                    ),
                    PieChartSectionData(
                      value: result.estimatedReturns,
                      color: AppColors.gainGreen,
                      radius: 24,
                      showTitle: false,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ChartLegendItem(
                    color: AppColors.secondaryBlue,
                    label: 'Invested (${investedPct.toStringAsFixed(1)}%)',
                    amount: Formatters.wholeRupees(result.roundedInvested),
                  ),
                  const SizedBox(height: 12),
                  _ChartLegendItem(
                    color: AppColors.gainGreen,
                    label: 'Est. Returns (${returnsPct.toStringAsFixed(1)}%)',
                    amount: Formatters.wholeRupees(result.roundedReturns),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartLegendItem extends StatelessWidget {
  const _ChartLegendItem({
    required this.color,
    required this.label,
    required this.amount,
  });

  final Color color;
  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12.5)),
              Text(
                amount,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _YearlyTable extends StatelessWidget {
  const _YearlyTable({required this.rows});
  final List<YearlyGrowthRow> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
      child: Column(
        children: [
          const Divider(height: 1),
          const SizedBox(height: 8),
          Row(
            children: const [
              SizedBox(
                width: 44,
                child: Text(
                  'Yr',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
              Expanded(
                child: Text(
                  'Invested',
                  textAlign: TextAlign.end,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
              Expanded(
                child: Text(
                  'Returns',
                  textAlign: TextAlign.end,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
              Expanded(
                child: Text(
                  'Total',
                  textAlign: TextAlign.end,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
            ],
          ),
          const Divider(height: 12),
          ...rows.map((row) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: Text(
                      '${row.year}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      Formatters.wholeRupees(row.roundedInvested),
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      Formatters.wholeRupees(row.roundedReturns),
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.gainGreen,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      Formatters.wholeRupees(row.roundedTotalValue),
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
