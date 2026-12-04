import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/entities/scheme_detail.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/usecases/portfolio_usecases.dart';

sealed class SchemeDetailEvent extends Equatable {
  const SchemeDetailEvent();

  @override
  List<Object?> get props => [];
}

final class SchemeDetailRequested extends SchemeDetailEvent {
  const SchemeDetailRequested({
    required this.schemeCode,
    required this.folioNumber,
  });

  final String schemeCode;
  final String folioNumber;

  @override
  List<Object?> get props => [schemeCode, folioNumber];
}

sealed class SchemeDetailState extends Equatable {
  const SchemeDetailState();

  @override
  List<Object?> get props => [];
}

final class SchemeDetailLoading extends SchemeDetailState {
  const SchemeDetailLoading();
}

final class SchemeDetailLoaded extends SchemeDetailState {
  const SchemeDetailLoaded(this.detail);
  final SchemeDetail detail;

  @override
  List<Object?> get props => [detail];
}

final class SchemeDetailNotFound extends SchemeDetailState {
  const SchemeDetailNotFound();
}

final class SchemeDetailError extends SchemeDetailState {
  const SchemeDetailError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class SchemeDetailBloc extends Bloc<SchemeDetailEvent, SchemeDetailState> {
  SchemeDetailBloc(this._getSchemeDetail) : super(const SchemeDetailLoading()) {
    on<SchemeDetailRequested>(_onRequested);
  }

  final GetSchemeDetailUseCase _getSchemeDetail;

  Future<void> _onRequested(
    SchemeDetailRequested event,
    Emitter<SchemeDetailState> emit,
  ) async {
    emit(const SchemeDetailLoading());
    final result = await _getSchemeDetail(
      schemeCode: event.schemeCode,
      folioNumber: event.folioNumber,
    );

    if (result.detail != null) {
      emit(SchemeDetailLoaded(result.detail!));
      return;
    }

    if (result.failure is NotFoundFailure) {
      emit(const SchemeDetailNotFound());
    } else {
      emit(
        SchemeDetailError(
          result.failure?.message ?? AppStrings.errUnexpected,
        ),
      );
    }
  }
}
