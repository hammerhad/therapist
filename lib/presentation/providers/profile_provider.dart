import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import 'auth_provider.dart';

/// Profile state class
class ProfileState {
  final bool isLoading;
  final bool isUpdating;
  final UserEntity? user;
  final String? error;
  final String? updateSuccess;

  const ProfileState({
    this.isLoading = false,
    this.isUpdating = false,
    this.user,
    this.error,
    this.updateSuccess,
  });

  ProfileState copyWith({
    bool? isLoading,
    bool? isUpdating,
    UserEntity? user,
    String? error,
    String? updateSuccess,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      isUpdating: isUpdating ?? this.isUpdating,
      user: user ?? this.user,
      error: error,
      updateSuccess: updateSuccess,
    );
  }
}

/// Profile state notifier
class ProfileNotifier extends StateNotifier<ProfileState> {
  final ProfileRepository _repository;
  final AuthStateNotifier _authNotifier;

  ProfileNotifier({
    required ProfileRepository repository,
    required AuthStateNotifier authNotifier,
  })  : _repository = repository,
        _authNotifier = authNotifier,
        super(const ProfileState());

  /// Load user profile
  Future<void> loadProfile() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.getProfile();

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (user) {
        state = state.copyWith(
          isLoading: false,
          user: user,
          error: null,
        );
        // Also update auth state with user data
        _authNotifier.updateUser(user);
      },
    );
  }

  /// Update user profile
  Future<bool> updateProfile({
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
    state = state.copyWith(isUpdating: true, error: null, updateSuccess: null);

    final result = await _repository.updateProfile(
      name: name,
      surname: surname,
      phone: phone,
      mail: mail,
      birthDate: birthDate,
      language: language,
      colorMode: colorMode,
      password: password,
      passwordConfirm: passwordConfirm,
      photoPath: photoPath,
    );

    return result.fold(
      (failure) {
        state = state.copyWith(
          isUpdating: false,
          error: failure.message,
        );
        return false;
      },
      (user) {
        state = state.copyWith(
          isUpdating: false,
          user: user,
          error: null,
          updateSuccess: 'Profile updated successfully',
        );
        // Also update auth state with updated user data
        _authNotifier.updateUser(user);
        return true;
      },
    );
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Clear success message
  void clearSuccess() {
    state = state.copyWith(updateSuccess: null);
  }
}

/// Profile provider
final profileProvider =
    StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier(
    repository: ref.watch(profileRepositoryProvider),
    authNotifier: ref.watch(authStateProvider.notifier),
  );
});
