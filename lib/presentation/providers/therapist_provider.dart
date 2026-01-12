import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/therapist_repository_impl.dart';
import '../../domain/entities/therapist_entity.dart';
import '../../domain/repositories/therapist_repository.dart';

/// Therapist list state class
class TherapistListState {
  final bool isLoading;
  final List<TherapistEntity> therapists;
  final String? error;

  const TherapistListState({
    this.isLoading = false,
    this.therapists = const [],
    this.error,
  });

  TherapistListState copyWith({
    bool? isLoading,
    List<TherapistEntity>? therapists,
    String? error,
  }) {
    return TherapistListState(
      isLoading: isLoading ?? this.isLoading,
      therapists: therapists ?? this.therapists,
      error: error,
    );
  }
}

/// Therapist list notifier
class TherapistListNotifier extends StateNotifier<TherapistListState> {
  final TherapistRepository _repository;

  TherapistListNotifier({required TherapistRepository repository})
      : _repository = repository,
        super(const TherapistListState());

  /// Load therapists
  Future<void> loadTherapists() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.getTherapists();

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (therapists) {
        state = state.copyWith(
          isLoading: false,
          therapists: therapists,
          error: null,
        );
      },
    );
  }

  /// Refresh therapists
  Future<void> refresh() async {
    state = state.copyWith(error: null);
    await loadTherapists();
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Therapist list provider
final therapistListProvider =
    StateNotifierProvider<TherapistListNotifier, TherapistListState>((ref) {
  return TherapistListNotifier(
    repository: ref.watch(therapistRepositoryProvider),
  );
});

/// Therapist details state class
class TherapistDetailsState {
  final bool isLoading;
  final TherapistEntity? therapist;
  final String? error;

  const TherapistDetailsState({
    this.isLoading = false,
    this.therapist,
    this.error,
  });

  TherapistDetailsState copyWith({
    bool? isLoading,
    TherapistEntity? therapist,
    String? error,
  }) {
    return TherapistDetailsState(
      isLoading: isLoading ?? this.isLoading,
      therapist: therapist ?? this.therapist,
      error: error,
    );
  }
}

/// Therapist details notifier
class TherapistDetailsNotifier extends StateNotifier<TherapistDetailsState> {
  final TherapistRepository _repository;

  TherapistDetailsNotifier({required TherapistRepository repository})
      : _repository = repository,
        super(const TherapistDetailsState());

  /// Load therapist details
  Future<void> loadTherapist(int id) async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.getTherapistDetails(id);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (therapist) {
        state = state.copyWith(
          isLoading: false,
          therapist: therapist,
          error: null,
        );
      },
    );
  }

  /// Clear state
  void clear() {
    state = const TherapistDetailsState();
  }
}

/// Therapist details provider family (per therapist ID)
final therapistDetailsProvider = StateNotifierProvider.family<
    TherapistDetailsNotifier, TherapistDetailsState, int>((ref, id) {
  final notifier = TherapistDetailsNotifier(
    repository: ref.watch(therapistRepositoryProvider),
  );
  notifier.loadTherapist(id);
  return notifier;
});
