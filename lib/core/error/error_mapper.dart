import 'package:orbit_investment_tracker/core/error/exceptions.dart';
import 'package:orbit_investment_tracker/core/error/failures.dart';

abstract final class ErrorMapper {
  static Failure mapException(Object error) {
    if (error is NetworkException) {
      return const NetworkFailure();
    }
    if (error is TimeoutException) {
      return const TimeoutFailure();
    }
    if (error is UnauthorizedException) {
      return const AuthFailure();
    }
    if (error is NotFoundException) {
      return NotFoundFailure(error.message);
    }
    if (error is ServerException) {
      return const ServerFailure();
    }
    if (error is ParseException) {
      return const ServerFailure();
    }
    if (error is CacheException) {
      return const CacheFailure();
    }
    return const UnknownFailure();
  }
}
