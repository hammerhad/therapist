/// Base exception class for all app exceptions
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalException;

  const AppException({
    required this.message,
    this.code,
    this.originalException,
  });

  @override
  String toString() => 'AppException: $message (code: $code)';
}

/// Server-related exceptions
class ServerException extends AppException {
  final int? statusCode;

  const ServerException({
    required super.message,
    super.code,
    super.originalException,
    this.statusCode,
  });

  @override
  String toString() => 'ServerException: $message (statusCode: $statusCode)';
}

/// Network-related exceptions
class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.code,
    super.originalException,
  });

  @override
  String toString() => 'NetworkException: $message';
}

/// Authentication-related exceptions
class AuthException extends AppException {
  const AuthException({
    required super.message,
    super.code,
    super.originalException,
  });

  @override
  String toString() => 'AuthException: $message';
}

/// Token-related exceptions
class TokenException extends AppException {
  const TokenException({
    required super.message,
    super.code,
    super.originalException,
  });

  @override
  String toString() => 'TokenException: $message';
}

/// Cache-related exceptions
class CacheException extends AppException {
  const CacheException({
    required super.message,
    super.code,
    super.originalException,
  });

  @override
  String toString() => 'CacheException: $message';
}

/// Validation exceptions
class ValidationException extends AppException {
  final Map<String, List<String>>? fieldErrors;

  const ValidationException({
    required super.message,
    super.code,
    super.originalException,
    this.fieldErrors,
  });

  @override
  String toString() => 'ValidationException: $message';
}

/// Rate limit exception
class RateLimitException extends AppException {
  final Duration? retryAfter;

  const RateLimitException({
    required super.message,
    super.code,
    super.originalException,
    this.retryAfter,
  });

  @override
  String toString() => 'RateLimitException: $message';
}

/// Message limit reached exception
class MessageLimitException extends AppException {
  const MessageLimitException({
    required super.message,
    super.code,
    super.originalException,
  });

  @override
  String toString() => 'MessageLimitException: $message';
}

/// Payment exception
class PaymentException extends AppException {
  const PaymentException({
    required super.message,
    super.code,
    super.originalException,
  });

  @override
  String toString() => 'PaymentException: $message';
}
