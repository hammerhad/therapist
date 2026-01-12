import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/storage/local_storage.dart';

/// Settings state class
class SettingsState {
  final ThemeMode themeMode;
  final Locale locale;

  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('en'),
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
    );
  }
}

/// Settings state notifier
class SettingsNotifier extends StateNotifier<SettingsState> {
  final LocalStorage _localStorage;

  SettingsNotifier({required LocalStorage localStorage})
      : _localStorage = localStorage,
        super(const SettingsState()) {
    _loadSettings();
  }

  void _loadSettings() {
    // Load theme mode
    final savedTheme = _localStorage.getThemeMode();
    ThemeMode themeMode = ThemeMode.system;
    if (savedTheme == AppConstants.lightMode) {
      themeMode = ThemeMode.light;
    } else if (savedTheme == AppConstants.darkMode) {
      themeMode = ThemeMode.dark;
    }

    // Load language
    final savedLanguage =
        _localStorage.getLanguageCode() ?? AppConstants.defaultLanguage;
    final locale = Locale(savedLanguage);

    state = SettingsState(
      themeMode: themeMode,
      locale: locale,
    );
  }

  /// Set theme mode
  Future<void> setThemeMode(ThemeMode mode) async {
    String modeString;
    switch (mode) {
      case ThemeMode.light:
        modeString = AppConstants.lightMode;
        break;
      case ThemeMode.dark:
        modeString = AppConstants.darkMode;
        break;
      case ThemeMode.system:
        modeString = AppConstants.systemMode;
        break;
    }

    await _localStorage.saveThemeMode(modeString);
    state = state.copyWith(themeMode: mode);
  }

  /// Set locale
  Future<void> setLocale(Locale locale) async {
    await _localStorage.saveLanguageCode(locale.languageCode);
    state = state.copyWith(locale: locale);
  }

  /// Get theme mode string from colorMode API value
  ThemeMode getThemeModeFromString(String colorMode) {
    switch (colorMode.toLowerCase()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  /// Get color mode string for API from ThemeMode
  String getColorModeString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}

/// Settings provider
final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) {
    return SettingsNotifier(
      localStorage: ref.watch(localStorageProvider),
    );
  },
);
