import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/features/scheduler/domain/announcement_schedule.dart';
import 'package:talktime/features/talking_clock/domain/tts_settings.dart';

class ScheduledAnnouncementMatch {
  const ScheduledAnnouncementMatch({
    required this.fireTime,
    required this.schedule,
  });

  final DateTime fireTime;
  final AnnouncementSchedule schedule;
}

class AnnouncementSchedulerService {
  const AnnouncementSchedulerService();

  /// Returns the highest-priority enabled schedule matching [timestamp],
  /// or `null` if suppressed by Quiet Hours or outside all schedule windows.
  AnnouncementSchedule? findMatchingSchedule({
    required DateTime timestamp,
    required List<AnnouncementSchedule> schedules,
    required QuietHoursConfig quietHours,
  }) {
    if (quietHours.isQuietAt(timestamp)) {
      return null;
    }
    for (final AnnouncementSchedule schedule in schedules) {
      if (schedule.matchesIntervalBoundary(timestamp)) {
        return schedule;
      }
    }
    return null;
  }

  /// Resolves the exact next scheduled announcement after [from] across up to 7 days,
  /// honoring per-schedule weekdays, active time ranges, intervals, and Quiet Hours.
  ScheduledAnnouncementMatch? computeNextAnnouncement({
    required DateTime from,
    required List<AnnouncementSchedule> schedules,
    required QuietHoursConfig quietHours,
    required bool masterEnabled,
  }) {
    if (!masterEnabled) return null;
    final List<AnnouncementSchedule> activeSchedules =
        schedules.where((s) => s.enabled && s.weekdays.isNotEmpty).toList();
    if (activeSchedules.isEmpty) return null;

    final DateTime baseMinute = DateTime(
      from.year,
      from.month,
      from.day,
      from.hour,
      from.minute,
    );

    // Search minute-by-minute up to 7 full days (10,080 minutes).
    for (int offset = 1; offset <= 10080; offset++) {
      final DateTime candidate = baseMinute.add(Duration(minutes: offset));
      if (quietHours.isQuietAt(candidate)) {
        continue;
      }
      for (final AnnouncementSchedule schedule in activeSchedules) {
        if (schedule.matchesIntervalBoundary(candidate)) {
          return ScheduledAnnouncementMatch(
            fireTime: candidate,
            schedule: schedule,
          );
        }
      }
    }
    return null;
  }

  /// Builds the localized spoken announcement tailored to a specific schedule profile.
  String buildPhraseForSchedule({
    required DateTime timestamp,
    required AnnouncementSchedule schedule,
    required AppLanguage language,
    required bool use24HourFormat,
  }) {
    final AppLocalizations l10n = AppLocalizations(language);
    final AnnouncementFormat format = schedule.includeGreeting
        ? AnnouncementFormat.greetingAndTime
        : AnnouncementFormat.concise;

    final String basePhrase = l10n.buildSpokenTimeAnnouncement(
      timestamp: timestamp,
      use24HourFormat: use24HourFormat,
      includeDate: schedule.includeDate,
      format: format,
      includeAmPm: schedule.includeAmPm,
    );

    final String note = schedule.customMessage.trim();
    if (note.isEmpty) {
      return basePhrase;
    }
    return '$basePhrase $note';
  }
}