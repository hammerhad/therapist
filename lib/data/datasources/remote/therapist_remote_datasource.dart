import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/network/dio_client.dart';
import '../../models/therapist_model.dart';

/// Provider for TherapistRemoteDataSource
final therapistRemoteDataSourceProvider =
    Provider<TherapistRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return TherapistRemoteDataSourceImpl(dioClient);
});

/// Abstract class for therapist remote operations
abstract class TherapistRemoteDataSource {
  Future<List<TherapistModel>> getTherapists();
  Future<TherapistModel> getTherapistDetails(int id);
}

/// Implementation of TherapistRemoteDataSource
class TherapistRemoteDataSourceImpl implements TherapistRemoteDataSource {
  final DioClient _dioClient;

  TherapistRemoteDataSourceImpl(this._dioClient);

  @override
  Future<List<TherapistModel>> getTherapists() async {
    try {
      final response = await _dioClient.get(ApiConstants.therapists);

      if (response.data['ok'] != true) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to get therapists',
          statusCode: response.statusCode,
        );
      }

      final therapistsList = response.data['therapists'] ??
          response.data['results'] ??
          response.data['data'] ??
          (response.data is List ? response.data : []);

      return (therapistsList as List<dynamic>)
          .map((e) => TherapistModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }

  @override
  Future<TherapistModel> getTherapistDetails(int id) async {
    try {
      final response = await _dioClient.get(ApiConstants.therapistDetails(id));

      if (response.data['ok'] != true) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to get therapist details',
          statusCode: response.statusCode,
        );
      }

      final therapistData = response.data['therapist'] ?? response.data;
      return TherapistModel.fromJson(therapistData);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }
}
