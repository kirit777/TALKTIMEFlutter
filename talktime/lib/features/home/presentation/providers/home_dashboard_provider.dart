import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/services/storage_service.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/clock_engine/presentation/providers/clock_engine_provider.dart';
import 'package:talktime/features/clock_engine/services/clock_service.dart';
import 'package:talktime/features/scheduler/domain/announcement_schedule.dart';
import 'package:talktime/features/scheduler/presentation/providers/scheduler_provider.dart';
import 'package:talktime/features/talking_clock/presentation/providers/tts_provider.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';

final liveClockProvider = Provider<DateTime>((ref) {
  return ref.watch(clockTickerProvider);
});

class UpcomingReminderSummary {
  const UpcomingReminderSummary({
    required this.title,
    required this.dateLabel,
    required this.daysRemaining,
  });

  final String title;
  final String dateLabel;
  final int daysRemaining;
}

class HomeDashboardState {
  const HomeDashboardState({
    required this.talkingClockEnabled,
    required this.intervalMinutes,
    required this.use24HourFormat,
    required this.showSeconds,
    required this.showDate,
    required this.activeWatchFaceId,
    required this.isSpeaking,
    required this.lastSpokenPhrase,
    required this.nextReminder,
    this.speakingWindowEnabled = true,
    this.speakingWindowStartMinutes = 8 * 60,
    this.speakingWindowEndMinutes = 21 * 60,
  });

  final bool talkingClockEnabled;
  final int intervalMinutes;
  final bool use24HourFormat;
  final bool showSeconds;
  final bool showDate;
  final String activeWatchFaceId;
  final bool isSpeaking;
  final String? lastSpokenPhrase;
  final UpcomingReminderSummary? nextReminder;
  final bool speakingWindowEnabled;
  final int speakingWindowStartMinutes;
  final int speakingWindowEndMinutes;

  WatchFaceDescriptor get activeWatchFace =>
      WatchFaceDescriptor.fromStorageValue(activeWatchFaceId);

  TimeOfDay get windowStartTimeOfDay => TimeOfDay(
        hour: speakingWindowStartMinutes ~/ 60,
        minute: speakingWindowStartMinutes % 60,
      );

  TimeOfDay get windowEndTimeOfDay => TimeOfDay(
        hour: speakingWindowEndMinutes ~/ 60,
        minute: speakingWindowEndMinutes % 60,
      );

  HomeDashboardState copyWith({
    bool? talkingClockEnabled,
    int? intervalMinutes,
    bool? use24HourFormat,
    bool? showSeconds,
    bool? showDate,
    String? activeWatchFaceId,
    bool? isSpeaking,
    String? lastSpokenPhrase,
    UpcomingReminderSummary? nextReminder,
    bool? speakingWindowEnabled,
    int? speakingWindowStartMinutes,
    int? speakingWindowEndMinutes,
  }) {
    return HomeDashboardState(
      talkingClockEnabled: talkingClockEnabled ?? this.talkingClockEnabled,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      use24HourFormat: use24HourFormat ?? this.use24HourFormat,
      showSeconds: showSeconds ?? this.showSeconds,
      showDate: showDate ?? this.showDate,
      activeWatchFaceId: activeWatchFaceId ?? this.activeWatchFaceId,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      lastSpokenPhrase: lastSpokenPhrase ?? this.lastSpokenPhrase,
      nextReminder: nextReminder ?? this.nextReminder,
      speakingWindowEnabled:
          speakingWindowEnabled ?? this.speakingWindowEnabled,
      speakingWindowStartMinutes:
          speakingWindowStartMinutes ?? this.speakingWindowStartMinutes,
      speakingWindowEndMinutes:
          speakingWindowEndMinutes ?? this.speakingWindowEndMinutes,
    );
  }

  bool isWithinSpeakingWindow(DateTime timestamp) {
    if (!speakingWindowEnabled) return true;
    final int currentMin = timestamp.hour * 60 + timestamp.minute;
    if (speakingWindowStartMinutes == speakingWindowEndMinutes) {
      return true;
    }
    if (speakingWindowStartMinutes < speakingWindowEndMinutes) {
      return currentMin >= speakingWindowStartMinutes &&
          currentMin <= speakingWindowEndMinutes;
    }
    return currentMin >= speakingWindowStartMinutes ||
        currentMin <= speakingWindowEndMinutes;
  }

