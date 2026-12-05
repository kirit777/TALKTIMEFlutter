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
    final String savedMode = _storage.getString(
      StorageKeys.themeMode,
      defaultValue: ThemeMode.system.name,
    );
    final ThemeMode parsedMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == savedMode,
      orElse: () => ThemeMode.system,
    );

    return ThemeSettingsState(
      themeMode: parsedMode,
      hapticFeedbackEnabled: _storage.getBool(
        StorageKeys.hapticFeedbackEnabled,
        defaultValue: true,
      ),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _storage.setString(StorageKeys.themeMode, mode.name);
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