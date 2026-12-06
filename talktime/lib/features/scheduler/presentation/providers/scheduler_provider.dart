import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/services/storage_service.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/scheduler/domain/announcement_schedule.dart';
import 'package:talktime/features/scheduler/services/announcement_scheduler_service.dart';
import 'package:talktime/features/talking_clock/presentation/providers/tts_provider.dart';
import 'package:talktime/features/talking_clock/services/background_clock_bridge.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';
import 'package:uuid/uuid.dart';

final announcementSchedulerServiceProvider =
    Provider<AnnouncementSchedulerService>((ref) {
  return const AnnouncementSchedulerService();
});

class SchedulerState {
  const SchedulerState({
    required this.schedules,
    required this.quietHours,
    required this.dailyBriefingEnabled,
    required this.dailyBriefingMinutes,
    required this.dailyCustomMessage,
    required this.history,
  });

  final List<AnnouncementSchedule> schedules;
  final QuietHoursConfig quietHours;
  final bool dailyBriefingEnabled;
  final int dailyBriefingMinutes;
  final String dailyCustomMessage;
  final List<AnnouncementHistoryEntry> history;

  TimeOfDay get dailyBriefingTimeOfDay => TimeOfDay(
        hour: dailyBriefingMinutes ~/ 60,
        minute: dailyBriefingMinutes % 60,
      );

  SchedulerState copyWith({
    List<AnnouncementSchedule>? schedules,
    QuietHoursConfig? quietHours,
    bool? dailyBriefingEnabled,
    int? dailyBriefingMinutes,
    String? dailyCustomMessage,
    List<AnnouncementHistoryEntry>? history,
  }) {
    return SchedulerState(
      schedules: schedules ?? this.schedules,
      quietHours: quietHours ?? this.quietHours,
      dailyBriefingEnabled: dailyBriefingEnabled ?? this.dailyBriefingEnabled,
      dailyBriefingMinutes: dailyBriefingMinutes ?? this.dailyBriefingMinutes,
      dailyCustomMessage: dailyCustomMessage ?? this.dailyCustomMessage,
      history: history ?? this.history,
    );
  }
}

class SchedulerNotifier extends Notifier<SchedulerState> {
  static const Uuid _uuid = Uuid();
  static const int _maxHistoryItems = 100;

  StorageService get _storage => ref.read(storageServiceProvider);
  AnnouncementSchedulerService get _service =>
      ref.read(announcementSchedulerServiceProvider);
  BackgroundClockService get _bgService =>
      ref.read(backgroundClockServiceProvider);

  @override
  SchedulerState build() {
    final List<AnnouncementSchedule> schedules = _loadSchedules();
    final QuietHoursConfig quietHours = QuietHoursConfig(
      enabled: _storage.getBool(
        StorageKeys.quietHoursEnabled,
        defaultValue: true,
      ),
      startMinutes: _storage.getInt(
        StorageKeys.quietHoursStartMinutes,
        defaultValue: 22 * 60, // 10:00 PM
      ),
      endMinutes: _storage.getInt(
        StorageKeys.quietHoursEndMinutes,
        defaultValue: 7 * 60, // 7:00 AM
      ),
    );
    final bool briefingEnabled = _storage.getBool(
      StorageKeys.dailyBriefingEnabled,
      defaultValue: false,
    );
    final int briefingMin = _storage.getInt(
      StorageKeys.dailyBriefingMinutes,
      defaultValue: 8 * 60, // 8:00 AM
    );
    final String briefingMsg = _storage.getString(
      StorageKeys.dailyCustomMessage,
      defaultValue: '',
    );
    final List<AnnouncementHistoryEntry> history = _loadHistory();

    return SchedulerState(
      schedules: schedules,
      quietHours: quietHours,
      dailyBriefingEnabled: briefingEnabled,
      dailyBriefingMinutes: briefingMin,
      dailyCustomMessage: briefingMsg,
      history: history,
    );
  }

  List<AnnouncementSchedule> _loadSchedules() {
    final box = _storage.box(StorageKeys.schedulesBox);
    final bool alreadySeeded = _storage.getBool(
      StorageKeys.schedulesSeeded,
      defaultValue: false,
    );

    if (box.isEmpty && !alreadySeeded) {
      final List<AnnouncementSchedule> defaults =
          AnnouncementSchedule.defaultProfiles();
      for (final AnnouncementSchedule item in defaults) {
        box.put(item.id, item.toMap());
      }
      _storage.setBool(StorageKeys.schedulesSeeded, true);
      return defaults;
    }

    final List<AnnouncementSchedule> loaded = [];
    for (final dynamic value in box.values) {
      if (value is Map) {
        loaded.add(AnnouncementSchedule.fromMap(value));
      }
    }
    return loaded;
  }

