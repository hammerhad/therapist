import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/network/dio_client.dart';
import '../../models/auth_model.dart';

/// Provider for AuthRemoteDataSource
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return AuthRemoteDataSourceImpl(dio);
});

/// Abstract class for auth remote operations
abstract class AuthRemoteDataSource {
  Future<AuthModel> register(RegisterRequestModel request, String? photoPath);
  Future<AuthModel> login(LoginRequestModel request);
  Future<String> refreshToken(String refreshToken);
  Future<void> logout(String? accessToken, String? refreshToken);
}

/// Implementation of AuthRemoteDataSource
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;

  AuthRemoteDataSourceImpl(this._dio);

  @override
  Future<AuthModel> register(
      RegisterRequestModel request, String? photoPath) async {
    try {
      late final Response<dynamic> response;

      if (photoPath != null) {
        // Use multipart form data for registration with photo
        final formData = FormData.fromMap({
          ...request.toJson(),
          'photo': await MultipartFile.fromFile(
            photoPath,
            filename: photoPath.split('/').last,
          ),
        });

        response = await _dio.post(
          ApiConstants.register,
          data: formData,
          options: Options(contentType: 'multipart/form-data'),
        );
      } else {
        response = await _dio.post(
          ApiConstants.register,
          data: request.toJson(),
        );
      }

      if (response.data['ok'] != true) {
        throw ServerException(
          message: response.data['message'] ?? 'Registration failed',
          statusCode: response.statusCode,
        );
      }

      return AuthModel.fromJson(response.data);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }

  @override
  Future<AuthModel> login(LoginRequestModel request) async {
    try {
      final response = await _dio.post(
        ApiConstants.login,
        data: request.toJson(),
      );

      if (response.data['ok'] != true) {
        throw AuthException(
          message: response.data['message'] ?? 'Login failed',
        );
      }

      return AuthModel.fromJson(response.data);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }

  @override
  Future<String> refreshToken(String refreshToken) async {
    try {
      final response = await _dio.post(
        ApiConstants.refresh,
        data: {'refresh': refreshToken},
      );

      if (response.data['ok'] != true) {
        throw TokenException(
          message: 'Token refresh failed',
        );
      }

      return response.data['access'] as String;
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }

  @override
  Future<void> logout(String? accessToken, String? refreshToken) async {
    try {
      final headers = <String, dynamic>{};
      if (accessToken != null) {
        headers['Authorization'] = 'Bearer $accessToken';
      }

      final data = <String, dynamic>{};
      if (refreshToken != null) {
        data['refresh'] = refreshToken;
      }

      await _dio.post(
        ApiConstants.logout,
        data: data.isNotEmpty ? data : null,
        options: Options(headers: headers),
      );
    } catch (_) {
      // Logout errors can be ignored - we'll clear local tokens anyway
    }
  }
}
