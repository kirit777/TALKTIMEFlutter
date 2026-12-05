import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/localization/app_language.dart';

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
  }) async {
    try {
      if (!enabled) {
        await _channel.invokeMethod<void>('stopBackgroundClock');
      } else {
        await _channel.invokeMethod<void>('startBackgroundClock', {
          'intervalMinutes': intervalMinutes,
          'languageCode': language.code,
          'ttsLocale': language.ttsLocale,
          'use24HourFormat': use24HourFormat,
          'includeDate': includeDate,
          'windowEnabled': windowEnabled,
          'windowStartMinutes': windowStartMinutes,
          'windowEndMinutes': windowEndMinutes,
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