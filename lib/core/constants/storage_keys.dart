/// Storage Keys for Secure Storage and SharedPreferences
class StorageKeys {
  StorageKeys._();

  // ==================== Secure Storage Keys ====================
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';

  // ==================== SharedPreferences Keys ====================
  static const String themeMode = 'theme_mode';
  static const String languageCode = 'language_code';
  static const String isFirstLaunch = 'is_first_launch';
  static const String lastActiveSession = 'last_active_session';
  static const String cachedUser = 'cached_user';
}
