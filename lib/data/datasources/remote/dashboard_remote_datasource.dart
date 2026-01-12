import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/network/dio_client.dart';
import '../../models/dashboard_model.dart';

/// Provider for DashboardRemoteDataSource
final dashboardRemoteDataSourceProvider =
    Provider<DashboardRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return DashboardRemoteDataSourceImpl(dioClient);
});

/// Abstract class for dashboard remote operations
abstract class DashboardRemoteDataSource {
  Future<DashboardModel> getDashboard();
}

/// Implementation of DashboardRemoteDataSource
class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final DioClient _dioClient;

  DashboardRemoteDataSourceImpl(this._dioClient);

  @override
  Future<DashboardModel> getDashboard() async {
    try {
      final response = await _dioClient.get(ApiConstants.dashboard);

      if (response.data['ok'] != true) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to get dashboard',
          statusCode: response.statusCode,
        );
      }

      return DashboardModel.fromJson(response.data);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }
}
