import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/services/storage_service.dart';
import 'package:talktime/features/reminders/domain/date_reminder.dart';
import 'package:talktime/features/scheduler/domain/announcement_schedule.dart';
import 'package:talktime/features/settings/domain/backup_payload.dart';
import 'package:talktime/features/utilities/domain/world_clock_city.dart';

class BackupRestoreService {
  const BackupRestoreService(this._storage);

  final StorageService _storage;

  Map<String, dynamic> _serializeBox(String boxName) {
    final box = _storage.box(boxName);
    final Map<String, dynamic> out = {};
    final Map<dynamic, dynamic> raw = box.toMap();
    for (final MapEntry<dynamic, dynamic> entry in raw.entries) {
      final dynamic val = entry.value;
      if (val is Map) {
        out[entry.key.toString()] = Map<String, dynamic>.from(val);
      } else {
        out[entry.key.toString()] = val;
      }
    }
    return out;
  }

  /// Creates a complete JSON backup of all preferences, schedules, reminders,
  /// world clock cities, and announcement history.
  TalkTimeBackupPayload createBackup({DateTime? now}) {
    final Map<String, dynamic> prefs = _storage.exportAllPreferences();
    // Avoid recursively embedding previous backup snapshots inside the export
    prefs.remove(StorageKeys.lastLocalBackupJson);
    prefs.remove(StorageKeys.lastLocalBackupTimestamp);

    return TalkTimeBackupPayload(
      schemaVersion: TalkTimeBackupPayload.currentSchemaVersion,
      appName: TalkTimeBackupPayload.expectedAppName,
      exportedAtIso: (now ?? DateTime.now()).toIso8601String(),
      preferences: prefs,
      schedules: _serializeBox(StorageKeys.schedulesBox),
      reminders: _serializeBox(StorageKeys.remindersBox),
      worldClockCities: _serializeBox(StorageKeys.worldClockBox),
      history: _serializeBox(StorageKeys.historyBox),
    );
  }

  /// Validates and restores a JSON backup into SharedPreferences and Hive boxes.
  /// Returns `true` if restored cleanly, or `false` if the JSON is invalid.
  Future<bool> restoreFromJson(String rawJson) async {
    final TalkTimeBackupPayload? payload =
        TalkTimeBackupPayload.tryParse(rawJson);
    if (payload == null) {
      return false;
    }

    await _storage.importAllPreferences(payload.preferences);

    await _replaceBox(StorageKeys.schedulesBox, payload.schedules);
    await _replaceBox(StorageKeys.remindersBox, payload.reminders);
    await _replaceBox(StorageKeys.worldClockBox, payload.worldClockCities);
    await _replaceBox(StorageKeys.historyBox, payload.history);

    return true;
  }

  Future<void> _replaceBox(
    String boxName,
    Map<String, dynamic> entries,
  ) async {
    final box = _storage.box(boxName);
    await box.clear();
    for (final MapEntry<String, dynamic> entry in entries.entries) {
      await box.put(entry.key, entry.value);
    }
  }

  /// Resets all preferences and Hive boxes back to clean factory defaults.
  Future<void> resetAllToDefaults() async {
    await _storage.importAllPreferences({
      StorageKeys.themeMode: 'system',
      StorageKeys.languageCode: 'en',
      StorageKeys.hapticFeedbackEnabled: true,
      StorageKeys.activeWatchFaceId: 'classic_dress',
      StorageKeys.use24HourFormat: false,
      StorageKeys.showSeconds: true,
      StorageKeys.showDate: true,
      StorageKeys.talkingClockEnabled: true,
      StorageKeys.announcementIntervalMinutes: 15,
      StorageKeys.favoriteWatchFaceIds:
          '["obsidian_gold_chrono","cyber_circuit_hud"]',
      StorageKeys.customClockAccentColor: 0,
      StorageKeys.customClockDialColor: 0,
      StorageKeys.clockTypographyStyle: 'modern',
      StorageKeys.widgetShowDate: true,
      StorageKeys.widgetTapSpeaksImmediately: true,
      StorageKeys.widgetDarkTheme: true,
      StorageKeys.widgetTransparentBackground: true,
      StorageKeys.speakingWindowEnabled: true,
      StorageKeys.speakingWindowStartMinutes: 8 * 60,
      StorageKeys.speakingWindowEndMinutes: 21 * 60,
      StorageKeys.quietHoursEnabled: true,
      StorageKeys.quietHoursStartMinutes: 22 * 60,
      StorageKeys.quietHoursEndMinutes: 7 * 60,
      StorageKeys.dailyBriefingEnabled: false,
      StorageKeys.dailyBriefingMinutes: 8 * 60,
      StorageKeys.dailyCustomMessage: '',
      StorageKeys.schedulesSeeded: true,
      StorageKeys.speechRate: 0.48,
      StorageKeys.speechPitch: 1.0,
      StorageKeys.speechVolume: 1.0,
      StorageKeys.selectedVoiceName: '',
      StorageKeys.selectedVoiceLocale: '',
      StorageKeys.announcementFormat: 'greeting_and_time',
      StorageKeys.hourlyChimeEnabled: true,
      StorageKeys.includeAmPm: true,
      StorageKeys.wallpaperEnabled: false,
      StorageKeys.wallpaperUrl: '',
      StorageKeys.wallpaperScrimOpacity: 0.42,
    });

    // Restore default Day/Night profiles
    final schedBox = _storage.box(StorageKeys.schedulesBox);
    await schedBox.clear();
    for (final AnnouncementSchedule profile
        in AnnouncementSchedule.defaultProfiles()) {
      await schedBox.put(profile.id, profile.toMap());
    }

    // Clear reminders & history
    await _storage.box(StorageKeys.remindersBox).clear();
    await _storage.box(StorageKeys.historyBox).clear();

    // Restore default 4 World Clock cities
    final worldBox = _storage.box(StorageKeys.worldClockBox);
    await worldBox.clear();
    for (final WorldClockCity city in WorldClockCity.defaultSelected()) {
      await worldBox.put(city.id, city.toMap());
    }
  }

  /// Helper to count stored items for diagnostics.
  int countStoredReminders() {
    return _storage
        .box(StorageKeys.remindersBox)
        .values
        .where((v) => v is Map && v.containsKey('month'))
        .map((v) => DateReminder.fromMap(v as Map))
        .length;
  }
}