import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/providers/theme_provider.dart';
import 'package:talktime/core/services/storage_service.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/reminders/presentation/providers/reminders_provider.dart';
import 'package:talktime/features/scheduler/presentation/providers/scheduler_provider.dart';
import 'package:talktime/features/settings/domain/backup_payload.dart';
import 'package:talktime/features/settings/services/backup_restore_service.dart';
import 'package:talktime/features/talking_clock/presentation/providers/tts_provider.dart';
import 'package:talktime/features/utilities/presentation/providers/utilities_provider.dart';
import 'package:talktime/features/watch_faces/presentation/providers/wallpaper_provider.dart';
import 'package:talktime/features/watch_faces/presentation/providers/watch_face_customization_provider.dart';
import 'package:talktime/features/widgets_bridge/presentation/providers/widget_provider.dart';

final backupRestoreServiceProvider = Provider<BackupRestoreService>((ref) {
  return BackupRestoreService(ref.read(storageServiceProvider));
});

class BackupRestoreState {
  const BackupRestoreState({
    required this.hasQuickSnapshot,
    required this.lastSnapshotTimestamp,
    required this.statusMessage,
    required this.isError,
  });

  final bool hasQuickSnapshot;
  final String lastSnapshotTimestamp;
  final String? statusMessage;
  final bool isError;

  BackupRestoreState copyWith({
    bool? hasQuickSnapshot,
    String? lastSnapshotTimestamp,
    String? statusMessage,
    bool clearStatus = false,
    bool? isError,
  }) {
    return BackupRestoreState(
      hasQuickSnapshot: hasQuickSnapshot ?? this.hasQuickSnapshot,
      lastSnapshotTimestamp:
          lastSnapshotTimestamp ?? this.lastSnapshotTimestamp,
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
      isError: isError ?? this.isError,
    );
  }
}

class BackupRestoreNotifier extends Notifier<BackupRestoreState> {
  StorageService get _storage => ref.read(storageServiceProvider);
  BackupRestoreService get _service => ref.read(backupRestoreServiceProvider);

  @override
  BackupRestoreState build() {
    final String savedJson =
        _storage.getString(StorageKeys.lastLocalBackupJson);
    final String savedTs =
        _storage.getString(StorageKeys.lastLocalBackupTimestamp);
    return BackupRestoreState(
      hasQuickSnapshot: savedJson.isNotEmpty,
      lastSnapshotTimestamp: savedTs,
      statusMessage: null,
      isError: false,
    );
  }

  String generateCurrentJson() {
    final TalkTimeBackupPayload payload = _service.createBackup();
    return payload.toPrettyJson();
  }

  Future<void> saveQuickLocalSnapshot() async {
    final DateTime now = DateTime.now();
    final String jsonStr = _service.createBackup(now: now).toPrettyJson();
    final String ts = now.toIso8601String();
    await _storage.setString(StorageKeys.lastLocalBackupJson, jsonStr);
    await _storage.setString(StorageKeys.lastLocalBackupTimestamp, ts);
    state = state.copyWith(
      hasQuickSnapshot: true,
      lastSnapshotTimestamp: ts,
      statusMessage: 'Quick local backup saved.',
      isError: false,
    );
  }

  Future<bool> restoreFromQuickSnapshot() async {
    final String savedJson =
        _storage.getString(StorageKeys.lastLocalBackupJson);
    if (savedJson.isEmpty) return false;
    return restoreFromJsonString(savedJson);
  }

  Future<bool> restoreFromJsonString(String rawJson) async {
    final bool ok = await _service.restoreFromJson(rawJson);
    if (!ok) {
      state = state.copyWith(
        statusMessage: 'Invalid TalkTime JSON backup format.',
        isError: true,
      );
      return false;
    }

    _invalidateAllFeatureProviders();
    state = state.copyWith(
      statusMessage: 'Backup restored successfully!',
      isError: false,
    );
    return true;
  }

  Future<void> resetAllDefaults() async {
    await _service.resetAllToDefaults();
    _invalidateAllFeatureProviders();
    state = state.copyWith(
      statusMessage: 'All settings restored to factory defaults.',
      isError: false,
    );
  }

  void _invalidateAllFeatureProviders() {
    ref.invalidate(themeSettingsProvider);
    ref.invalidate(localeProvider);
    ref.invalidate(homeDashboardProvider);
    ref.invalidate(ttsSettingsProvider);
    ref.invalidate(schedulerProvider);
    ref.invalidate(remindersProvider);
    ref.invalidate(worldClockProvider);
    ref.invalidate(watchFaceCustomizationProvider);
    ref.invalidate(wallpaperProvider);
    ref.invalidate(widgetConfigProvider);
  }
}

final backupRestoreProvider =
    NotifierProvider<BackupRestoreNotifier, BackupRestoreState>(
  BackupRestoreNotifier.new,
);