import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/storage_keys.dart';

/// Provider for SharedPreferences
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden');
});

/// Provider for LocalStorage
final localStorageProvider = Provider<LocalStorage>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return LocalStorageImpl(prefs);
});

/// Abstract class for local storage operations
abstract class LocalStorage {
  // Theme
  Future<void> saveThemeMode(String mode);
  String? getThemeMode();

  // Language
  Future<void> saveLanguageCode(String code);
  String? getLanguageCode();

  // First launch
  Future<void> setFirstLaunchComplete();
  bool isFirstLaunch();

  // Last active session
  Future<void> saveLastActiveSession(int sessionId);
  int? getLastActiveSession();

  // Cached user (for offline access)
  Future<void> saveCachedUser(Map<String, dynamic> user);
  Map<String, dynamic>? getCachedUser();

  // Clear all
  Future<void> clearAll();
}

/// Implementation using SharedPreferences
class LocalStorageImpl implements LocalStorage {
  final SharedPreferences _prefs;

  LocalStorageImpl(this._prefs);

  @override
  Future<void> saveThemeMode(String mode) async {
    await _prefs.setString(StorageKeys.themeMode, mode);
  }

  @override
  String? getThemeMode() {
    return _prefs.getString(StorageKeys.themeMode);
  }

  @override
  Future<void> saveLanguageCode(String code) async {
    await _prefs.setString(StorageKeys.languageCode, code);
  }

  @override
  String? getLanguageCode() {
    return _prefs.getString(StorageKeys.languageCode);
  }

  @override
  Future<void> setFirstLaunchComplete() async {
    await _prefs.setBool(StorageKeys.isFirstLaunch, false);
  }

  @override
  bool isFirstLaunch() {
    return _prefs.getBool(StorageKeys.isFirstLaunch) ?? true;
  }

  @override
  Future<void> saveLastActiveSession(int sessionId) async {
    await _prefs.setInt(StorageKeys.lastActiveSession, sessionId);
  }

  @override
  int? getLastActiveSession() {
    return _prefs.getInt(StorageKeys.lastActiveSession);
  }

  @override
  Future<void> saveCachedUser(Map<String, dynamic> user) async {
    await _prefs.setString(StorageKeys.cachedUser, jsonEncode(user));
  }

  @override
  Map<String, dynamic>? getCachedUser() {
    final userJson = _prefs.getString(StorageKeys.cachedUser);
    if (userJson != null) {
      return jsonDecode(userJson) as Map<String, dynamic>;
    }
    return null;
  }

  @override
  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
