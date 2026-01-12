import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/therapist_entity.dart';

/// Abstract repository for therapist operations
abstract class TherapistRepository {
  Future<Either<Failure, List<TherapistEntity>>> getTherapists();
  Future<Either<Failure, TherapistEntity>> getTherapistDetails(int id);
}
