import '../../domain/entities/user_entity.dart';

/// User model for API serialization
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.surname,
    required super.phone,
    required super.mail,
    super.photoUrl,
    super.birthDate,
    required super.language,
    required super.colorMode,
    required super.accountStatus,
    required super.messagesCount,
    required super.hasActiveSubscription,
    super.subscriptionStartDate,
    super.subscriptionEndDate,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      surname: json['surname'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      mail: json['mail'] as String? ?? '',
      photoUrl: json['photo_url'] as String?,
      birthDate: json['birth_date'] != null
          ? DateTime.tryParse(json['birth_date'] as String)
          : null,
      language: json['language'] as String? ?? 'en',
      colorMode: json['color_mode'] as String? ?? 'system',
      accountStatus: json['account_status'] as String? ?? 'active',
      messagesCount: json['messages_count'] as int? ?? 0,
      hasActiveSubscription: json['has_active_subscription'] as bool? ?? false,
      subscriptionStartDate: json['subscription_start_date'] != null
          ? DateTime.tryParse(json['subscription_start_date'] as String)
          : null,
      subscriptionEndDate: json['subscription_end_date'] != null
          ? DateTime.tryParse(json['subscription_end_date'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'surname': surname,
      'phone': phone,
      'mail': mail,
      'photo_url': photoUrl,
      'birth_date': birthDate?.toIso8601String().split('T').first,
      'language': language,
      'color_mode': colorMode,
      'account_status': accountStatus,
      'messages_count': messagesCount,
      'has_active_subscription': hasActiveSubscription,
      'subscription_start_date':
          subscriptionStartDate?.toIso8601String().split('T').first,
      'subscription_end_date':
          subscriptionEndDate?.toIso8601String().split('T').first,
    };
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      name: entity.name,
      surname: entity.surname,
      phone: entity.phone,
      mail: entity.mail,
      photoUrl: entity.photoUrl,
      birthDate: entity.birthDate,
      language: entity.language,
      colorMode: entity.colorMode,
      accountStatus: entity.accountStatus,
      messagesCount: entity.messagesCount,
      hasActiveSubscription: entity.hasActiveSubscription,
      subscriptionStartDate: entity.subscriptionStartDate,
      subscriptionEndDate: entity.subscriptionEndDate,
    );
  }
}
