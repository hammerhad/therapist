import 'package:equatable/equatable.dart';

import 'user_entity.dart';

/// Auth response entity containing tokens and user
class AuthEntity extends Equatable {
  final String accessToken;
  final String refreshToken;
  final UserEntity user;

  const AuthEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  @override
  List<Object?> get props => [accessToken, refreshToken, user];
}

/// Registration request entity
class RegisterRequest extends Equatable {
  final String name;
  final String surname;
  final String phone;
  final String mail;
  final String password1;
  final String password2;
  final DateTime birthDate;
  final String language;
  final String colorMode;
  final String? photoPath;

  const RegisterRequest({
    required this.name,
    required this.surname,
    required this.phone,
    required this.mail,
    required this.password1,
    required this.password2,
    required this.birthDate,
    required this.language,
    required this.colorMode,
    this.photoPath,
  });

  @override
  List<Object?> get props => [
        name,
        surname,
        phone,
        mail,
        password1,
        password2,
        birthDate,
        language,
        colorMode,
        photoPath,
      ];
}

/// Login request entity
class LoginRequest extends Equatable {
  final String mail;
  final String password;

  const LoginRequest({
    required this.mail,
    required this.password,
  });

  @override
  List<Object?> get props => [mail, password];
}
