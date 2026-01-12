import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/dashboard_entity.dart';

/// Abstract repository for dashboard operations
abstract class DashboardRepository {
  Future<Either<Failure, DashboardEntity>> getDashboard();
}
