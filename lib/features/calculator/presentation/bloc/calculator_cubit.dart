import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orbit_investment_tracker/core/security/input_sanitizer.dart';
import 'package:orbit_investment_tracker/features/calculator/domain/entities/calculator_result.dart';
import 'package:orbit_investment_tracker/features/calculator/domain/services/returns_calculator.dart';

class CalculatorModeInputs extends Equatable {
  const CalculatorModeInputs({
    required this.amountText,
    required this.returnText,
    required this.yearsText,
    this.amountError,
    this.returnError,
    this.yearsError,
    this.result,
  });

  final String amountText;
  final String returnText;
  final String yearsText;
  final String? amountError;
  final String? returnError;
  final String? yearsError;
  final CalculatorResult? result;

  bool get isValid =>
      amountError == null &&
      returnError == null &&
      yearsError == null &&
      result != null;

  double get numericAmount =>
      double.tryParse(InputSanitizer.sanitizeNumericString(amountText)) ?? 0;

  double get numericReturn {
    final parsed = double.tryParse(returnText.trim());
    if (parsed == null || !parsed.isFinite) return 0;
    return parsed;
  }

  int get numericYears => int.tryParse(yearsText.trim()) ?? 0;

  CalculatorModeInputs copyWith({
    String? amountText,
    String? returnText,
    String? yearsText,
    String? Function()? amountError,
    String? Function()? returnError,
    String? Function()? yearsError,
    CalculatorResult? Function()? result,
  }) {
    return CalculatorModeInputs(
      amountText: amountText ?? this.amountText,
      returnText: returnText ?? this.returnText,
      yearsText: yearsText ?? this.yearsText,
      amountError: amountError != null ? amountError() : this.amountError,
      returnError: returnError != null ? returnError() : this.returnError,
      yearsError: yearsError != null ? yearsError() : this.yearsError,
      result: result != null ? result() : this.result,
    );
  }

  @override
  List<Object?> get props => [
    amountText,
    returnText,
    yearsText,
    amountError,
    returnError,
    yearsError,
    result,
  ];
}

class CalculatorState extends Equatable {
  const CalculatorState({
    required this.mode,
    required this.sipInputs,
    required this.lumpsumInputs,
  });

  final CalculatorMode mode;
  final CalculatorModeInputs sipInputs;
  final CalculatorModeInputs lumpsumInputs;

  CalculatorModeInputs get activeInputs =>
      mode == CalculatorMode.sip ? sipInputs : lumpsumInputs;

  CalculatorState copyWith({
    CalculatorMode? mode,
    CalculatorModeInputs? sipInputs,
    CalculatorModeInputs? lumpsumInputs,
  }) {
    return CalculatorState(
      mode: mode ?? this.mode,
      sipInputs: sipInputs ?? this.sipInputs,
      lumpsumInputs: lumpsumInputs ?? this.lumpsumInputs,
    );
  }

  @override
  List<Object?> get props => [mode, sipInputs, lumpsumInputs];
}


class CalculatorCubit extends Cubit<CalculatorState> {
  CalculatorCubit()
    : super(
        CalculatorState(
          mode: CalculatorMode.sip,
          sipInputs: _evaluate(
            mode: CalculatorMode.sip,
            amountText: '${ReturnsCalculator.defaultSipAmount}',
            returnText: '${ReturnsCalculator.defaultReturnPercent.toInt()}',
            yearsText: '${ReturnsCalculator.defaultYears}',
          ),
          lumpsumInputs: _evaluate(
            mode: CalculatorMode.lumpsum,
            amountText: '${ReturnsCalculator.defaultLumpsumAmount}',
            returnText: '${ReturnsCalculator.defaultReturnPercent.toInt()}',
            yearsText: '${ReturnsCalculator.defaultYears}',
          ),
        ),
      );

  void switchMode(CalculatorMode mode) {
    if (state.mode == mode) return;
    emit(state.copyWith(mode: mode));
  }

  void updateAmount(String raw) {
    final sanitized = InputSanitizer.sanitizeNumericString(raw);
    final current = state.activeInputs;
    final updated = _evaluate(
      mode: state.mode,
      amountText: sanitized,
      returnText: current.returnText,
      yearsText: current.yearsText,
    );
    _emitUpdated(updated);
  }

  void updateReturnRate(String raw) {
    final sanitized = InputSanitizer.sanitizeText(raw);
    final current = state.activeInputs;
    final updated = _evaluate(
      mode: state.mode,
      amountText: current.amountText,
      returnText: sanitized,
      yearsText: current.yearsText,
    );
    _emitUpdated(updated);
  }

  void updateYears(String raw) {
    final sanitized = InputSanitizer.sanitizeText(raw);
    final current = state.activeInputs;
    final updated = _evaluate(
      mode: state.mode,
      amountText: current.amountText,
      returnText: current.returnText,
      yearsText: sanitized,
    );
    _emitUpdated(updated);
  }

  void resetActiveMode() {
    final isSip = state.mode == CalculatorMode.sip;
    final updated = _evaluate(
      mode: state.mode,
      amountText: isSip
          ? '${ReturnsCalculator.defaultSipAmount}'
          : '${ReturnsCalculator.defaultLumpsumAmount}',
      returnText: '${ReturnsCalculator.defaultReturnPercent.toInt()}',
      yearsText: '${ReturnsCalculator.defaultYears}',
    );
    _emitUpdated(updated);
  }

  void _emitUpdated(CalculatorModeInputs updated) {
    if (state.mode == CalculatorMode.sip) {
      emit(state.copyWith(sipInputs: updated));
    } else {
      emit(state.copyWith(lumpsumInputs: updated));
    }
  }

  static CalculatorModeInputs _evaluate({
    required CalculatorMode mode,
    required String amountText,
    required String returnText,
    required String yearsText,
  }) {
    final amountError = ReturnsCalculator.validateAmount(amountText, mode);
    final returnError = ReturnsCalculator.validateReturnRate(returnText);
    final yearsError = ReturnsCalculator.validateYears(yearsText);

    CalculatorResult? result;
    if (amountError == null && returnError == null && yearsError == null) {
      final amount = double.parse(amountText);
      final rate = double.parse(returnText);
      final years = int.parse(yearsText);
      result = mode == CalculatorMode.sip
          ? ReturnsCalculator.calculateSip(
              monthlyAmount: amount,
              annualReturnPercent: rate,
              years: years,
            )
          : ReturnsCalculator.calculateLumpsum(
              amount: amount,
              annualReturnPercent: rate,
              years: years,
            );
    }

    return CalculatorModeInputs(
      amountText: amountText,
      returnText: returnText,
      yearsText: yearsText,
      amountError: amountError,
      returnError: returnError,
      yearsError: yearsError,
      result: result,
    );
  }
}
