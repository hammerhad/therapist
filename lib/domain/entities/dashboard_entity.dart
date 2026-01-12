import 'package:equatable/equatable.dart';

import 'therapist_entity.dart';
import 'user_entity.dart';

/// Dashboard entity containing user info and top therapists
class DashboardEntity extends Equatable {
  final UserEntity user;
  final List<TherapistEntity> therapists;
  final bool limitReached;

  const DashboardEntity({
    required this.user,
    required this.therapists,
    required this.limitReached,
  });

  DashboardEntity copyWith({
    UserEntity? user,
    List<TherapistEntity>? therapists,
    bool? limitReached,
  }) {
    return DashboardEntity(
      user: user ?? this.user,
      therapists: therapists ?? this.therapists,
      limitReached: limitReached ?? this.limitReached,
    );
  }

  @override
  List<Object?> get props => [user, therapists, limitReached];
}
