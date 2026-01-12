import 'dart:io';

import 'package:dio/dio.dart';

import '../../error/exceptions.dart';

/// Interceptor that transforms Dio errors into app-specific exceptions
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final exception = _handleError(err);
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: exception,
        response: err.response,
        type: err.type,
      ),
    );
  }

  AppException _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException(
          message: 'Connection timeout. Please check your internet connection.',
          code: 'TIMEOUT',
        );

      case DioExceptionType.connectionError:
        return const NetworkException(
          message: 'No internet connection. Please check your network.',
          code: 'NO_CONNECTION',
        );

      case DioExceptionType.badCertificate:
        return const NetworkException(
          message: 'Security certificate error.',
          code: 'CERTIFICATE_ERROR',
        );

      case DioExceptionType.badResponse:
        return _handleBadResponse(error.response);

      case DioExceptionType.cancel:
        return const NetworkException(
          message: 'Request cancelled.',
          code: 'CANCELLED',
        );

      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return const NetworkException(
            message: 'No internet connection. Please check your network.',
            code: 'SOCKET_ERROR',
          );
        }
        return ServerException(
          message: error.message ?? 'An unexpected error occurred.',
          code: 'UNKNOWN',
          originalException: error,
        );
    }
  }

  AppException _handleBadResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;

    String message = 'Server error occurred.';
    String? code;
    Map<String, List<String>>? fieldErrors;

    // Try to extract error message from response
    if (data is Map<String, dynamic>) {
      // Check for standard error message
      if (data.containsKey('message')) {
        message = data['message'].toString();
      } else if (data.containsKey('error')) {
        message = data['error'].toString();
      } else if (data.containsKey('detail')) {
        message = data['detail'].toString();
      }

      // Check for error code
      if (data.containsKey('code')) {
        code = data['code'].toString();
      }

      // Check for field-specific errors (validation)
      if (data.containsKey('errors') && data['errors'] is Map) {
        final errors = data['errors'] as Map<String, dynamic>;
        fieldErrors = errors.map(
          (key, value) => MapEntry(
            key,
            (value is List)
                ? value.map((e) => e.toString()).toList()
                : [value.toString()],
          ),
        );
      }
    }

    switch (statusCode) {
      case 400:
        if (fieldErrors != null) {
          return ValidationException(
            message: message,
            code: code ?? 'VALIDATION_ERROR',
            fieldErrors: fieldErrors,
          );
        }
        return ServerException(
          message: message,
          code: code ?? 'BAD_REQUEST',
          statusCode: statusCode,
        );

      case 401:
        return AuthException(
          message: message,
          code: code ?? 'UNAUTHORIZED',
        );

      case 403:
        return AuthException(
          message: message.isNotEmpty ? message : 'Access denied.',
          code: code ?? 'FORBIDDEN',
        );

      case 404:
        return ServerException(
          message: message.isNotEmpty ? message : 'Resource not found.',
          code: code ?? 'NOT_FOUND',
          statusCode: statusCode,
        );

      case 422:
        return ValidationException(
          message: message,
          code: code ?? 'UNPROCESSABLE_ENTITY',
          fieldErrors: fieldErrors,
        );

      case 429:
        Duration? retryAfter;
        final retryAfterHeader = response?.headers.value('retry-after');
        if (retryAfterHeader != null) {
          final seconds = int.tryParse(retryAfterHeader);
          if (seconds != null) {
            retryAfter = Duration(seconds: seconds);
          }
        }
        return RateLimitException(
          message: 'Too many requests. Please try again later.',
          code: code ?? 'RATE_LIMITED',
          retryAfter: retryAfter,
        );

      case 500:
      case 502:
      case 503:
      case 504:
        return ServerException(
          message: 'Server error. Please try again later.',
          code: code ?? 'SERVER_ERROR',
          statusCode: statusCode,
        );

      default:
        return ServerException(
          message: message,
          code: code ?? 'HTTP_ERROR',
          statusCode: statusCode,
        );
    }
  }
}
