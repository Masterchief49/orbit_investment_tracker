sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection']);
}

final class TimeoutException extends AppException {
  const TimeoutException([super.message = 'Request timed out']);
}

final class ServerException extends AppException {
  const ServerException([
    super.message = 'Server error occurred',
    this.statusCode,
  ]);
  final int? statusCode;
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Invalid username or password']);
}

final class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Requested resource not found']);
}

final class ParseException extends AppException {
  const ParseException([super.message = 'Malformed response payload']);
}

final class CacheException extends AppException {
  const CacheException([super.message = 'Unable to read or write local cache']);
}
