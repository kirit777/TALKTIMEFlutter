import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/services/storage_service.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/reminders/domain/date_reminder.dart';
import 'package:talktime/features/reminders/services/reminder_service.dart';
import 'package:talktime/features/scheduler/domain/announcement_schedule.dart';
import 'package:talktime/features/scheduler/presentation/providers/scheduler_provider.dart';
import 'package:talktime/features/talking_clock/presentation/providers/tts_provider.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';
import 'package:uuid/uuid.dart';

final reminderServiceProvider = Provider<ReminderService>((ref) {
  return const ReminderService();
});

class RemindersNotifier extends Notifier<List<DateReminder>> {
  static const Uuid _uuid = Uuid();

  StorageService get _storage => ref.read(storageServiceProvider);
  ReminderService get _service => ref.read(reminderServiceProvider);

  @override
  List<DateReminder> build() {
    final box = _storage.box(StorageKeys.remindersBox);
    final List<DateReminder> loaded = [];
    for (final dynamic value in box.values) {
      if (value is Map && value.containsKey('month')) {
        loaded.add(DateReminder.fromMap(value));
      }
    }
    return _service.sortUpcoming(loaded, DateTime.now());
  }

  Future<void> _persist(List<DateReminder> items) async {
    final List<DateReminder> sorted =
        _service.sortUpcoming(items, DateTime.now());
    state = sorted;
    final box = _storage.box(StorageKeys.remindersBox);
    await box.clear();
    for (final DateReminder item in sorted) {
      await box.put(item.id, item.toMap());
    }
  }

  Future<void> addReminder({
    required String title,
    required String relationship,
    required ReminderCategory category,
    required int month,
    required int day,
    int? startYear,
    required Set<int> notifyDaysBefore,
    required int reminderHour,
    required int reminderMinute,
    required bool speakAloudEnabled,
    String customWish = '',
  }) async {
    final DateReminder created = DateReminder(
      id: _uuid.v4(),
      title: title.trim().isEmpty ? 'Special Day' : title.trim(),
      relationship: relationship,
      category: category,
      month: month,
      day: day,
      startYear: startYear,
      notifyDaysBefore: notifyDaysBefore.isEmpty ? {0} : notifyDaysBefore,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      speakAloudEnabled: speakAloudEnabled,
      customWish: customWish.trim(),
      enabled: true,
    );
    await _persist([...state, created]);
  }

  Future<void> updateReminder(DateReminder updated) async {
    final List<DateReminder> next =
        state.map((r) => r.id == updated.id ? updated : r).toList();
    await _persist(next);
  }

  Future<void> toggleReminder(String id, bool enabled) async {
    final List<DateReminder> next = state
        .map((r) => r.id == id ? r.copyWith(enabled: enabled) : r)
        .toList();
    await _persist(next);
  }

  Future<void> deleteReminder(String id) async {
    final List<DateReminder> next =
        state.where((r) => r.id != id).toList();
    await _persist(next);
  }

  Future<void> speakReminder(
    DateReminder reminder, {
    bool immediate = true,
    DateTime? overrideNow,
  }) async {
    final DateTime now = overrideNow ?? DateTime.now();
    final AppLanguage language = ref.read(localeProvider);
    final ttsSettings = ref.read(ttsSettingsProvider);
    final String wish = _service.buildSpokenWish(
      reminder: reminder,
      now: now,
      language: language,
    );

    final SpeechRequest request = SpeechRequest(
      text: wish,
      ttsLocale: language.ttsLocale,
      rate: ttsSettings.speechRate,
      pitch: ttsSettings.speechPitch,
      volume: ttsSettings.speechVolume,
      voice: ttsSettings.selectedVoice,
      playChimeFirst: ttsSettings.hourlyChimeEnabled,
      dedupeKey: immediate
          ? null
          : 'reminder_${reminder.id}_${now.year}_${now.month}_${now.day}_${now.hour}_${now.minute}',
    );

    if (immediate) {
      await ref.read(ttsServiceProvider).speakImmediate(request);
    } else {
      await ref.read(ttsServiceProvider).enqueue(request);
    }

    if (ref.mounted) {
      await ref.read(schedulerProvider.notifier).logAnnouncement(
            sourceType: immediate
                ? AnnouncementSourceType.preview
                : AnnouncementSourceType.scheduled,
            spokenText: wish,
            scheduleName: reminder.title,
            timestamp: now,
          );
    }
  }
}

final remindersProvider =
    NotifierProvider<RemindersNotifier, List<DateReminder>>(
  RemindersNotifier.new,
);

/// Foreground minute-boundary listener that speaks due Birthday/Anniversary
/// reminders at their configured time and advance offsets.
class ReminderAutoAnnouncer extends Notifier<void> {
  final Set<String> _firedMinuteKeys = {};

  @override
  void build() {
    ref.listen<DateTime>(liveClockProvider, (_, DateTime now) {
      if (now.second != 0) return;

      final SchedulerState scheduler = ref.read(schedulerProvider);
      if (scheduler.quietHours.isQuietAt(now)) return;

      final List<DateReminder> allReminders = ref.read(remindersProvider);
      final ReminderService service = ref.read(reminderServiceProvider);
      final List<DateReminder> due = service.findDueReminders(
        now: now,
        reminders: allReminders,
      );

      for (final DateReminder reminder in due) {
        final String key =
            '${reminder.id}_${now.year}_${now.month}_${now.day}_${now.hour}_${now.minute}';
        if (_firedMinuteKeys.contains(key)) continue;
        _firedMinuteKeys.add(key);

        ref.read(remindersProvider.notifier).speakReminder(
              reminder,
              immediate: false,
              overrideNow: now,
            );
      }
    });
  }
}

final reminderAutoAnnouncerProvider =
    NotifierProvider<ReminderAutoAnnouncer, void>(
  ReminderAutoAnnouncer.new,
);