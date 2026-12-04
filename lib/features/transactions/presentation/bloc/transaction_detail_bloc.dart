import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/entities/transaction_detail.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/usecases/transaction_usecases.dart';

sealed class TransactionDetailEvent extends Equatable {
  const TransactionDetailEvent();

  @override
  List<Object?> get props => [];
}

final class TransactionDetailRequested extends TransactionDetailEvent {
  const TransactionDetailRequested(this.transactionId);
  final String transactionId;

  @override
  List<Object?> get props => [transactionId];
}

sealed class TransactionDetailState extends Equatable {
  const TransactionDetailState();

  @override
  List<Object?> get props => [];
}

final class TransactionDetailLoading extends TransactionDetailState {
  const TransactionDetailLoading();
}

final class TransactionDetailLoaded extends TransactionDetailState {
  const TransactionDetailLoaded(this.detail);
  final TransactionDetail detail;

  @override
  List<Object?> get props => [detail];
}

final class TransactionDetailNotFound extends TransactionDetailState {
  const TransactionDetailNotFound();
}

final class TransactionDetailError extends TransactionDetailState {
  const TransactionDetailError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class TransactionDetailBloc
    extends Bloc<TransactionDetailEvent, TransactionDetailState> {
  TransactionDetailBloc(this._getDetail)
    : super(const TransactionDetailLoading()) {
    on<TransactionDetailRequested>(_onRequested);
  }

  final GetTransactionDetailUseCase _getDetail;

  Future<void> _onRequested(
    TransactionDetailRequested event,
    Emitter<TransactionDetailState> emit,
  ) async {
    emit(const TransactionDetailLoading());
    final result = await _getDetail(event.transactionId);

    if (result.detail != null) {
      emit(TransactionDetailLoaded(result.detail!));
      return;
    }

    if (result.failure is NotFoundFailure) {
      emit(const TransactionDetailNotFound());
    } else {
      emit(
        TransactionDetailError(
          result.failure?.message ?? AppStrings.errUnexpected,
        ),
      );
    }
  }
}
