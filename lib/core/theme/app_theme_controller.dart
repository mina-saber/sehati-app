import 'dart:io';

import 'package:flutter/material.dart';

/// Persisted theme mode controller (`Light Mode` / `Dark Mode` / `System Theme`).
abstract final class AppThemeController {
  static final ValueNotifier<ThemeMode> notifier = ValueNotifier<ThemeMode>(
    ThemeMode.light,
  );

  static ThemeMode get currentMode => notifier.value;

  static String get currentAppearanceLabel => switch (notifier.value) {
    ThemeMode.dark => 'Dark Mode',
    ThemeMode.system => 'System Theme',
    ThemeMode.light => 'Light Mode',
  };

  static File _storageFile() =>
      File('${Directory.systemTemp.path}${Platform.pathSeparator}sehati_theme.txt');

  /// Loads the persisted theme mode from local storage before app boot.
  static Future<void> loadSavedThemeMode() async {
    try {
      final File file = _storageFile();
      if (!file.existsSync()) return;
      final String code = file.readAsStringSync().trim();
      notifier.value = _parseCode(code);
    } catch (_) {
      // Fall back to default Light Mode if storage is unavailable.
    }
  }

  /// Updates the active [ThemeMode] and persists it locally.
  static Future<void> setThemeMode(ThemeMode next) async {
    if (notifier.value != next) {
      notifier.value = next;
    }
    try {
      _storageFile().writeAsStringSync(_toCode(next), flush: true);
    } catch (_) {
      // Ignore persistence errors in restricted test sandboxes.
    }
  }

  /// Maps UI option labels (`Light Mode`, `Dark Mode`, `System Theme`) to [ThemeMode].
  static Future<void> setAppearanceLabel(String label) {
    final String lower = label.toLowerCase();
    if (lower.contains('dark')) {
      return setThemeMode(ThemeMode.dark);
    }
    if (lower.contains('system')) {
      return setThemeMode(ThemeMode.system);
    }
    return setThemeMode(ThemeMode.light);
  }

  static ThemeMode _parseCode(String code) {
    return switch (code) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  static String _toCode(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
    };
  }
}
