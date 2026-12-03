import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../storage/local_store.dart';

/// Holds the user's appearance choice (Light / Dark / System) and persists it
/// so the app reopens in the same theme.
///
/// [ThemeMode.system] follows the device setting, which is the default.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({required this.store}) : super(_read(store));

  final LocalStore store;

  static const String _key = 'appearance_theme_mode';

  static ThemeMode _read(LocalStore store) =>
      _decode(store.getString(_key)) ?? ThemeMode.system;

  /// Persist and apply [mode].
  Future<void> setMode(ThemeMode mode) async {
    if (mode == state) return;
    emit(mode);
    await store.setString(_key, _encode(mode));
  }

  static String _encode(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'light',
    ThemeMode.dark => 'dark',
    ThemeMode.system => 'system',
  };

  static ThemeMode? _decode(String? raw) => switch (raw) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    'system' => ThemeMode.system,
    _ => null,
  };
}

/// Labels for the appearance picker.
extension ThemeModeLabel on ThemeMode {
  String get label => switch (this) {
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
    ThemeMode.system => 'System',
  };

  String get description => switch (this) {
    ThemeMode.light => 'Always the light theme',
    ThemeMode.dark => 'Always the dark theme',
    ThemeMode.system => 'Match your device setting',
  };

  IconData get icon => switch (this) {
    ThemeMode.light => Icons.light_mode_outlined,
    ThemeMode.dark => Icons.dark_mode_outlined,
    ThemeMode.system => Icons.brightness_auto_outlined,
  };
}
