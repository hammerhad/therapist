import '../../domain/entities/therapist_entity.dart';

/// Therapist model for API serialization
class TherapistModel extends TherapistEntity {
  const TherapistModel({
    required super.id,
    required super.name,
    required super.slug,
    required super.fieldOfWork,
    required super.description,
    super.photoUrl,
    required super.clientsServed,
    required super.yearsInField,
    required super.aggressionLevel,
    required super.style,
    required super.rating,
    required super.sortOrder,
    required super.isActive,
  });

  factory TherapistModel.fromJson(Map<String, dynamic> json) {
    return TherapistModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      fieldOfWork: json['field_of_work'] as String? ?? '',
      description: json['description'] as String? ?? '',
      photoUrl: json['photo_url'] as String?,
      clientsServed: json['clients_served'] as int? ?? 0,
      yearsInField: json['years_in_field'] as int? ?? 0,
      aggressionLevel: (json['aggression_level'] as num?)?.toDouble() ?? 0.0,
      style: json['style'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      sortOrder: json['sort_order'] as int? ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'field_of_work': fieldOfWork,
      'description': description,
      'photo_url': photoUrl,
      'clients_served': clientsServed,
      'years_in_field': yearsInField,
      'aggression_level': aggressionLevel,
      'style': style,
      'rating': rating,
      'sort_order': sortOrder,
      'is_active': isActive,
    };
  }

  factory TherapistModel.fromEntity(TherapistEntity entity) {
    return TherapistModel(
      id: entity.id,
      name: entity.name,
      slug: entity.slug,
      fieldOfWork: entity.fieldOfWork,
      description: entity.description,
      photoUrl: entity.photoUrl,
      clientsServed: entity.clientsServed,
      yearsInField: entity.yearsInField,
      aggressionLevel: entity.aggressionLevel,
      style: entity.style,
      rating: entity.rating,
      sortOrder: entity.sortOrder,
      isActive: entity.isActive,
    );
  }
}
