import 'dart:math' as math;

class ClockSnapshot {
  const ClockSnapshot({
    required this.timestamp,
    required this.use24HourFormat,
    required this.showSeconds,
    required this.showDate,
    required this.digitalMainText,
    required this.secondsText,
    required this.periodLabel,
    required this.weekdayText,
    required this.dateText,
    required this.timeZoneSummary,
    required this.spokenPhrase,
    required this.accessibleSummary,
  });

  final DateTime timestamp;
  final bool use24HourFormat;
  final bool showSeconds;
  final bool showDate;
  final String digitalMainText;
  final String secondsText;
  final String periodLabel;
  final String weekdayText;
  final String dateText;
  final String timeZoneSummary;
  final String spokenPhrase;
  final String accessibleSummary;

  /// Angle in radians clockwise from 12 o'clock (-pi/2 in standard canvas space).
  double get hourHandAngle {
    final double fractionalHour =
        (timestamp.hour % 12) + (timestamp.minute / 60.0) + (timestamp.second / 3600.0);
    return (fractionalHour / 12.0) * 2.0 * math.pi - (math.pi / 2.0);
  }

  /// Angle in radians clockwise from 12 o'clock.
  double get minuteHandAngle {
    final double fractionalMinute = timestamp.minute + (timestamp.second / 60.0);
    return (fractionalMinute / 60.0) * 2.0 * math.pi - (math.pi / 2.0);
  }

  /// Angle in radians clockwise from 12 o'clock.
  double get secondHandAngle {
    return (timestamp.second / 60.0) * 2.0 * math.pi - (math.pi / 2.0);
  }
}