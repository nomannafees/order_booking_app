import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

const _storage = FlutterSecureStorage();
const _key = 'theme_mode';

// Call once before runApp. Restores the saved theme and saves every future change.
Future<void> setupTheme() async {
  try {
    final saved = await _storage.read(key: _key);
    if (saved == 'dark') themeNotifier.value = ThemeMode.dark;
  } catch (_) {
    // If reading fails, stay on the light theme
  }

  // Runs every time the theme changes, so Settings needs no changes
  themeNotifier.addListener(() {
    final value = themeNotifier.value == ThemeMode.dark ? 'dark' : 'light';
    _storage.write(key: _key, value: value).catchError((_) {});
  });
}