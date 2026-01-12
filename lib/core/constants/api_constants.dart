/// API Constants for the Therapist App
class ApiConstants {
  ApiConstants._();

  /// Base URL for the API
  /// Change this to your actual API base URL
  static const String baseUrl = 'https://api.therapist.app';

  /// API version prefix
  static const String apiPrefix = '/api';

  /// Full API base URL
  static String get apiBaseUrl => '$baseUrl$apiPrefix';

  // ==================== Auth Endpoints ====================
  static const String register = '/auth/register/';
  static const String login = '/auth/login/';
  static const String refresh = '/auth/refresh/';
  static const String logout = '/auth/logout/';

  // ==================== Profile Endpoints ====================
  static const String profile = '/me/';

  // ==================== Dashboard Endpoints ====================
  static const String dashboard = '/dashboard/';

  // ==================== Therapist Endpoints ====================
  static const String therapists = '/therapists/';
  static String therapistDetails(int id) => '/therapists/$id/';

  // ==================== Chat Endpoints ====================
  static const String chat = '/chat/';
  static const String chatSend = '/chat/send/';
  static const String chatNew = '/chat/new/';
  static String chatSwitch(int therapistId) => '/chat/switch/$therapistId/';
  static const String chatSessions = '/chat/sessions/';
  static String chatSessionDetails(int id) => '/chat/sessions/$id/';
  static String chatDelete(int id) => '/chat/delete/$id/';

  // ==================== Payment Endpoints ====================
  static const String paymentStart = '/payments/start/';
  static const String paymentCallback = '/payments/callback/';
  static const String paymentSuccess = '/payments/success/';
  static const String paymentFail = '/payments/fail/';

  // ==================== Timeouts ====================
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
}
