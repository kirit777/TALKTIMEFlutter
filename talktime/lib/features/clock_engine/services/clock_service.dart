import 'package:intl/intl.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';

abstract class ClockService {
  DateTime now();

  ClockSnapshot buildSnapshot({
    required DateTime timestamp,
    required bool use24HourFormat,
    required bool showSeconds,
    required bool showDate,
    required String watchFaceName,
  });

  String buildSpokenTimePhrase({
    required DateTime timestamp,
    required bool use24HourFormat,
    required bool includeDate,
  });

  String formatUtcOffset(Duration offset);
}

class SystemClockService implements ClockService {
  const SystemClockService();

  @override
  DateTime now() => DateTime.now();

  @override
  ClockSnapshot buildSnapshot({
    required DateTime timestamp,
    required bool use24HourFormat,
    required bool showSeconds,
    required bool showDate,
    required String watchFaceName,
  }) {
    final String digitalMain = use24HourFormat
        ? DateFormat('HH:mm').format(timestamp)
        : DateFormat('h:mm').format(timestamp);
    final String secondsText = DateFormat(':ss').format(timestamp);
    final String periodLabel =
        use24HourFormat ? '24H' : DateFormat('a').format(timestamp);
    final String weekdayText = DateFormat('EEEE').format(timestamp);
    final String dateText = DateFormat('MMMM d, y').format(timestamp);

    final String tzAbbreviation = timestamp.timeZoneName;
    final String utcOffset = formatUtcOffset(timestamp.timeZoneOffset);
    final String timeZoneSummary = '$tzAbbreviation ($utcOffset)';

    final String spokenPhrase = buildSpokenTimePhrase(
      timestamp: timestamp,
      use24HourFormat: use24HourFormat,
      includeDate: showDate,
    );

    final String spokenClockTime = use24HourFormat
        ? DateFormat('HH:mm').format(timestamp)
        : DateFormat('h:mm a').format(timestamp);

    final String accessibleSummary = showDate
        ? 'Current time is $spokenClockTime, $weekdayText, $dateText. Watch face: $watchFaceName.'
        : 'Current time is $spokenClockTime. Watch face: $watchFaceName.';

    return ClockSnapshot(
      timestamp: timestamp,
      use24HourFormat: use24HourFormat,
      showSeconds: showSeconds,
      showDate: showDate,
      digitalMainText: digitalMain,
      secondsText: secondsText,
      periodLabel: periodLabel,
      weekdayText: weekdayText,
      dateText: dateText,
      timeZoneSummary: timeZoneSummary,
      spokenPhrase: spokenPhrase,
      accessibleSummary: accessibleSummary,
    );
  }

  @override
  String buildSpokenTimePhrase({
    required DateTime timestamp,
    required bool use24HourFormat,
    required bool includeDate,
  }) {
    final String greeting;
    if (timestamp.hour < 12) {
      greeting = 'Good morning.';
    } else if (timestamp.hour < 17) {
      greeting = 'Good afternoon.';
    } else {
      greeting = 'Good evening.';
    }

    final String formattedTime = use24HourFormat
        ? DateFormat('HH:mm').format(timestamp)
        : DateFormat('h:mm a').format(timestamp);

    if (includeDate) {
      final String formattedDate = DateFormat('EEEE, MMMM d').format(timestamp);
      return '$greeting The time is $formattedTime. Today is $formattedDate.';
    }
    return '$greeting The time is $formattedTime.';
  }

  @override
  String formatUtcOffset(Duration offset) {
    final String sign = offset.isNegative ? '-' : '+';
    final Duration absOffset = offset.abs();
    final String hours = absOffset.inHours.toString().padLeft(2, '0');
    final String minutes =
        (absOffset.inMinutes.remainder(60)).toString().padLeft(2, '0');
    return 'UTC$sign$hours:$minutes';
  }
}