import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('de'),
  ];

  String get appTitle;
  String get login;
  String get register;
  String get logout;
  String get email;
  String get password;
  String get confirmPassword;
  String get forgotPassword;
  String get noAccount;
  String get hasAccount;
  String get signIn;
  String get signUp;
  String get createAccount;
  String get welcomeBack;
  String get dashboard;
  String get therapists;
  String get chat;
  String get profile;
  String get settings;
  String get name;
  String get firstName;
  String get lastName;
  String get phone;
  String get birthDate;
  String get save;
  String get cancel;
  String get edit;
  String get delete;
  String get retry;
  String get loading;
  String get error;
  String get success;
  String get noInternet;
  String get messageLimitReached;
  String get subscribeNow;
  String get maybeLater;
  String get sendMessage;
  String get typeMessage;
  String get newChat;
  String get chatHistory;
  String get switchTherapist;
  String get subscription;
  String get premium;
  String get free;
  String messagesRemaining(int count);
  String daysRemaining(int count);
  String get theme;
  String get language;
  String get lightMode;
  String get darkMode;
  String get systemDefault;
  String get about;
  String get termsOfService;
  String get privacyPolicy;
  String get goodMorning;
  String get goodAfternoon;
  String get goodEvening;
  String get howAreYou;
  String get startConversation;
  String get shareYourMind;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'fr', 'de'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Default to English for now
  return AppLocalizationsEn();
}
