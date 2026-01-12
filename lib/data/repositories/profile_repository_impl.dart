import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../core/network/network_info.dart';
import '../../core/storage/local_storage.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/remote/profile_remote_datasource.dart';
import '../models/user_model.dart';

/// Provider for ProfileRepository
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl(
    remoteDataSource: ref.watch(profileRemoteDataSourceProvider),
    localStorage: ref.watch(localStorageProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

/// Implementation of ProfileRepository
class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;
  final LocalStorage localStorage;
  final NetworkInfo networkInfo;

  ProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.localStorage,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, UserEntity>> getProfile() async {
    if (!await networkInfo.isConnected) {
      // Try to return cached user if offline
      final cachedUser = localStorage.getCachedUser();
      if (cachedUser != null) {
        return Right(UserModel.fromJson(cachedUser));
      }
      return const Left(NetworkFailure());
    }

    try {
      final result = await remoteDataSource.getProfile();

      // Cache the user data
      await localStorage.saveCachedUser(result.toJson());

      return Right(result);
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message));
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
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final data = <String, dynamic>{};

      if (name != null) data['name'] = name;
      if (surname != null) data['surname'] = surname;
      if (phone != null) data['phone'] = phone;
      if (mail != null) data['mail'] = mail;
      if (birthDate != null) {
        data['birth_date'] = birthDate.toIso8601String().split('T').first;
      }
      if (language != null) data['language'] = language;
      if (colorMode != null) data['color_mode'] = colorMode;
      if (password != null) data['password'] = password;
      if (passwordConfirm != null) data['password_confirm'] = passwordConfirm;

      final result = await remoteDataSource.updateProfile(data, photoPath);

      // Update cached user data
      await localStorage.saveCachedUser(result.toJson());

      return Right(result);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(
        message: e.message,
        fieldErrors: e.fieldErrors,
      ));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message));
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
}
