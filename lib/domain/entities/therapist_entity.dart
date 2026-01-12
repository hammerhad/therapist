import 'package:equatable/equatable.dart';

/// Therapist entity representing the domain model
class TherapistEntity extends Equatable {
  final int id;
  final String name;
  final String slug;
  final String fieldOfWork;
  final String description;
  final String? photoUrl;
  final int clientsServed;
  final int yearsInField;
  final double aggressionLevel;
  final String style;
  final double rating;
  final int sortOrder;
  final bool isActive;

  const TherapistEntity({
    required this.id,
    required this.name,
    required this.slug,
    required this.fieldOfWork,
    required this.description,
    this.photoUrl,
    required this.clientsServed,
    required this.yearsInField,
    required this.aggressionLevel,
    required this.style,
    required this.rating,
    required this.sortOrder,
    required this.isActive,
  });

  /// Formatted rating string
  String get formattedRating => rating.toStringAsFixed(1);

  /// Experience level based on years
  String get experienceLevel {
    if (yearsInField >= 10) return 'Senior';
    if (yearsInField >= 5) return 'Experienced';
    if (yearsInField >= 2) return 'Intermediate';
    return 'Junior';
  }

  /// Style display name
  String get styleDisplayName {
    switch (style.toLowerCase()) {
      case 'supportive':
        return 'Supportive';
      case 'challenging':
        return 'Challenging';
      case 'analytical':
        return 'Analytical';
      case 'empathetic':
        return 'Empathetic';
      default:
        return style;
    }
  }

  TherapistEntity copyWith({
    int? id,
    String? name,
    String? slug,
    String? fieldOfWork,
    String? description,
    String? photoUrl,
    int? clientsServed,
    int? yearsInField,
    double? aggressionLevel,
    String? style,
    double? rating,
    int? sortOrder,
    bool? isActive,
  }) {
    return TherapistEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      fieldOfWork: fieldOfWork ?? this.fieldOfWork,
      description: description ?? this.description,
      photoUrl: photoUrl ?? this.photoUrl,
      clientsServed: clientsServed ?? this.clientsServed,
      yearsInField: yearsInField ?? this.yearsInField,
      aggressionLevel: aggressionLevel ?? this.aggressionLevel,
      style: style ?? this.style,
      rating: rating ?? this.rating,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        slug,
        fieldOfWork,
        description,
        photoUrl,
        clientsServed,
        yearsInField,
        aggressionLevel,
        style,
        rating,
        sortOrder,
        isActive,
      ];
}
