import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/auth_entity.dart';

/// Abstract repository for authentication operations
abstract class AuthRepository {
  Future<Either<Failure, AuthEntity>> register(RegisterRequest request);
  Future<Either<Failure, AuthEntity>> login(LoginRequest request);
  Future<Either<Failure, String>> refreshToken();
  Future<Either<Failure, void>> logout();
  Future<bool> isAuthenticated();
}
