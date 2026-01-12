import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/network/dio_client.dart';
import '../../models/payment_model.dart';

/// Provider for PaymentRemoteDataSource
final paymentRemoteDataSourceProvider =
    Provider<PaymentRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return PaymentRemoteDataSourceImpl(dioClient);
});

/// Abstract class for payment remote operations
abstract class PaymentRemoteDataSource {
  Future<PaymentModel> startPayment(PaymentRequestModel request);
}

/// Implementation of PaymentRemoteDataSource
class PaymentRemoteDataSourceImpl implements PaymentRemoteDataSource {
  final DioClient _dioClient;

  PaymentRemoteDataSourceImpl(this._dioClient);

  @override
  Future<PaymentModel> startPayment(PaymentRequestModel request) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.paymentStart,
        data: request.toJson(),
      );

      if (response.data['ok'] != true) {
        throw PaymentException(
          message: response.data['message'] ?? 'Failed to start payment',
        );
      }

      return PaymentModel.fromJson(response.data);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }
}
