import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:orbit_investment_tracker/core/constants/api_constants.dart';
import 'package:orbit_investment_tracker/core/network/mock_data.dart';

class MockNetworkController extends ChangeNotifier {
  bool _simulateOffline = false;
  bool _simulateTimeout = false;
  bool _simulateServerError = false;
  final Set<String> _failingPaths = <String>{};

  bool get simulateOffline => _simulateOffline;
  bool get simulateTimeout => _simulateTimeout;
  bool get simulateServerError => _simulateServerError;

  void setOffline(bool value) {
    _simulateOffline = value;
    notifyListeners();
  }

  void setTimeout(bool value) {
    _simulateTimeout = value;
    notifyListeners();
  }

  void setServerError(bool value) {
    _simulateServerError = value;
    notifyListeners();
  }

  void setPathFailure(String path, bool shouldFail) {
    if (shouldFail) {
      _failingPaths.add(path);
    } else {
      _failingPaths.remove(path);
    }
    notifyListeners();
  }

  bool shouldFailPath(String path) => _failingPaths.contains(path);

  void resetAll() {
    _simulateOffline = false;
    _simulateTimeout = false;
    _simulateServerError = false;
    _failingPaths.clear();
    notifyListeners();
  }
}

class MockApiInterceptor extends Interceptor {
  MockApiInterceptor(this._controller);

  final MockNetworkController _controller;

  static const String _demoUser = 'demo.investor';
  static const String _demoPass = 'Demo@1234';

  Duration _latencyForRequest(RequestOptions options) {
    final path = options.path;
    if (path == ApiConstants.login) {
      return const Duration(milliseconds: 900);
    }
    if (path == ApiConstants.dashboardSummary) {
      return const Duration(milliseconds: 900);
    }
    if (path == ApiConstants.activeSips) {
      return const Duration(milliseconds: 1400);
    }
    if (path == ApiConstants.transactions) {
      final page =
          int.tryParse(options.queryParameters['page']?.toString() ?? '1') ?? 1;
      return Duration(milliseconds: page > 1 ? 800 : 1150);
    }
    return const Duration(milliseconds: 850);
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    await Future<void>.delayed(_latencyForRequest(options));

    if (_controller.simulateOffline) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          message: 'No internet connection (simulated offline)',
        ),
      );
      return;
    }

    if (_controller.simulateTimeout) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.receiveTimeout,
          message: 'Simulated request timeout',
        ),
      );
      return;
    }

    if (_controller.simulateServerError ||
        _controller.shouldFailPath(options.path)) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: options,
            statusCode: 503,
            data: {'message': 'Service temporarily unavailable'},
          ),
        ),
      );
      return;
    }

    final path = options.path;
    final method = options.method.toUpperCase();

    try {
      if (path == ApiConstants.login && method == 'POST') {
        _handleLogin(options, handler);
        return;
      }

      if (path == ApiConstants.dashboardSummary && method == 'GET') {
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: MockData.portfolioSummaryResponse(),
          ),
        );
        return;
      }

      if (path == ApiConstants.portfolioHoldings && method == 'GET') {
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: MockData.portfolioHoldingsResponse(),
          ),
        );
        return;
      }

      if (path.startsWith('${ApiConstants.schemeDetails}/') && method == 'GET') {
        final schemeCode = path.replaceFirst(
          '${ApiConstants.schemeDetails}/',
          '',
        );
        final folio = options.queryParameters['folioNumber']?.toString() ?? '';
        final key = '$schemeCode|$folio';
        final schemes = MockData.schemeDetailsMap();
        final found = schemes[key];
        if (found == null) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response<dynamic>(
                requestOptions: options,
                statusCode: 404,
                data: {'message': 'Scheme or holding not found'},
              ),
            ),
          );
          return;
        }
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: found,
          ),
        );
        return;
      }

      if (path == ApiConstants.activeSips && method == 'GET') {
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: MockData.activeSipsResponse(),
          ),
        );
        return;
      }

      if (path == ApiConstants.transactions && method == 'GET') {
        _handleTransactionList(options, handler);
        return;
      }

      if (path.startsWith('${ApiConstants.transactions}/') && method == 'GET') {
        final txnId = path.replaceFirst('${ApiConstants.transactions}/', '');
        final detail = MockData.transactionDetailById(txnId);
        if (detail == null) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response<dynamic>(
                requestOptions: options,
                statusCode: 404,
                data: {'message': 'Transaction not found'},
              ),
            ),
          );
          return;
        }
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: detail,
          ),
        );
        return;
      }

      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: options,
            statusCode: 404,
            data: {'message': 'Unknown mock endpoint'},
          ),
        ),
      );
    } catch (_) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.unknown,
          message: 'Unexpected mock interceptor failure',
        ),
      );
    }
  }

  void _handleLogin(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    final data = options.data;
    if (data is! Map) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: options,
            statusCode: 400,
            data: {'message': 'Invalid request payload'},
          ),
        ),
      );
      return;
    }

    final username = (data['username']?.toString() ?? '').trim();
    final password = data['password']?.toString() ?? '';

    if (username == _demoUser && password == _demoPass) {
      final token =
          'orbit_jwt_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(99999)}';
      handler.resolve(
        Response<dynamic>(
          requestOptions: options,
          statusCode: 200,
          data: {
            'accessToken': token,
            'expiresInSeconds': 86400,
            'investor': {'investorId': 'INV100245', 'name': 'Demo Investor'},
          },
        ),
      );
    } else {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: options,
            statusCode: 401,
            data: {'message': 'Invalid username or password'},
          ),
        ),
      );
    }
  }

  void _handleTransactionList(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    final page =
        int.tryParse(options.queryParameters['page']?.toString() ?? '1') ?? 1;
    final limit =
        int.tryParse(options.queryParameters['limit']?.toString() ?? '10') ??
        ApiConstants.defaultTransactionPageSize;
    final typeFilter = options.queryParameters['type']?.toString();
    final statusFilter = options.queryParameters['status']?.toString();

    final allItems = MockData.transactionListItems(
      typeFilter: typeFilter,
      statusFilter: statusFilter,
    );

    final startIndex = (page - 1) * limit;
    final pagedItems = startIndex >= allItems.length
        ? <Map<String, dynamic>>[]
        : allItems.sublist(
            startIndex,
            min(startIndex + limit, allItems.length),
          );

    final hasMore = startIndex + pagedItems.length < allItems.length;

    handler.resolve(
      Response<dynamic>(
        requestOptions: options,
        statusCode: 200,
        data: {
          'page': page,
          'limit': limit,
          'totalCount': allItems.length,
          'hasMore': hasMore,
          'items': pagedItems,
        },
      ),
    );
  }
}
