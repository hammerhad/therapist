import '../../domain/entities/auth_entity.dart';
import 'user_model.dart';

/// Auth response model for API serialization
class AuthModel extends AuthEntity {
  const AuthModel({
    required super.accessToken,
    required super.refreshToken,
    required super.user,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    return AuthModel(
      accessToken: json['access'] as String,
      refreshToken: json['refresh'] as String,
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access': accessToken,
      'refresh': refreshToken,
      'user': (user as UserModel).toJson(),
    };
  }
}

/// Register request model
class RegisterRequestModel {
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

  const RegisterRequestModel({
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

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'surname': surname,
      'phone': phone,
      'mail': mail,
      'password1': password1,
      'password2': password2,
      'birth_date': birthDate.toIso8601String().split('T').first,
      'language': language,
      'color_mode': colorMode,
    };
  }

  factory RegisterRequestModel.fromEntity(RegisterRequest entity) {
    return RegisterRequestModel(
      name: entity.name,
      surname: entity.surname,
      phone: entity.phone,
      mail: entity.mail,
      password1: entity.password1,
      password2: entity.password2,
      birthDate: entity.birthDate,
      language: entity.language,
      colorMode: entity.colorMode,
      photoPath: entity.photoPath,
    );
  }
}

/// Login request model
class LoginRequestModel {
  final String mail;
  final String password;

  const LoginRequestModel({
    required this.mail,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'mail': mail,
      'password': password,
    };
  }

  factory LoginRequestModel.fromEntity(LoginRequest entity) {
    return LoginRequestModel(
      mail: entity.mail,
      password: entity.password,
    );
  }
}
