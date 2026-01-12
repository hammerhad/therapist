import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/secure_storage.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/auth_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

/// Auth state class
class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final UserEntity? user;
  final String? error;

  const AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.user,
    this.error,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    UserEntity? user,
    String? error,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error: error,
    );
  }
}

/// Auth state notifier
class AuthStateNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;
  final SecureStorage _secureStorage;
  final StreamController<AuthState> _stateController =
      StreamController<AuthState>.broadcast();

  AuthStateNotifier({
    required AuthRepository authRepository,
    required SecureStorage secureStorage,
  })  : _authRepository = authRepository,
        _secureStorage = secureStorage,
        super(const AuthState());

  Stream<AuthState> get stream => _stateController.stream;

  @override
  void dispose() {
    _stateController.close();
    super.dispose();
  }

  void _updateState(AuthState newState) {
    state = newState;
    _stateController.add(newState);
  }

  /// Check if user is authenticated
  Future<void> checkAuth() async {
    _updateState(state.copyWith(isLoading: true));

    final isAuthenticated = await _authRepository.isAuthenticated();

    if (isAuthenticated) {
      _updateState(state.copyWith(
        isAuthenticated: true,
        isLoading: false,
      ));
    } else {
      _updateState(state.copyWith(
        isAuthenticated: false,
        isLoading: false,
      ));
    }
  }

  /// Login
  Future<bool> login(LoginRequest request) async {
    _updateState(state.copyWith(isLoading: true, error: null));

    final result = await _authRepository.login(request);

    return result.fold(
      (failure) {
        _updateState(state.copyWith(
          isLoading: false,
          error: failure.message,
        ));
        return false;
      },
      (auth) {
        _updateState(state.copyWith(
          isAuthenticated: true,
          isLoading: false,
          user: auth.user,
          error: null,
        ));
        return true;
      },
    );
  }

  /// Register
  Future<bool> register(RegisterRequest request) async {
    _updateState(state.copyWith(isLoading: true, error: null));

    final result = await _authRepository.register(request);

    return result.fold(
      (failure) {
        _updateState(state.copyWith(
          isLoading: false,
          error: failure.message,
        ));
        return false;
      },
      (auth) {
        _updateState(state.copyWith(
          isAuthenticated: true,
          isLoading: false,
          user: auth.user,
          error: null,
        ));
        return true;
      },
    );
  }

  /// Logout
  Future<void> logout() async {
    _updateState(state.copyWith(isLoading: true));

    await _authRepository.logout();

    _updateState(const AuthState(
      isAuthenticated: false,
      isLoading: false,
    ));
  }

  /// Update user in state
  void updateUser(UserEntity user) {
    _updateState(state.copyWith(user: user));
  }

  /// Clear error
  void clearError() {
    _updateState(state.copyWith(error: null));
  }
}

/// Auth state provider
final authStateProvider = StateNotifierProvider<AuthStateNotifier, AuthState>(
  (ref) {
    return AuthStateNotifier(
      authRepository: ref.watch(authRepositoryProvider),
      secureStorage: ref.watch(secureStorageProvider),
    );
  },
);
