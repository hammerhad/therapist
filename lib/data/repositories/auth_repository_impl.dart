import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../core/network/network_info.dart';
import '../../core/storage/local_storage.dart';
import '../../core/storage/secure_storage.dart';
import '../../domain/entities/auth_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/remote/auth_remote_datasource.dart';
import '../models/auth_model.dart';
import '../models/user_model.dart';

/// Provider for AuthRepository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
    secureStorage: ref.watch(secureStorageProvider),
    localStorage: ref.watch(localStorageProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

/// Implementation of AuthRepository
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SecureStorage secureStorage;
  final LocalStorage localStorage;
  final NetworkInfo networkInfo;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
    required this.localStorage,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, AuthEntity>> register(RegisterRequest request) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final requestModel = RegisterRequestModel.fromEntity(request);
      final result = await remoteDataSource.register(
        requestModel,
        request.photoPath,
      );

      // Save tokens
      await secureStorage.saveTokens(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
      );
      await secureStorage.saveUserId(result.user.id.toString());

      // Cache user data
      await localStorage.saveCachedUser(
        UserModel.fromEntity(result.user).toJson(),
      );

      return Right(result);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(
        message: e.message,
        fieldErrors: e.fieldErrors,
      ));
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthEntity>> login(LoginRequest request) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final requestModel = LoginRequestModel.fromEntity(request);
      final result = await remoteDataSource.login(requestModel);

      // Save tokens
      await secureStorage.saveTokens(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
      );
      await secureStorage.saveUserId(result.user.id.toString());

      // Cache user data
      await localStorage.saveCachedUser(
        UserModel.fromEntity(result.user).toJson(),
      );

      return Right(result);
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(
        message: e.message,
        fieldErrors: e.fieldErrors,
      ));
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> refreshToken() async {
    try {
      final refresh = await secureStorage.getRefreshToken();
      if (refresh == null || refresh.isEmpty) {
        return const Left(TokenFailure());
      }

      final newAccessToken = await remoteDataSource.refreshToken(refresh);
      await secureStorage.saveAccessToken(newAccessToken);

      return Right(newAccessToken);
    } on TokenException catch (e) {
      await _clearAuthData();
      return Left(TokenFailure(message: e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      final accessToken = await secureStorage.getAccessToken();
      final refreshToken = await secureStorage.getRefreshToken();

      // Call logout API (ignore errors)
      await remoteDataSource.logout(accessToken, refreshToken);

      // Clear local data
      await _clearAuthData();

      return const Right(null);
    } catch (e) {
      // Still clear local data even if API call fails
      await _clearAuthData();
      return const Right(null);
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    return await secureStorage.hasValidTokens();
  }

  Future<void> _clearAuthData() async {
    await secureStorage.clearAll();
    await localStorage.clearAll();
  }
}
