import 'package:equatable/equatable.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';

sealed class Failure extends Equatable {
  const Failure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = AppStrings.errNoInternet]);
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = AppStrings.errTimeout]);
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = AppStrings.errServer]);
}

final class AuthFailure extends Failure {
  const AuthFailure([super.message = AppStrings.errInvalidCredentials]);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Requested item could not be found.']);
}

final class CacheFailure extends Failure {
  const CacheFailure([
    super.message = 'No offline data available for this section.',
  ]);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = AppStrings.errUnexpected]);
}
