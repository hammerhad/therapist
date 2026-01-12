import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/payment_entity.dart';

/// Abstract repository for payment operations
abstract class PaymentRepository {
  Future<Either<Failure, PaymentEntity>> startPayment(PaymentRequest request);
}
