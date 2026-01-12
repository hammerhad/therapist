import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/dashboard_repository_impl.dart';
import '../../domain/entities/dashboard_entity.dart';
import '../../domain/repositories/dashboard_repository.dart';

/// Dashboard state class
class DashboardState {
  final bool isLoading;
  final DashboardEntity? dashboard;
  final String? error;

  const DashboardState({
    this.isLoading = false,
    this.dashboard,
    this.error,
  });

  DashboardState copyWith({
    bool? isLoading,
    DashboardEntity? dashboard,
    String? error,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      dashboard: dashboard ?? this.dashboard,
      error: error,
    );
  }
}

/// Dashboard state notifier
class DashboardNotifier extends StateNotifier<DashboardState> {
  final DashboardRepository _repository;

  DashboardNotifier({required DashboardRepository repository})
      : _repository = repository,
        super(const DashboardState());

  /// Load dashboard data
  Future<void> loadDashboard() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.getDashboard();

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (dashboard) {
        state = state.copyWith(
          isLoading: false,
          dashboard: dashboard,
          error: null,
        );
      },
    );
  }

  /// Refresh dashboard
  Future<void> refresh() async {
    state = state.copyWith(error: null);
    await loadDashboard();
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Dashboard provider
final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier(
    repository: ref.watch(dashboardRepositoryProvider),
  );
});
