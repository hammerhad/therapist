import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/api_constants.dart';
import '../../storage/secure_storage.dart';

/// Interceptor that handles authentication and token refresh
class AuthInterceptor extends Interceptor {
  final Ref _ref;
  final Dio _dio;

  bool _isRefreshing = false;
  final List<RequestOptions> _pendingRequests = [];

  AuthInterceptor(this._ref, this._dio);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth header for auth endpoints
    final noAuthEndpoints = [
      ApiConstants.login,
      ApiConstants.register,
      ApiConstants.refresh,
    ];

    final isAuthEndpoint = noAuthEndpoints.any(
      (endpoint) => options.path.contains(endpoint),
    );

    if (!isAuthEndpoint) {
      final secureStorage = _ref.read(secureStorageProvider);
      final accessToken = await secureStorage.getAccessToken();

      if (accessToken != null && accessToken.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $accessToken';
      }
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Check if it's a 401 Unauthorized error
    if (err.response?.statusCode == 401) {
      final isRefreshEndpoint = err.requestOptions.path.contains(
        ApiConstants.refresh,
      );

      // If refresh endpoint itself failed, logout user
      if (isRefreshEndpoint) {
        await _handleLogout();
        handler.next(err);
        return;
      }

      // Try to refresh token
      final refreshed = await _refreshToken(err.requestOptions);
      if (refreshed) {
        // Retry the original request
        try {
          final response = await _retryRequest(err.requestOptions);
          handler.resolve(response);
          return;
        } catch (e) {
          handler.next(err);
          return;
        }
      }

      // Refresh failed, logout user
      await _handleLogout();
    }

    handler.next(err);
  }

  Future<bool> _refreshToken(RequestOptions failedRequest) async {
    // If already refreshing, queue this request
    if (_isRefreshing) {
      _pendingRequests.add(failedRequest);
      return true; // Will be retried after refresh completes
    }

    _isRefreshing = true;

    try {
      final secureStorage = _ref.read(secureStorageProvider);
      final refreshToken = await secureStorage.getRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        return false;
      }

      // Create a new Dio instance for refresh to avoid interceptor loop
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: ApiConstants.apiBaseUrl,
          connectTimeout: ApiConstants.connectTimeout,
          receiveTimeout: ApiConstants.receiveTimeout,
        ),
      );

      final response = await refreshDio.post(
        ApiConstants.refresh,
        data: {'refresh': refreshToken},
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final newAccessToken = response.data['access'] as String;
        await secureStorage.saveAccessToken(newAccessToken);

        // Retry all pending requests
        for (final request in _pendingRequests) {
          _retryRequest(request);
        }
        _pendingRequests.clear();

        return true;
      }

      return false;
    } catch (e) {
      _pendingRequests.clear();
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

  Future<Response<dynamic>> _retryRequest(RequestOptions requestOptions) async {
    final secureStorage = _ref.read(secureStorageProvider);
    final accessToken = await secureStorage.getAccessToken();

    final options = Options(
      method: requestOptions.method,
      headers: {
        ...requestOptions.headers,
        'Authorization': 'Bearer $accessToken',
      },
    );

    return _dio.request<dynamic>(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }

  Future<void> _handleLogout() async {
    final secureStorage = _ref.read(secureStorageProvider);
    await secureStorage.clearAll();
    // Navigation to login will be handled by auth state listener
  }
}
