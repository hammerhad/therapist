import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../storage/local_storage.dart';

/// Global container reference (for non-widget contexts)
late ProviderContainer globalContainer;

/// Initialize all dependencies
Future<void> initializeDependencies() async {
  // Initialize SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();

  // Create the global container with overrides
  globalContainer = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sharedPreferences),
    ],
  );
}

/// Creates provider overrides for the ProviderScope
List<Override> getProviderOverrides(SharedPreferences sharedPreferences) {
  return [
    sharedPreferencesProvider.overrideWithValue(sharedPreferences),
  ];
}
