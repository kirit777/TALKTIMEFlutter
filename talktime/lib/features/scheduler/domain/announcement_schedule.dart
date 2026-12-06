import 'package:flutter/material.dart';

class AnnouncementSchedule {
  const AnnouncementSchedule({
    required this.id,
    required this.name,
    required this.enabled,
    required this.intervalMinutes,
    required this.startMinutes,
    required this.endMinutes,
    required this.weekdays,
    this.includeGreeting = true,
    this.includeAmPm = true,
    this.includeDate = true,
    this.playChime = false,
    this.customMessage = '',
  });

  final String id;
  final String name;
  final bool enabled;
  final int intervalMinutes;
  final int startMinutes;
  final int endMinutes;

  /// ISO weekday integers: 1 (Monday) through 7 (Sunday).
  final Set<int> weekdays;
  final bool includeGreeting;
  final bool includeAmPm;
  final bool includeDate;
  final bool playChime;
  final String customMessage;

  static const Set<int> allWeekdays = {1, 2, 3, 4, 5, 6, 7};

  TimeOfDay get startTimeOfDay => TimeOfDay(
        hour: startMinutes ~/ 60,
        minute: startMinutes % 60,
      );

  TimeOfDay get endTimeOfDay => TimeOfDay(
        hour: endMinutes ~/ 60,
        minute: endMinutes % 60,
      );

  bool isActiveAt(DateTime timestamp) {
    if (!enabled || intervalMinutes <= 0 || weekdays.isEmpty) {
      return false;
    }
    if (!weekdays.contains(timestamp.weekday)) {
      return false;
    }
    final int currentMin = timestamp.hour * 60 + timestamp.minute;
    if (startMinutes == endMinutes) {
      return true;
    }
    if (startMinutes < endMinutes) {
      return currentMin >= startMinutes && currentMin <= endMinutes;
    }
    // Overnight schedule wrap (e.g., 22:00 to 06:00)
    return currentMin >= startMinutes || currentMin <= endMinutes;
  }

  bool matchesIntervalBoundary(DateTime timestamp) {
    if (!isActiveAt(timestamp)) return false;
    final int minutesSinceMidnight = timestamp.hour * 60 + timestamp.minute;
    return minutesSinceMidnight % intervalMinutes == 0;
  }

  AnnouncementSchedule copyWith({
    String? id,
    String? name,
    bool? enabled,
    int? intervalMinutes,
    int? startMinutes,
    int? endMinutes,
    Set<int>? weekdays,
    bool? includeGreeting,
    bool? includeAmPm,
    bool? includeDate,
    bool? playChime,
    String? customMessage,
  }) {
    return AnnouncementSchedule(
      id: id ?? this.id,
      name: name ?? this.name,
      enabled: enabled ?? this.enabled,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      weekdays: weekdays ?? this.weekdays,
      includeGreeting: includeGreeting ?? this.includeGreeting,
      includeAmPm: includeAmPm ?? this.includeAmPm,
      includeDate: includeDate ?? this.includeDate,
      playChime: playChime ?? this.playChime,
      customMessage: customMessage ?? this.customMessage,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'enabled': enabled,
      'intervalMinutes': intervalMinutes,
      'startMinutes': startMinutes,
      'endMinutes': endMinutes,
      'weekdays': weekdays.toList()..sort(),
      'includeGreeting': includeGreeting,
      'includeAmPm': includeAmPm,
      'includeDate': includeDate,
      'playChime': playChime,
      'customMessage': customMessage,
    };
  }

