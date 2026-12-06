import 'dart:convert';

class TalkTimeBackupPayload {
  const TalkTimeBackupPayload({
    required this.schemaVersion,
    required this.appName,
    required this.exportedAtIso,
    required this.preferences,
    required this.schedules,
    required this.reminders,
    required this.worldClockCities,
    required this.history,
  });

  static const int currentSchemaVersion = 1;
  static const String expectedAppName = 'TalkTime';

  final int schemaVersion;
  final String appName;
  final String exportedAtIso;
  final Map<String, dynamic> preferences;
  final Map<String, dynamic> schedules;
  final Map<String, dynamic> reminders;
  final Map<String, dynamic> worldClockCities;
  final Map<String, dynamic> history;

  Map<String, dynamic> toJsonMap() {
    return {
      'schemaVersion': schemaVersion,
      'appName': appName,
      'exportedAt': exportedAtIso,
      'preferences': preferences,
      'boxes': {
        'schedules': schedules,
        'reminders': reminders,
        'worldClock': worldClockCities,
        'history': history,
      },
    };
  }

  String toPrettyJson() {
    return const JsonEncoder.withIndent('  ').convert(toJsonMap());
  }

  static TalkTimeBackupPayload? tryParse(String rawJson) {
    try {
      final dynamic decoded = jsonDecode(rawJson.trim());
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['appName'] != expectedAppName) return null;

      final dynamic rawPrefs = decoded['preferences'];
      final Map<String, dynamic> prefsMap = rawPrefs is Map
          ? Map<String, dynamic>.from(rawPrefs)
          : <String, dynamic>{};

      final dynamic rawBoxes = decoded['boxes'];
      final Map<String, dynamic> boxesMap = rawBoxes is Map
          ? Map<String, dynamic>.from(rawBoxes)
          : <String, dynamic>{};

      Map<String, dynamic> extractBox(String key) {
        final dynamic section = boxesMap[key];
        return section is Map
            ? Map<String, dynamic>.from(section)
            : <String, dynamic>{};
      }

      return TalkTimeBackupPayload(
        schemaVersion:
            (decoded['schemaVersion'] as num?)?.toInt() ?? currentSchemaVersion,
        appName: expectedAppName,
        exportedAtIso: (decoded['exportedAt'] ?? '').toString(),
        preferences: prefsMap,
        schedules: extractBox('schedules'),
        reminders: extractBox('reminders'),
        worldClockCities: extractBox('worldClock'),
        history: extractBox('history'),
      );
    } catch (_) {
      return null;
    }
  }
}