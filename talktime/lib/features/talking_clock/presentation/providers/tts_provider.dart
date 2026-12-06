import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/services/storage_service.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/scheduler/domain/announcement_schedule.dart';
import 'package:talktime/features/scheduler/presentation/providers/scheduler_provider.dart';
import 'package:talktime/features/talking_clock/domain/tts_settings.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';

class TtsSettingsNotifier extends Notifier<TtsSettingsState> {
  StorageService get _storage => ref.read(storageServiceProvider);
  TtsService get _ttsService => ref.read(ttsServiceProvider);

  @override
  TtsSettingsState build() {
    final double rate = _storage.getDouble(
      StorageKeys.speechRate,
      defaultValue: 0.48,
    );
    final double pitch = _storage.getDouble(
      StorageKeys.speechPitch,
      defaultValue: 1.0,
    );
    final double volume = _storage.getDouble(
      StorageKeys.speechVolume,
      defaultValue: 1.0,
    );
    final String formatRaw = _storage.getString(
      StorageKeys.announcementFormat,
      defaultValue: AnnouncementFormat.greetingAndTime.storageValue,
    );
    final bool hourlyChime = _storage.getBool(
      StorageKeys.hourlyChimeEnabled,
      defaultValue: true,
    );
    final bool includeAmPm = _storage.getBool(
      StorageKeys.includeAmPm,
      defaultValue: true,
    );
    final String voiceName = _storage.getString(StorageKeys.selectedVoiceName);
    final String voiceLocale =
        _storage.getString(StorageKeys.selectedVoiceLocale);

    final TtsVoiceOption? savedVoice =
        (voiceName.isNotEmpty && voiceLocale.isNotEmpty)
            ? TtsVoiceOption(name: voiceName, locale: voiceLocale)
            : null;

    _ttsService.onQueueStateChanged = (bool speaking, int queued) {
      if (ref.mounted) {
        state = state.copyWith(isSpeaking: speaking, queuedCount: queued);
      }
    };

    Future.microtask(refreshInstalledVoices);

    return TtsSettingsState(
      speechRate: rate.clamp(0.2, 1.0),
      speechPitch: pitch.clamp(0.5, 2.0),
      speechVolume: volume.clamp(0.1, 1.0),
      announcementFormat: AnnouncementFormat.fromStorage(formatRaw),
      hourlyChimeEnabled: hourlyChime,
      includeAmPm: includeAmPm,
      selectedVoice: savedVoice,
      availableVoices: const [],
      isSpeaking: false,
      queuedCount: 0,
    );
  }

  Future<void> refreshInstalledVoices() async {
    final List<TtsVoiceOption> voices = await _ttsService.getInstalledVoices();
    if (ref.mounted) {
      state = state.copyWith(availableVoices: voices);
    }
  }

  Future<void> setSpeechRate(double rate) async {
    final double clamped = rate.clamp(0.2, 1.0);
    state = state.copyWith(speechRate: clamped);
    await _storage.setDouble(StorageKeys.speechRate, clamped);
  }

  Future<void> setSpeechPitch(double pitch) async {
    final double clamped = pitch.clamp(0.5, 2.0);
    state = state.copyWith(speechPitch: clamped);
    await _storage.setDouble(StorageKeys.speechPitch, clamped);
  }

  Future<void> setSpeechVolume(double volume) async {
    final double clamped = volume.clamp(0.1, 1.0);
    state = state.copyWith(speechVolume: clamped);
    await _storage.setDouble(StorageKeys.speechVolume, clamped);
  }

  Future<void> setAnnouncementFormat(AnnouncementFormat format) async {
    state = state.copyWith(announcementFormat: format);
    await _storage.setString(
      StorageKeys.announcementFormat,
      format.storageValue,
    );
  }

  Future<void> setHourlyChimeEnabled(bool enabled) async {
    state = state.copyWith(hourlyChimeEnabled: enabled);
    await _storage.setBool(StorageKeys.hourlyChimeEnabled, enabled);
  }

  Future<void> setIncludeAmPm(bool enabled) async {
    state = state.copyWith(includeAmPm: enabled);
    await _storage.setBool(StorageKeys.includeAmPm, enabled);
  }

  Future<void> selectVoice(TtsVoiceOption? voice) async {
    if (voice == null) {
      state = state.copyWith(clearSelectedVoice: true);
      await _storage.setString(StorageKeys.selectedVoiceName, '');
      await _storage.setString(StorageKeys.selectedVoiceLocale, '');
    } else {
      state = state.copyWith(selectedVoice: voice);
      await _storage.setString(StorageKeys.selectedVoiceName, voice.name);
      await _storage.setString(StorageKeys.selectedVoiceLocale, voice.locale);
    }
  }