  factory AnnouncementSchedule.fromMap(Map<dynamic, dynamic> map) {
    final dynamic rawDays = map['weekdays'];
    final Set<int> parsedDays = rawDays is List
        ? rawDays.map((e) => (e as num).toInt()).toSet()
        : allWeekdays;

    return AnnouncementSchedule(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? 'Schedule').toString(),
      enabled: (map['enabled'] as bool?) ?? true,
      intervalMinutes: ((map['intervalMinutes'] as num?)?.toInt() ?? 15)
          .clamp(1, 720),
      startMinutes: ((map['startMinutes'] as num?)?.toInt() ?? 7 * 60)
          .clamp(0, 1439),
      endMinutes:
          ((map['endMinutes'] as num?)?.toInt() ?? 21 * 60).clamp(0, 1439),
      weekdays: parsedDays.isEmpty ? allWeekdays : parsedDays,
      includeGreeting: (map['includeGreeting'] as bool?) ?? true,
      includeAmPm: (map['includeAmPm'] as bool?) ?? true,
      includeDate: (map['includeDate'] as bool?) ?? true,
      playChime: (map['playChime'] as bool?) ?? false,
      customMessage: (map['customMessage'] ?? '').toString(),
    );
  }

  static List<AnnouncementSchedule> defaultProfiles() {
    return const [
      AnnouncementSchedule(
        id: 'profile_morning',
        name: 'Morning Profile',
        enabled: true,
        intervalMinutes: 15,
        startMinutes: 7 * 60, // 7:00 AM
        endMinutes: 12 * 60, // 12:00 PM
        weekdays: allWeekdays,
        includeGreeting: true,
        includeAmPm: true,
        includeDate: true,
        playChime: false,
      ),
      AnnouncementSchedule(
        id: 'profile_afternoon',
        name: 'Afternoon Profile',
        enabled: true,
        intervalMinutes: 30,
        startMinutes: 12 * 60 + 1, // 12:01 PM
        endMinutes: 18 * 60, // 6:00 PM
        weekdays: allWeekdays,
        includeGreeting: false,
        includeAmPm: true,
        includeDate: false,
        playChime: false,
      ),
      AnnouncementSchedule(
        id: 'profile_evening',
        name: 'Evening Profile',
        enabled: true,
        intervalMinutes: 60,
        startMinutes: 18 * 60 + 1, // 6:01 PM
        endMinutes: 22 * 60, // 10:00 PM
        weekdays: allWeekdays,
        includeGreeting: true,
        includeAmPm: true,
        includeDate: false,
        playChime: true,
      ),
    ];
  }
}

class QuietHoursConfig {
  const QuietHoursConfig({
    required this.enabled,
    required this.startMinutes,
    required this.endMinutes,
  });

  final bool enabled;
  final int startMinutes;
  final int endMinutes;

  TimeOfDay get startTimeOfDay => TimeOfDay(
        hour: startMinutes ~/ 60,
        minute: startMinutes % 60,
      );

  TimeOfDay get endTimeOfDay => TimeOfDay(
        hour: endMinutes ~/ 60,
        minute: endMinutes % 60,
      );

  bool isQuietAt(DateTime timestamp) {
    if (!enabled) return false;
    final int currentMin = timestamp.hour * 60 + timestamp.minute;
    if (startMinutes == endMinutes) return false;
    if (startMinutes < endMinutes) {
      return currentMin >= startMinutes && currentMin < endMinutes;
    }
    // Overnight quiet hours (e.g., 10:00 PM = 1320 to 7:00 AM = 420)
    return currentMin >= startMinutes || currentMin < endMinutes;
  }

  QuietHoursConfig copyWith({
    bool? enabled,
    int? startMinutes,
    int? endMinutes,
  }) {
    return QuietHoursConfig(
      enabled: enabled ?? this.enabled,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
    );
  }
}

enum AnnouncementSourceType {
  manual('Manual'),
  scheduled('Scheduled'),
  dailyBriefing('Daily Briefing'),
  preview('Preview');

  const AnnouncementSourceType(this.label);
  final String label;

  static AnnouncementSourceType fromStorage(String value) {
    for (final AnnouncementSourceType type in AnnouncementSourceType.values) {
      if (type.name == value || type.label == value) {
        return type;
      }
    }
    return AnnouncementSourceType.scheduled;
  }
}

class AnnouncementHistoryEntry {
  const AnnouncementHistoryEntry({
    required this.id,
    required this.timestamp,
    required this.sourceType,
    required this.spokenText,
    required this.languageCode,
    this.scheduleName,
  });

  final String id;
  final DateTime timestamp;
  final AnnouncementSourceType sourceType;
  final String spokenText;
  final String languageCode;
  final String? scheduleName;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestampMs': timestamp.millisecondsSinceEpoch,
      'sourceType': sourceType.name,
      'spokenText': spokenText,
      'languageCode': languageCode,
      'scheduleName': scheduleName ?? '',
    };
  }

  factory AnnouncementHistoryEntry.fromMap(Map<dynamic, dynamic> map) {
    final String rawSchedule = (map['scheduleName'] ?? '').toString();
    return AnnouncementHistoryEntry(
      id: (map['id'] ?? '').toString(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        (map['timestampMs'] as num?)?.toInt() ?? 0,
      ),
      sourceType: AnnouncementSourceType.fromStorage(
        (map['sourceType'] ?? '').toString(),
      ),
      spokenText: (map['spokenText'] ?? '').toString(),
      languageCode: (map['languageCode'] ?? 'en').toString(),
      scheduleName: rawSchedule.isEmpty ? null : rawSchedule,
    );
  }
}