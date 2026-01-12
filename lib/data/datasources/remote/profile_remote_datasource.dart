import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/network/dio_client.dart';
import '../../models/user_model.dart';

/// Provider for ProfileRemoteDataSource
final profileRemoteDataSourceProvider =
    Provider<ProfileRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return ProfileRemoteDataSourceImpl(dioClient);
});

/// Abstract class for profile remote operations
abstract class ProfileRemoteDataSource {
  Future<UserModel> getProfile();
  Future<UserModel> updateProfile(Map<String, dynamic> data, String? photoPath);
}

/// Implementation of ProfileRemoteDataSource
class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final DioClient _dioClient;

  ProfileRemoteDataSourceImpl(this._dioClient);

  @override
  Future<UserModel> getProfile() async {
    try {
      final response = await _dioClient.get(ApiConstants.profile);

      if (response.data['ok'] != true) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to get profile',
          statusCode: response.statusCode,
        );
      }

      // The user data might be directly in response or in 'user' field
      final userData = response.data['user'] ?? response.data;
      return UserModel.fromJson(userData);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }

  @override
  Future<UserModel> updateProfile(
      Map<String, dynamic> data, String? photoPath) async {
    try {
      late final Response<dynamic> response;

      if (photoPath != null) {
        // Use multipart form data for update with photo
        final formData = FormData.fromMap({
          ...data,
          'photo': await MultipartFile.fromFile(
            photoPath,
            filename: photoPath.split('/').last,
          ),
        });

        response = await _dioClient.patch(
          ApiConstants.profile,
          data: formData,
          options: Options(contentType: 'multipart/form-data'),
        );
      } else {
        response = await _dioClient.patch(
          ApiConstants.profile,
          data: data,
        );
      }

      if (response.data['ok'] != true) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to update profile',
          statusCode: response.statusCode,
        );
      }

      final userData = response.data['user'] ?? response.data;
      return UserModel.fromJson(userData);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }
}
