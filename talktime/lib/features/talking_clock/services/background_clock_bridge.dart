import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/features/scheduler/domain/announcement_schedule.dart';

abstract class BackgroundClockService {
  Future<void> syncSchedule({
    required bool enabled,
    required int intervalMinutes,
    required AppLanguage language,
    required bool use24HourFormat,
    required bool includeDate,
    required bool windowEnabled,
    required int windowStartMinutes,
    required int windowEndMinutes,
    List<AnnouncementSchedule> schedules = const [],
    QuietHoursConfig? quietHours,
    DateTime? nextTriggerTime,
  });

  Future<void> requestUnrestrictedBattery();
}

class NativeBackgroundClockBridge implements BackgroundClockService {
  static const MethodChannel _channel = MethodChannel(
    'com.talktime.talktime/background_clock',
  );

  @override
  Future<void> syncSchedule({
    required bool enabled,
    required int intervalMinutes,
    required AppLanguage language,
    required bool use24HourFormat,
    required bool includeDate,
    required bool windowEnabled,
    required int windowStartMinutes,
    required int windowEndMinutes,
    List<AnnouncementSchedule> schedules = const [],
    QuietHoursConfig? quietHours,
    DateTime? nextTriggerTime,
  }) async {
    try {
      if (!enabled) {
        await _channel.invokeMethod<void>('stopBackgroundClock');
      } else {
        final String schedulesJson = jsonEncode(
          schedules.map((s) => s.toMap()).toList(),
        );
        await _channel.invokeMethod<void>('startBackgroundClock', {
          'intervalMinutes': intervalMinutes,
          'languageCode': language.code,
          'ttsLocale': language.ttsLocale,
          'use24HourFormat': use24HourFormat,
          'includeDate': includeDate,
          'windowEnabled': windowEnabled,
          'windowStartMinutes': windowStartMinutes,
          'windowEndMinutes': windowEndMinutes,
          'schedulesJson': schedulesJson,
          'quietHoursEnabled': quietHours?.enabled ?? false,
          'quietStartMinutes': quietHours?.startMinutes ?? (22 * 60),
          'quietEndMinutes': quietHours?.endMinutes ?? (7 * 60),
          'nextTriggerEpochMs': nextTriggerTime?.millisecondsSinceEpoch ?? 0,
        });
      }
    } on MissingPluginException {
      // Safe no-op on unsupported platforms or unit tests.
    } on PlatformException catch (e) {
      debugPrint('BackgroundClockBridge error: ${e.message}');
    }
  }

  @override
  Future<void> requestUnrestrictedBattery() async {
    try {
      await _channel.invokeMethod<void>('requestBatteryOptimizationExemption');
    } on MissingPluginException {
      // Safe no-op in tests.
    } on PlatformException {
      // Ignore if vendor handles battery settings separately.
    }
  }
}

final backgroundClockServiceProvider = Provider<BackgroundClockService>((ref) {
  return NativeBackgroundClockBridge();
});