/// App-wide constants
class AppConstants {
  AppConstants._();

  // ==================== App Info ====================
  static const String appName = 'Therapist';
  static const String appVersion = '1.0.0';

  // ==================== Supported Languages ====================
  static const List<String> supportedLanguages = ['en', 'es', 'fr', 'de'];
  static const String defaultLanguage = 'en';

  // ==================== Color Modes ====================
  static const String lightMode = 'light';
  static const String darkMode = 'dark';
  static const String systemMode = 'system';

  // ==================== Image Constraints ====================
  static const int maxImageWidth = 1024;
  static const int maxImageHeight = 1024;
  static const int imageQuality = 85;
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5MB

  // ==================== Pagination ====================
  static const int defaultPageSize = 20;

  // ==================== Chat ====================
  static const int maxMessageLength = 2000;
  static const double defaultWarmth = 0.5;
  static const double defaultAggression = 0.5;

  // ==================== Animation Durations ====================
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // ==================== Debounce/Throttle ====================
  static const Duration debounceDelay = Duration(milliseconds: 500);
  static const Duration throttleDelay = Duration(milliseconds: 1000);
}
