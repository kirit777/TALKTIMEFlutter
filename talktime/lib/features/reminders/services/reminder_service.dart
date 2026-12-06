import 'package:intl/intl.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/features/reminders/domain/date_reminder.dart';

class ReminderService {
  const ReminderService();

  /// Sorts reminders chronologically by nearest upcoming occurrence.
  List<DateReminder> sortUpcoming(
    List<DateReminder> reminders,
    DateTime now,
  ) {
    final List<DateReminder> copy = List<DateReminder>.from(reminders);
    copy.sort((a, b) {
      if (a.enabled != b.enabled) {
        return a.enabled ? -1 : 1;
      }
      return a.daysUntil(now).compareTo(b.daysUntil(now));
    });
    return copy;
  }

  /// Returns all enabled reminders whose advance alert offset (0, 1, or 7 days)
  /// and scheduled (hour, minute) match [now].
  List<DateReminder> findDueReminders({
    required DateTime now,
    required List<DateReminder> reminders,
  }) {
    final List<DateReminder> due = [];
    for (final DateReminder item in reminders) {
      if (!item.enabled || !item.speakAloudEnabled) continue;
      if (now.hour != item.reminderHour || now.minute != item.reminderMinute) {
        continue;
      }
      final int remaining = item.daysUntil(now);
      if (item.notifyDaysBefore.contains(remaining)) {
        due.add(item);
      }
    }
    return due;
  }

  String formatMonthDay(DateReminder reminder, DateTime referenceNow) {
    final DateTime date = reminder.nextOccurrence(referenceNow);
    return DateFormat('MMMM d').format(date);
  }

  /// Builds a natural spoken reminder announcement localized to [language].
  String buildSpokenWish({
    required DateReminder reminder,
    required DateTime now,
    required AppLanguage language,
  }) {
    final int days = reminder.daysUntil(now);
    final int? years = reminder.turningYears(now);
    final String custom = reminder.customWish.trim();

    switch (language) {
      case AppLanguage.hindi:
        final String whenText = days == 0
            ? 'आज'
            : days == 1
                ? 'कल'
                : '$days दिन बाद';
        final String yearNote = years != null ? ' ($yearsवां वर्ष)' : '';
        final String base =
            'रिमाइंडर: $whenText ${reminder.title}$yearNote है।';
        return custom.isEmpty ? base : '$base $custom';

      case AppLanguage.gujarati:
        final String whenText = days == 0
            ? 'આજે'
            : days == 1
                ? 'આવતીકાલે'
                : '$days દિવસ પછી';
        final String yearNote = years != null ? ' ($yearsમું વર્ષ)' : '';
        final String base =
            'યાદ અપાવું છું: $whenText ${reminder.title}$yearNote છે.';
        return custom.isEmpty ? base : '$base $custom';

      case AppLanguage.spanish:
        final String whenText = days == 0
            ? 'Hoy es'
            : days == 1
                ? 'Mañana es'
                : 'En $days días es';
        final String base = 'Recordatorio: $whenText ${reminder.title}.';
        return custom.isEmpty ? base : '$base $custom';

      case AppLanguage.french:
        final String whenText = days == 0
            ? 'Aujourd’hui c’est'
            : days == 1
                ? 'Demain c’est'
                : 'Dans $days jours c’est';
        final String base = 'Rappel : $whenText ${reminder.title}.';
        return custom.isEmpty ? base : '$base $custom';

      case AppLanguage.german:
        final String whenText = days == 0
            ? 'Heute ist'
            : days == 1
                ? 'Morgen ist'
                : 'In $days Tagen ist';
        final String base = 'Erinnerung: $whenText ${reminder.title}.';
        return custom.isEmpty ? base : '$base $custom';

      case AppLanguage.arabic:
        final String whenText = days == 0
            ? 'اليوم'
            : days == 1
                ? 'غداً'
                : 'بعد $days أيام';
        final String base = 'تذكير: $whenText ${reminder.title}.';
        return custom.isEmpty ? base : '$base $custom';

      case AppLanguage.mandarin:
        final String whenText = days == 0
            ? '今天是'
            : days == 1
                ? '明天是'
                : '$days天后是';
        final String base = '温馨提醒：$whenText${reminder.title}。';
        return custom.isEmpty ? base : '$base $custom';

      case AppLanguage.japanese:
        final String whenText = days == 0
            ? '今日は'
            : days == 1
                ? '明日は'
                : 'あと$days日で';
        final String base = 'リマインダー：$whenText${reminder.title}です。';
        return custom.isEmpty ? base : '$base $custom';

      default:
        final String whenText = days == 0
            ? 'Today is'
            : days == 1
                ? 'Tomorrow is'
                : 'In $days days is';
        final String milestoneSuffix = years != null
            ? reminder.category == ReminderCategory.birthday
                ? ', turning $years'
                : ', celebrating $years years'
            : '';
        final String base =
            'Reminder: $whenText ${reminder.title}$milestoneSuffix.';
        return custom.isEmpty ? base : '$base $custom';
    }
  }
}