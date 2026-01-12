import 'dart:developer' as dev;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Interceptor for logging HTTP requests and responses
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      _log('┌────────────────────────────────────────────────────────────');
      _log('│ 🚀 REQUEST: ${options.method} ${options.uri}');
      _log('├────────────────────────────────────────────────────────────');

      // Log headers (excluding auth for security)
      final headers = Map<String, dynamic>.from(options.headers);
      if (headers.containsKey('Authorization')) {
        headers['Authorization'] = '***';
      }
      _log('│ Headers: $headers');

      // Log query parameters
      if (options.queryParameters.isNotEmpty) {
        _log('│ Query: ${options.queryParameters}');
      }

      // Log body (with size limit)
      if (options.data != null) {
        final dataStr = options.data.toString();
        if (dataStr.length > 500) {
          _log('│ Body: ${dataStr.substring(0, 500)}...');
        } else {
          _log('│ Body: $dataStr');
        }
      }

      _log('└────────────────────────────────────────────────────────────');
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      _log('┌────────────────────────────────────────────────────────────');
      _log('│ ✅ RESPONSE: ${response.statusCode} ${response.requestOptions.uri}');
      _log('├────────────────────────────────────────────────────────────');

      // Log response data (with size limit)
      final dataStr = response.data.toString();
      if (dataStr.length > 1000) {
        _log('│ Data: ${dataStr.substring(0, 1000)}...');
      } else {
        _log('│ Data: $dataStr');
      }

      _log('└────────────────────────────────────────────────────────────');
    }

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      _log('┌────────────────────────────────────────────────────────────');
      _log('│ ❌ ERROR: ${err.type} ${err.requestOptions.uri}');
      _log('├────────────────────────────────────────────────────────────');
      _log('│ Status: ${err.response?.statusCode}');
      _log('│ Message: ${err.message}');

      if (err.response?.data != null) {
        final dataStr = err.response!.data.toString();
        if (dataStr.length > 500) {
          _log('│ Response: ${dataStr.substring(0, 500)}...');
        } else {
          _log('│ Response: $dataStr');
        }
      }

      _log('└────────────────────────────────────────────────────────────');
    }

    handler.next(err);
  }

  void _log(String message) {
    dev.log(message, name: 'HTTP');
  }
}