  List<AnnouncementHistoryEntry> _loadHistory() {
    final box = _storage.box(StorageKeys.historyBox);
    final List<AnnouncementHistoryEntry> entries = [];
    for (final dynamic value in box.values) {
      if (value is Map) {
        entries.add(AnnouncementHistoryEntry.fromMap(value));
      }
    }
    entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return entries;
  }

  Future<void> _persistSchedules(List<AnnouncementSchedule> list) async {
    final box = _storage.box(StorageKeys.schedulesBox);
    await box.clear();
    for (final AnnouncementSchedule schedule in list) {
      await box.put(schedule.id, schedule.toMap());
    }
    await _storage.setBool(StorageKeys.schedulesSeeded, true);
    await syncNativeBackgroundSchedules();
  }

  Future<void> syncNativeBackgroundSchedules() async {
    final HomeDashboardState dashboard = ref.read(homeDashboardProvider);
    final AppLanguage language = ref.read(localeProvider);
    final ScheduledAnnouncementMatch? nextMatch =
        _service.computeNextAnnouncement(
      from: DateTime.now(),
      schedules: state.schedules,
      quietHours: state.quietHours,
      masterEnabled: dashboard.talkingClockEnabled,
    );

    await _bgService.syncSchedule(
      enabled: dashboard.talkingClockEnabled,
      intervalMinutes: dashboard.intervalMinutes,
      language: language,
      use24HourFormat: dashboard.use24HourFormat,
      includeDate: dashboard.showDate,
      windowEnabled: dashboard.speakingWindowEnabled,
      windowStartMinutes: dashboard.speakingWindowStartMinutes,
      windowEndMinutes: dashboard.speakingWindowEndMinutes,
      schedules: state.schedules,
      quietHours: state.quietHours,
      nextTriggerTime: nextMatch?.fireTime,
    );
  }

  ScheduledAnnouncementMatch? computeNextMatch(DateTime from) {
    final bool masterEnabled =
        ref.read(homeDashboardProvider).talkingClockEnabled;
    return _service.computeNextAnnouncement(
      from: from,
      schedules: state.schedules,
      quietHours: state.quietHours,
      masterEnabled: masterEnabled,
    );
  }

  Future<void> addSchedule({
    required String name,
    required int intervalMinutes,
    required int startMinutes,
    required int endMinutes,
    required Set<int> weekdays,
    required bool includeGreeting,
    required bool includeAmPm,
    required bool includeDate,
    required bool playChime,
    String customMessage = '',
  }) async {
    final AnnouncementSchedule created = AnnouncementSchedule(
      id: _uuid.v4(),
      name: name.trim().isEmpty ? 'Custom Schedule' : name.trim(),
      enabled: true,
      intervalMinutes: intervalMinutes.clamp(1, 720),
      startMinutes: startMinutes,
      endMinutes: endMinutes,
      weekdays: weekdays.isEmpty ? AnnouncementSchedule.allWeekdays : weekdays,
      includeGreeting: includeGreeting,
      includeAmPm: includeAmPm,
      includeDate: includeDate,
      playChime: playChime,
      customMessage: customMessage.trim(),
    );
    final List<AnnouncementSchedule> updated = [...state.schedules, created];
    state = state.copyWith(schedules: updated);
    await _persistSchedules(updated);
  }

  Future<void> updateSchedule(AnnouncementSchedule updatedItem) async {
    final List<AnnouncementSchedule> updated = state.schedules
        .map((s) => s.id == updatedItem.id ? updatedItem : s)
        .toList();
    state = state.copyWith(schedules: updated);
    await _persistSchedules(updated);
  }

  Future<void> toggleSchedule(String id, bool enabled) async {
    final List<AnnouncementSchedule> updated = state.schedules
        .map((s) => s.id == id ? s.copyWith(enabled: enabled) : s)
        .toList();
    state = state.copyWith(schedules: updated);
    await _persistSchedules(updated);
  }

  Future<void> deleteSchedule(String id) async {
    final List<AnnouncementSchedule> updated =
        state.schedules.where((s) => s.id != id).toList();
    state = state.copyWith(schedules: updated);
    await _persistSchedules(updated);
  }

  Future<void> restoreDefaultProfiles() async {
    final List<AnnouncementSchedule> defaults =
        AnnouncementSchedule.defaultProfiles();
    state = state.copyWith(schedules: defaults);
    await _persistSchedules(defaults);
  }

  Future<void> setQuietHoursEnabled(bool enabled) async {
    final QuietHoursConfig updated = state.quietHours.copyWith(enabled: enabled);
    state = state.copyWith(quietHours: updated);
    await _storage.setBool(StorageKeys.quietHoursEnabled, enabled);
    await syncNativeBackgroundSchedules();
  }

  Future<void> setQuietHoursRange({
    required TimeOfDay start,
    required TimeOfDay end,
  }) async {
    final int startMin = start.hour * 60 + start.minute;
    final int endMin = end.hour * 60 + end.minute;
    final QuietHoursConfig updated = state.quietHours.copyWith(
      enabled: true,
      startMinutes: startMin,
      endMinutes: endMin,
    );
    state = state.copyWith(quietHours: updated);
    await _storage.setBool(StorageKeys.quietHoursEnabled, true);
    await _storage.setInt(StorageKeys.quietHoursStartMinutes, startMin);
    await _storage.setInt(StorageKeys.quietHoursEndMinutes, endMin);
    await syncNativeBackgroundSchedules();
  }

