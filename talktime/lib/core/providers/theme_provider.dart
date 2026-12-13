import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/core/services/storage_service.dart';

class ThemeSettingsState {
  const ThemeSettingsState({
    required this.themeMode,
    required this.hapticFeedbackEnabled,
  });

  final ThemeMode themeMode;
  final bool hapticFeedbackEnabled;

  ThemeSettingsState copyWith({
    ThemeMode? themeMode,
    bool? hapticFeedbackEnabled,
  }) {
    return ThemeSettingsState(
      themeMode: themeMode ?? this.themeMode,
      hapticFeedbackEnabled:
          hapticFeedbackEnabled ?? this.hapticFeedbackEnabled,
    );
  }
}

class ThemeSettingsNotifier extends Notifier<ThemeSettingsState> {
  StorageService get _storage => ref.read(storageServiceProvider);

  @override
  ThemeSettingsState build() {
    final String storedMode = _storage.getString(
      StorageKeys.themeMode,
      defaultValue: 'dark',
    );
    final bool haptics = _storage.getBool(
      StorageKeys.hapticFeedbackEnabled,
      defaultValue: true,
    );

    return ThemeSettingsState(
      themeMode: _parseThemeMode(storedMode),
      hapticFeedbackEnabled: haptics,
    );
  }

  ThemeMode _parseThemeMode(String raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      case 'dark':
      default:
        return ThemeMode.dark;
    }
  }

  String _serializeThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.system:
        return 'system';
      case ThemeMode.dark:
        return 'dark';
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _storage.setString(
      StorageKeys.themeMode,
      _serializeThemeMode(mode),
    );
  }

  Future<void> cycleThemeMode() async {
    final ThemeMode next = switch (state.themeMode) {
      ThemeMode.dark => ThemeMode.light,
      ThemeMode.light => ThemeMode.system,
      ThemeMode.system => ThemeMode.dark,
    };
    await setThemeMode(next);
  }

  Future<void> setHapticFeedback(bool enabled) async {
    state = state.copyWith(hapticFeedbackEnabled: enabled);
    await _storage.setBool(StorageKeys.hapticFeedbackEnabled, enabled);
  }
}

final themeSettingsProvider =
    NotifierProvider<ThemeSettingsNotifier, ThemeSettingsState>(
  ThemeSettingsNotifier.new,
);