  DateTime? computeNextAnnouncementTime(DateTime now) {
    if (!talkingClockEnabled || intervalMinutes <= 0) {
      return null;
    }
    final int minutesSinceMidnight = now.hour * 60 + now.minute;
    final int nextSlotMinutes =
        ((minutesSinceMidnight ~/ intervalMinutes) + 1) * intervalMinutes;
    final DateTime midnight = DateTime(now.year, now.month, now.day);
    DateTime candidate = midnight.add(Duration(minutes: nextSlotMinutes));

    if (!speakingWindowEnabled) {
      return candidate;
    }

    final int maxSteps = (48 * 60) ~/ intervalMinutes + 2;
    for (int i = 0; i < maxSteps; i++) {
      if (isWithinSpeakingWindow(candidate)) {
        return candidate;
      }
      candidate = candidate.add(Duration(minutes: intervalMinutes));
    }
    return candidate;
  }

  ClockSnapshot buildClockSnapshot(DateTime now, ClockService clockService) {
    return clockService.buildSnapshot(
      timestamp: now,
      use24HourFormat: use24HourFormat,
      showSeconds: showSeconds,
      showDate: showDate,
      watchFaceName: activeWatchFace.name,
    );
  }
}

class HomeDashboardNotifier extends Notifier<HomeDashboardState> {
  StorageService get _storage => ref.read(storageServiceProvider);
  TtsService get _ttsService => ref.read(ttsServiceProvider);
  ClockService get _clockService => ref.read(clockServiceProvider);

  @override
  HomeDashboardState build() {
    final bool talkingEnabled = _storage.getBool(
      StorageKeys.talkingClockEnabled,
      defaultValue: true,
    );
    final int savedInterval = _storage.getInt(
      StorageKeys.announcementIntervalMinutes,
      defaultValue: 15,
    );
    final bool use24Hour = _storage.getBool(
      StorageKeys.use24HourFormat,
      defaultValue: false,
    );
    final bool showSeconds = _storage.getBool(
      StorageKeys.showSeconds,
      defaultValue: true,
    );
    final bool showDate = _storage.getBool(
      StorageKeys.showDate,
      defaultValue: true,
    );
    final String savedFace = _storage.getString(
      StorageKeys.activeWatchFaceId,
      defaultValue: WatchFaceDescriptor.defaultFace.id,
    );
    final bool windowEnabled = _storage.getBool(
      StorageKeys.speakingWindowEnabled,
      defaultValue: true,
    );
    final int windowStart = _storage.getInt(
      StorageKeys.speakingWindowStartMinutes,
      defaultValue: 8 * 60,
    );
    final int windowEnd = _storage.getInt(
      StorageKeys.speakingWindowEndMinutes,
      defaultValue: 21 * 60,
    );

    final WatchFaceDescriptor resolvedFace =
        WatchFaceDescriptor.fromStorageValue(savedFace);

    ref.watch(localeProvider);
    Future.microtask(() {
      if (ref.mounted) {
        ref.read(schedulerProvider.notifier).syncNativeBackgroundSchedules();
      }
    });

    return HomeDashboardState(
      talkingClockEnabled: talkingEnabled,
      intervalMinutes: savedInterval > 0 ? savedInterval : 15,
      use24HourFormat: use24Hour,
      showSeconds: showSeconds,
      showDate: showDate,
      activeWatchFaceId: resolvedFace.id,
      isSpeaking: false,
      lastSpokenPhrase: null,
      nextReminder: _loadNextReminderPreview(),
      speakingWindowEnabled: windowEnabled,
      speakingWindowStartMinutes: windowStart,
      speakingWindowEndMinutes: windowEnd,
    );
  }

  UpcomingReminderSummary? _loadNextReminderPreview() {
    final box = _storage.box(StorageKeys.remindersBox);
    if (box.isEmpty) {
      return null;
    }
    final dynamic first = box.values.first;
    if (first is Map) {
      return UpcomingReminderSummary(
        title: (first['title'] as String?) ?? 'Upcoming Reminder',
        dateLabel: (first['dateLabel'] as String?) ?? 'Scheduled',
        daysRemaining: (first['daysRemaining'] as int?) ?? 0,
      );
    }
    return null;
  }

  Future<void> selectWatchFace(WatchFaceDescriptor face) async {
    state = state.copyWith(activeWatchFaceId: face.id);
    await _storage.setString(StorageKeys.activeWatchFaceId, face.id);
  }