  Future<void> setDailyBriefingEnabled(bool enabled) async {
    state = state.copyWith(dailyBriefingEnabled: enabled);
    await _storage.setBool(StorageKeys.dailyBriefingEnabled, enabled);
  }

  Future<void> setDailyBriefingTime(TimeOfDay time) async {
    final int minutes = time.hour * 60 + time.minute;
    state = state.copyWith(
      dailyBriefingEnabled: true,
      dailyBriefingMinutes: minutes,
    );
    await _storage.setBool(StorageKeys.dailyBriefingEnabled, true);
    await _storage.setInt(StorageKeys.dailyBriefingMinutes, minutes);
  }

  Future<void> setDailyCustomMessage(String message) async {
    state = state.copyWith(dailyCustomMessage: message);
    await _storage.setString(StorageKeys.dailyCustomMessage, message);
  }

  Future<void> previewSchedule(AnnouncementSchedule schedule) async {
    final DateTime now = DateTime.now();
    final AppLanguage language = ref.read(localeProvider);
    final bool use24h = ref.read(homeDashboardProvider).use24HourFormat;
    final ttsSettings = ref.read(ttsSettingsProvider);

    final String phrase = _service.buildPhraseForSchedule(
      timestamp: now,
      schedule: schedule,
      language: language,
      use24HourFormat: use24h,
    );

    await ref.read(ttsServiceProvider).speakImmediate(
          SpeechRequest(
            text: phrase,
            ttsLocale: language.ttsLocale,
            rate: ttsSettings.speechRate,
            pitch: ttsSettings.speechPitch,
            volume: ttsSettings.speechVolume,
            voice: ttsSettings.selectedVoice,
            playChimeFirst: schedule.playChime,
          ),
        );

    await logAnnouncement(
      sourceType: AnnouncementSourceType.preview,
      spokenText: phrase,
      scheduleName: schedule.name,
      timestamp: now,
    );
  }

  Future<void> triggerDailyBriefingNow([DateTime? overrideTime]) async {
    final DateTime now = overrideTime ?? DateTime.now();
    final AppLanguage language = ref.read(localeProvider);
    final AppLocalizations l10n = AppLocalizations(language);
    final bool use24h = ref.read(homeDashboardProvider).use24HourFormat;
    final ttsSettings = ref.read(ttsSettingsProvider);

    final String base = l10n.buildSpokenTimeAnnouncement(
      timestamp: now,
      use24HourFormat: use24h,
      includeDate: true,
      includeAmPm: ttsSettings.includeAmPm,
    );
    final String custom = state.dailyCustomMessage.trim();
    final String fullBriefing = custom.isEmpty ? base : '$base $custom';

    await ref.read(ttsServiceProvider).enqueue(
          SpeechRequest(
            text: fullBriefing,
            ttsLocale: language.ttsLocale,
            rate: ttsSettings.speechRate,
            pitch: ttsSettings.speechPitch,
            volume: ttsSettings.speechVolume,
            voice: ttsSettings.selectedVoice,
            playChimeFirst: ttsSettings.hourlyChimeEnabled,
            dedupeKey:
                'daily_briefing_${now.year}_${now.month}_${now.day}_${now.hour}_${now.minute}',
          ),
        );

    await logAnnouncement(
      sourceType: AnnouncementSourceType.dailyBriefing,
      spokenText: fullBriefing,
      timestamp: now,
    );
  }

  Future<void> logAnnouncement({
    required AnnouncementSourceType sourceType,
    required String spokenText,
    String? scheduleName,
    DateTime? timestamp,
  }) async {
    final AppLanguage language = ref.read(localeProvider);
    final AnnouncementHistoryEntry entry = AnnouncementHistoryEntry(
      id: _uuid.v4(),
      timestamp: timestamp ?? DateTime.now(),
      sourceType: sourceType,
      spokenText: spokenText,
      languageCode: language.code,
      scheduleName: scheduleName,
    );

    final List<AnnouncementHistoryEntry> updated = [
      entry,
      ...state.history,
    ].take(_maxHistoryItems).toList();

    state = state.copyWith(history: updated);

    final box = _storage.box(StorageKeys.historyBox);
    await box.clear();
    for (final AnnouncementHistoryEntry item in updated) {
      await box.put(item.id, item.toMap());
    }
  }

  Future<void> clearHistory() async {
    state = state.copyWith(history: const []);
    await _storage.box(StorageKeys.historyBox).clear();
  }
}

final schedulerProvider =
    NotifierProvider<SchedulerNotifier, SchedulerState>(
  SchedulerNotifier.new,
);