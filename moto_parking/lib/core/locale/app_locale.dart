import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _prefsKeyLanguageCode = 'app_language_code';

/// `null` [Locale] = seguir idioma del dispositivo.
final appLocaleProvider =
    AsyncNotifierProvider<AppLocaleNotifier, Locale?>(AppLocaleNotifier.new);

class AppLocaleNotifier extends AsyncNotifier<Locale?> {
  @override
  Future<Locale?> build() async {
    final prefs = await SharedPreferences.getInstance();
    return _readLocale(prefs);
  }

  static Locale? _readLocale(SharedPreferences prefs) {
    final code = prefs.getString(_prefsKeyLanguageCode);
    if (code == null || code.isEmpty || code == 'system') {
      return null;
    }
    return Locale(code);
  }

  /// `system` | `en` | `es`
  Future<void> setLanguageCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    if (code == 'system') {
      await prefs.remove(_prefsKeyLanguageCode);
      state = const AsyncData(null);
    } else {
      await prefs.setString(_prefsKeyLanguageCode, code);
      state = AsyncData(Locale(code));
    }
  }
}
