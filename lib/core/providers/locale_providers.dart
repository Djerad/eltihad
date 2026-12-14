import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/settings_keys.dart';
import '../../features/settings/settings_providers.dart';
import '../strings/app_strings.dart';

/// App-wide UI language ('fr' or 'ar'), read from the shared `settings`
/// table (see [SettingsKeys.language]). Defaults to French while settings
/// are still loading or unset.
final appLanguageProvider = Provider<String>((ref) {
  final settings = ref.watch(settingsMapProvider).valueOrNull;
  return settings?[SettingsKeys.language] ?? 'fr';
});

final isArabicProvider = Provider<bool>((ref) => ref.watch(appLanguageProvider) == 'ar');

final appLocaleProvider = Provider<Locale>((ref) => Locale(ref.watch(appLanguageProvider)));

/// Bilingual UI strings for the current language — watch this instead of
/// [AppStrings] constants directly so widgets rebuild on language change.
final appStringsProvider = Provider<AppStrings>((ref) => AppStrings(ref.watch(isArabicProvider)));
