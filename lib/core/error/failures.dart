import 'package:equatable/equatable.dart';

/// Base failure class for functional error handling using Either
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure({
    required this.message,
    this.code,
  });

  @override
  List<Object?> get props => [message, code];
}

/// Server failure
class ServerFailure extends Failure {
  final int? statusCode;

  const ServerFailure({
    required super.message,
    super.code,
    this.statusCode,
  });

  @override
  List<Object?> get props => [message, code, statusCode];
}

/// Network failure (no internet, timeout, etc.)
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection. Please check your network.',
    super.code,
  });
}

/// Authentication failure
class AuthFailure extends Failure {
  const AuthFailure({
    required super.message,
    super.code,
  });
}

/// Token failure (expired, invalid, etc.)
class TokenFailure extends Failure {
  const TokenFailure({
    super.message = 'Session expired. Please login again.',
    super.code,
  });
}

/// Cache failure
class CacheFailure extends Failure {
  const CacheFailure({
    super.message = 'Failed to load cached data.',
    super.code,
  });
}

/// Validation failure
class ValidationFailure extends Failure {
  final Map<String, List<String>>? fieldErrors;

  const ValidationFailure({
    required super.message,
    super.code,
    this.fieldErrors,
  });

  String? getFieldError(String field) {
    return fieldErrors?[field]?.firstOrNull;
  }

  @override
  List<Object?> get props => [message, code, fieldErrors];
}

/// Rate limit failure
class RateLimitFailure extends Failure {
  final Duration? retryAfter;

  const RateLimitFailure({
    super.message = 'Too many requests. Please try again later.',
    super.code,
    this.retryAfter,
  });

  @override
  List<Object?> get props => [message, code, retryAfter];
}

/// Message limit reached failure
class MessageLimitFailure extends Failure {
  const MessageLimitFailure({
    super.message = 'Message limit reached. Please subscribe to continue.',
    super.code,
  });
}

/// Payment failure
class PaymentFailure extends Failure {
  const PaymentFailure({
    required super.message,
    super.code,
  });
}

/// Unknown failure
class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'An unexpected error occurred. Please try again.',
    super.code,
  });
}