  Future<void> cycleNextWatchFace() async {
    final List<WatchFaceDescriptor> faces = WatchFaceDescriptor.allFaces;
    final int currentIndex = faces.indexWhere(
      (face) => face.id == state.activeWatchFace.id,
    );
    final int nextIndex = (currentIndex + 1) % faces.length;
    await selectWatchFace(faces[nextIndex]);
  }

  Future<void> toggleTalkingClock(bool enabled) async {
    state = state.copyWith(talkingClockEnabled: enabled);
    await _storage.setBool(StorageKeys.talkingClockEnabled, enabled);
    await ref.read(schedulerProvider.notifier).syncNativeBackgroundSchedules();
    if (!enabled && ref.mounted && state.isSpeaking) {
      await _ttsService.stopAll();
      if (ref.mounted) {
        state = state.copyWith(isSpeaking: false);
      }
    }
  }

  Future<void> setIntervalMinutes(int minutes) async {
    if (minutes <= 0) return;
    state = state.copyWith(
      intervalMinutes: minutes,
      talkingClockEnabled: true,
    );
    await _storage.setInt(StorageKeys.announcementIntervalMinutes, minutes);
    await _storage.setBool(StorageKeys.talkingClockEnabled, true);
    await ref.read(schedulerProvider.notifier).syncNativeBackgroundSchedules();
  }

  Future<void> setSpeakingWindowEnabled(bool enabled) async {
    state = state.copyWith(speakingWindowEnabled: enabled);
    await _storage.setBool(StorageKeys.speakingWindowEnabled, enabled);
    await ref.read(schedulerProvider.notifier).syncNativeBackgroundSchedules();
  }

  Future<void> setSpeakingWindowRange({
    required TimeOfDay start,
    required TimeOfDay end,
  }) async {
    final int startMin = start.hour * 60 + start.minute;
    final int endMin = end.hour * 60 + end.minute;
    state = state.copyWith(
      speakingWindowEnabled: true,
      speakingWindowStartMinutes: startMin,
      speakingWindowEndMinutes: endMin,
    );
    await _storage.setBool(StorageKeys.speakingWindowEnabled, true);
    await _storage.setInt(StorageKeys.speakingWindowStartMinutes, startMin);
    await _storage.setInt(StorageKeys.speakingWindowEndMinutes, endMin);
    await ref.read(schedulerProvider.notifier).syncNativeBackgroundSchedules();
  }

  Future<void> toggle24HourFormat(bool value) async {
    state = state.copyWith(use24HourFormat: value);
    await _storage.setBool(StorageKeys.use24HourFormat, value);
    await ref.read(schedulerProvider.notifier).syncNativeBackgroundSchedules();
  }

  Future<void> toggleShowSeconds(bool value) async {
    state = state.copyWith(showSeconds: value);
    await _storage.setBool(StorageKeys.showSeconds, value);
  }

  Future<void> toggleShowDate(bool value) async {
    state = state.copyWith(showDate: value);
    await _storage.setBool(StorageKeys.showDate, value);
    await ref.read(schedulerProvider.notifier).syncNativeBackgroundSchedules();
  }

  Future<void> speakCurrentTime([DateTime? overrideTime]) async {
    final DateTime now = overrideTime ?? _clockService.now();
    final AppLanguage language = ref.read(localeProvider);
    final AppLocalizations l10n = AppLocalizations(language);
    final ttsSettings = ref.read(ttsSettingsProvider);
    final String phrase = l10n.buildSpokenTimeAnnouncement(
      timestamp: now,
      use24HourFormat: state.use24HourFormat,
      includeDate: state.showDate,
      format: ttsSettings.announcementFormat,
      includeAmPm: ttsSettings.includeAmPm,
    );
    state = state.copyWith(
      isSpeaking: true,
      lastSpokenPhrase: phrase,
    );
    try {
      await ref.read(ttsSettingsProvider.notifier).speakTime(
            timestamp: now,
            use24HourFormat: state.use24HourFormat,
            includeDate: state.showDate,
            immediate: true,
          );
      if (ref.mounted) {
        await ref.read(schedulerProvider.notifier).logAnnouncement(
              sourceType: AnnouncementSourceType.manual,
              spokenText: phrase,
              timestamp: now,
            );
      }
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isSpeaking: false);
      }
    }
  }
}

final homeDashboardProvider =
    NotifierProvider<HomeDashboardNotifier, HomeDashboardState>(
  HomeDashboardNotifier.new,
);