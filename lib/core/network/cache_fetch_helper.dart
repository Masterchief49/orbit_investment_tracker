import 'package:orbit_investment_tracker/core/error/error_mapper.dart';
import 'package:orbit_investment_tracker/core/error/exceptions.dart';
import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/core/security/encrypted_cache_service.dart';

Future<({T? data, Failure? failure})> fetchWithEncryptedFallback<T>({
  required EncryptedCacheService cache,
  required String cacheKey,
  required Future<Map<String, dynamic>> Function() remoteFetch,
  required T Function(Map<String, dynamic> json, {bool isFromCache}) parser,
  bool allowCacheFallback = true,
}) async {
  try {
    final json = await remoteFetch();
    final model = parser(json, isFromCache: false);
    if (allowCacheFallback) {
      try {
        await cache.writeJson(cacheKey, json);
      } catch (_) {}
    }
    return (data: model, failure: null);
  } on NetworkException {
    if (allowCacheFallback) {
      try {
        final cached = await cache.readJson(cacheKey);
        if (cached != null) {
          return (data: parser(cached, isFromCache: true), failure: null);
        }
      } catch (_) {}
    }
    return (data: null, failure: const NetworkFailure());
  } catch (e) {
    return (data: null, failure: ErrorMapper.mapException(e));
  }
}
