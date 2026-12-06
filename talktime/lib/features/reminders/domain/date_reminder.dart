import 'package:flutter/material.dart';

enum ReminderCategory {
  birthday('Birthday', Icons.cake_rounded),
  anniversary('Anniversary', Icons.favorite_rounded),
  milestone('Milestone', Icons.star_rounded),
  importantDate('Important Date', Icons.event_rounded);

  const ReminderCategory(this.label, this.icon);
  final String label;
  final IconData icon;

  static ReminderCategory fromStorage(String value) {
    for (final ReminderCategory cat in ReminderCategory.values) {
      if (cat.name == value || cat.label == value) {
        return cat;
      }
    }
    return ReminderCategory.birthday;
  }
}

class DateReminder {
  const DateReminder({
    required this.id,
    required this.title,
    required this.relationship,
    required this.category,
    required this.month,
    required this.day,
    this.startYear,
    this.notifyDaysBefore = const {0, 1},
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.speakAloudEnabled = true,
    this.customWish = '',
    this.enabled = true,
  });

  final String id;
  final String title;
  final String relationship;
  final ReminderCategory category;
  final int month;
  final int day;
  final int? startYear;

  /// Advance alert offsets in days: `0` = on the day, `1` = 1 day before, `7` = 7 days before.
  final Set<int> notifyDaysBefore;
  final int reminderHour;
  final int reminderMinute;
  final bool speakAloudEnabled;
  final String customWish;
  final bool enabled;

  bool get isLeapDay => month == 2 && day == 29;

  TimeOfDay get reminderTimeOfDay => TimeOfDay(
        hour: reminderHour.clamp(0, 23),
        minute: reminderMinute.clamp(0, 59),
      );

  static bool isLeapYear(int year) {
    return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
  }

  /// Resolves the exact calendar date in [year], safely mapping Feb 29
  /// to Feb 28 in non-leap years.
  DateTime occurrenceInYear(int year) {
    final int safeMonth = month.clamp(1, 12);
    if (safeMonth == 2 && day == 29) {
      return isLeapYear(year) ? DateTime(year, 2, 29) : DateTime(year, 2, 28);
    }
    final int maxDaysInMonth = DateTime(year, safeMonth + 1, 0).day;
    final int safeDay = day.clamp(1, maxDaysInMonth);
    return DateTime(year, safeMonth, safeDay);
  }

  /// Returns the next upcoming occurrence date on or after [fromDate]'s calendar day.
  DateTime nextOccurrence(DateTime fromDate) {
    final DateTime todayMidnight =
        DateTime(fromDate.year, fromDate.month, fromDate.day);
    final DateTime thisYearDate = occurrenceInYear(fromDate.year);
    if (!thisYearDate.isBefore(todayMidnight)) {
      return thisYearDate;
    }
    return occurrenceInYear(fromDate.year + 1);
  }

  /// Integer number of days remaining until the next occurrence (`0` = today).
  int daysUntil(DateTime fromDate) {
    final DateTime todayMidnight =
        DateTime(fromDate.year, fromDate.month, fromDate.day);
    final DateTime target = nextOccurrence(fromDate);
    return target.difference(todayMidnight).inDays;
  }

  /// Turning age or anniversary year count at the next occurrence, if [startYear] is set.
  int? turningYears(DateTime fromDate) {
    if (startYear == null) return null;
    final int diff = nextOccurrence(fromDate).year - startYear!;
    return diff > 0 ? diff : null;
  }

  DateReminder copyWith({
    String? id,
    String? title,
    String? relationship,
    ReminderCategory? category,
    int? month,
    int? day,
    int? startYear,
    bool clearStartYear = false,
    Set<int>? notifyDaysBefore,
    int? reminderHour,
    int? reminderMinute,
    bool? speakAloudEnabled,
    String? customWish,
    bool? enabled,
  }) {
    return DateReminder(
      id: id ?? this.id,
      title: title ?? this.title,
      relationship: relationship ?? this.relationship,
      category: category ?? this.category,
      month: month ?? this.month,
      day: day ?? this.day,
      startYear: clearStartYear ? null : (startYear ?? this.startYear),
      notifyDaysBefore: notifyDaysBefore ?? this.notifyDaysBefore,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      speakAloudEnabled: speakAloudEnabled ?? this.speakAloudEnabled,
      customWish: customWish ?? this.customWish,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toMap() {
    final DateTime now = DateTime.now();
    return {
      'id': id,
      'title': title,
      'relationship': relationship,
      'category': category.name,
      'month': month,
      'day': day,
      'startYear': startYear,
      'notifyDaysBefore': notifyDaysBefore.toList()..sort(),
      'reminderHour': reminderHour,
      'reminderMinute': reminderMinute,
      'speakAloudEnabled': speakAloudEnabled,
      'customWish': customWish,
      'enabled': enabled,
      // Compatibility summary fields
      'dateLabel': '$month/$day',
      'daysRemaining': daysUntil(now),
    };
  }

  factory DateReminder.fromMap(Map<dynamic, dynamic> map) {
    final dynamic rawOffsets = map['notifyDaysBefore'];
    final Set<int> offsets = rawOffsets is List
        ? rawOffsets.map((e) => (e as num).toInt()).toSet()
        : {0, 1};

    return DateReminder(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? 'Reminder').toString(),
      relationship: (map['relationship'] ?? 'Family').toString(),
      category: ReminderCategory.fromStorage(
        (map['category'] ?? 'birthday').toString(),
      ),
      month: ((map['month'] as num?)?.toInt() ?? 1).clamp(1, 12),
      day: ((map['day'] as num?)?.toInt() ?? 1).clamp(1, 31),
      startYear: (map['startYear'] as num?)?.toInt(),
      notifyDaysBefore: offsets.isEmpty ? {0} : offsets,
      reminderHour: ((map['reminderHour'] as num?)?.toInt() ?? 9).clamp(0, 23),
      reminderMinute:
          ((map['reminderMinute'] as num?)?.toInt() ?? 0).clamp(0, 59),
      speakAloudEnabled: (map['speakAloudEnabled'] as bool?) ?? true,
      customWish: (map['customWish'] ?? '').toString(),
      enabled: (map['enabled'] as bool?) ?? true,
    );
  }

  static const List<String> relationshipPresets = [
    'Family',
    'Spouse',
    'Friend',
    'Colleague',
    'Other',
  ];
}