  Future<void> speakTime({
    required DateTime timestamp,
    required bool use24HourFormat,
    required bool includeDate,
    bool immediate = true,
    bool forceChime = false,
  }) async {
    final AppLanguage language = ref.read(localeProvider);
    final AppLocalizations l10n = AppLocalizations(language);
    final String phrase = l10n.buildSpokenTimeAnnouncement(
      timestamp: timestamp,
      use24HourFormat: use24HourFormat,
      includeDate: includeDate,
      format: state.announcementFormat,
      includeAmPm: state.includeAmPm,
    );

    final bool shouldChime =
        forceChime || (state.hourlyChimeEnabled && timestamp.minute == 0);

    final SpeechRequest request = SpeechRequest(
      text: phrase,
      ttsLocale: language.ttsLocale,
      rate: state.speechRate,
      pitch: state.speechPitch,
      volume: state.speechVolume,
      voice: state.selectedVoice,
      playChimeFirst: shouldChime,
      dedupeKey: immediate
          ? null
          : 'slot_${timestamp.year}_${timestamp.month}_${timestamp.day}_${timestamp.hour}_${timestamp.minute}',
    );

    if (immediate) {
      await _ttsService.speakImmediate(request);
    } else {
      await _ttsService.enqueue(request);
    }
  }

  Future<void> stopSpeaking() async {
    await _ttsService.stopAll();
  }
}

final ttsSettingsProvider =
    NotifierProvider<TtsSettingsNotifier, TtsSettingsState>(
  TtsSettingsNotifier.new,
);

/// Foreground minute-boundary coordinator evaluating multi-profile schedules,
/// weekday masks, Quiet Hours, and Daily Briefings without overlapping speech.
class AutoAnnouncementCoordinator extends Notifier<int?> {
  int? _lastSlotSignature;
  int? _lastBriefingDaySignature;

  @override
  int? build() {
    ref.listen<DateTime>(liveClockProvider, (DateTime? previous, DateTime now) {
      if (now.second != 0) return;

      final HomeDashboardState dashboard = ref.read(homeDashboardProvider);
      final SchedulerState scheduler = ref.read(schedulerProvider);
      final schedulerService = ref.read(announcementSchedulerServiceProvider);
      final int minutesSinceMidnight = now.hour * 60 + now.minute;

      // 1. Check Daily Briefing trigger
      if (scheduler.dailyBriefingEnabled &&
          minutesSinceMidnight == scheduler.dailyBriefingMinutes &&
          !scheduler.quietHours.isQuietAt(now)) {
        final int daySig = now.year * 10000 + now.month * 100 + now.day;
        if (_lastBriefingDaySignature != daySig) {
          _lastBriefingDaySignature = daySig;
          ref.read(schedulerProvider.notifier).triggerDailyBriefingNow(now);
        }
      }

      // 2. Check Multi-Profile Schedule + Quiet Hours
      if (!dashboard.talkingClockEnabled) return;

      final int slotSignature = now.year * 100000000 +
          now.month * 1000000 +
          now.day * 10000 +
          minutesSinceMidnight;
      if (_lastSlotSignature == slotSignature) return;

      final AnnouncementSchedule? matchedSchedule =
          schedulerService.findMatchingSchedule(
        timestamp: now,
        schedules: scheduler.schedules,
        quietHours: scheduler.quietHours,
      );

      if (matchedSchedule != null) {
        _lastSlotSignature = slotSignature;
        state = slotSignature;
        final AppLanguage language = ref.read(localeProvider);
        final ttsSettings = ref.read(ttsSettingsProvider);
        final String phrase = schedulerService.buildPhraseForSchedule(
          timestamp: now,
          schedule: matchedSchedule,
          language: language,
          use24HourFormat: dashboard.use24HourFormat,
        );

        ref.read(ttsServiceProvider).enqueue(
              SpeechRequest(
                text: phrase,
                ttsLocale: language.ttsLocale,
                rate: ttsSettings.speechRate,
                pitch: ttsSettings.speechPitch,
                volume: ttsSettings.speechVolume,
                voice: ttsSettings.selectedVoice,
                playChimeFirst: matchedSchedule.playChime ||
                    (ttsSettings.hourlyChimeEnabled && now.minute == 0),
                dedupeKey: 'schedule_${matchedSchedule.id}_$slotSignature',
              ),
            );

        ref.read(schedulerProvider.notifier).logAnnouncement(
              sourceType: AnnouncementSourceType.scheduled,
              spokenText: phrase,
              scheduleName: matchedSchedule.name,
              timestamp: now,
            );
      }
    });

    return _lastSlotSignature;
  }
}

final autoAnnouncementCoordinatorProvider =
    NotifierProvider<AutoAnnouncementCoordinator, int?>(
  AutoAnnouncementCoordinator.new,
);