import 'package:equatable/equatable.dart';

/// User entity representing the domain model
class UserEntity extends Equatable {
  final int id;
  final String name;
  final String surname;
  final String phone;
  final String mail;
  final String? photoUrl;
  final DateTime? birthDate;
  final String language;
  final String colorMode;
  final String accountStatus;
  final int messagesCount;
  final bool hasActiveSubscription;
  final DateTime? subscriptionStartDate;
  final DateTime? subscriptionEndDate;

  const UserEntity({
    required this.id,
    required this.name,
    required this.surname,
    required this.phone,
    required this.mail,
    this.photoUrl,
    this.birthDate,
    required this.language,
    required this.colorMode,
    required this.accountStatus,
    required this.messagesCount,
    required this.hasActiveSubscription,
    this.subscriptionStartDate,
    this.subscriptionEndDate,
  });

  /// Full name helper
  String get fullName => '$name $surname';

  /// Check if user has reached message limit
  bool get hasReachedLimit => !hasActiveSubscription && messagesCount <= 0;

  /// Check if subscription is active
  bool get isSubscriptionActive {
    if (!hasActiveSubscription) return false;
    if (subscriptionEndDate == null) return true;
    return subscriptionEndDate!.isAfter(DateTime.now());
  }

  /// Days remaining in subscription
  int? get subscriptionDaysRemaining {
    if (subscriptionEndDate == null) return null;
    final remaining = subscriptionEndDate!.difference(DateTime.now()).inDays;
    return remaining > 0 ? remaining : 0;
  }

  UserEntity copyWith({
    int? id,
    String? name,
    String? surname,
    String? phone,
    String? mail,
    String? photoUrl,
    DateTime? birthDate,
    String? language,
    String? colorMode,
    String? accountStatus,
    int? messagesCount,
    bool? hasActiveSubscription,
    DateTime? subscriptionStartDate,
    DateTime? subscriptionEndDate,
  }) {
    return UserEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      surname: surname ?? this.surname,
      phone: phone ?? this.phone,
      mail: mail ?? this.mail,
      photoUrl: photoUrl ?? this.photoUrl,
      birthDate: birthDate ?? this.birthDate,
      language: language ?? this.language,
      colorMode: colorMode ?? this.colorMode,
      accountStatus: accountStatus ?? this.accountStatus,
      messagesCount: messagesCount ?? this.messagesCount,
      hasActiveSubscription:
          hasActiveSubscription ?? this.hasActiveSubscription,
      subscriptionStartDate:
          subscriptionStartDate ?? this.subscriptionStartDate,
      subscriptionEndDate: subscriptionEndDate ?? this.subscriptionEndDate,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        surname,
        phone,
        mail,
        photoUrl,
        birthDate,
        language,
        colorMode,
        accountStatus,
        messagesCount,
        hasActiveSubscription,
        subscriptionStartDate,
        subscriptionEndDate,
      ];
}
