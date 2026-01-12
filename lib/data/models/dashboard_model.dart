import '../../domain/entities/dashboard_entity.dart';
import 'therapist_model.dart';
import 'user_model.dart';

/// Dashboard response model for API serialization
class DashboardModel extends DashboardEntity {
  const DashboardModel({
    required super.user,
    required super.therapists,
    required super.limitReached,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      therapists: (json['therapists'] as List<dynamic>?)
              ?.map((e) => TherapistModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      limitReached: json['limit_reached'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': (user as UserModel).toJson(),
      'therapists': therapists
          .map((e) => TherapistModel.fromEntity(e).toJson())
          .toList(),
      'limit_reached': limitReached,
    };
  }
}
