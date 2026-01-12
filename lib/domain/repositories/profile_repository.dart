import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/user_entity.dart';

/// Abstract repository for profile operations
abstract class ProfileRepository {
  Future<Either<Failure, UserEntity>> getProfile();
  Future<Either<Failure, UserEntity>> updateProfile({
    String? name,
    String? surname,
    String? phone,
    String? mail,
    DateTime? birthDate,
    String? language,
    String? colorMode,
    String? password,
    String? passwordConfirm,
    String? photoPath,
  });
}
