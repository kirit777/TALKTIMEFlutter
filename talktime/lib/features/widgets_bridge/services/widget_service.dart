import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:talktime/features/widgets_bridge/domain/widget_config.dart';

abstract class WidgetService {
  Future<void> initialize();
  Future<void> syncPayload(WidgetSyncPayload payload);
  Future<bool> isPinWidgetSupported();
  Future<void> requestPinLargeWidget();
  Future<void> requestPinWorldClockWidget();
  Future<Uri?> getInitialWidgetLaunchUri();
  Stream<Uri?> get widgetClicks;
}

class HomeWidgetBridgeService implements WidgetService {
  static const String iosAppGroupId = 'group.com.talktime.talktime';
  static const MethodChannel _nativeChannel = MethodChannel(
    'com.talktime.talktime/background_clock',
  );
  static const List<String> _androidProviders = [
    'TalkTimeSmallWidgetProvider',
    'TalkTimeMediumWidgetProvider',
    'TalkTimeLargeWidgetProvider',
    'TalkTimeWorldClockWidgetProvider',
  ];

  @override
  Future<void> initialize() async {
    try {
      await HomeWidget.setAppGroupId(iosAppGroupId);
    } on MissingPluginException {
      // Safe no-op in headless widget tests.
    } on PlatformException catch (e) {
      debugPrint('HomeWidget initialize error: ${e.message}');
    }
  }

  @override
  Future<void> syncPayload(WidgetSyncPayload payload) async {
    try {
      await HomeWidget.saveWidgetData<String>(
        'active_watch_face_id',
        payload.watchFaceId,
      );
      await HomeWidget.saveWidgetData<String>(
        'active_watch_face_name',
        payload.watchFaceName,
      );
      await HomeWidget.saveWidgetData<bool>(
        'is_analog_face',
        payload.isAnalog,
      );
      await HomeWidget.saveWidgetData<String>(
        'accent_color_hex',
        payload.accentColorHex,
      );
      await HomeWidget.saveWidgetData<String>(
        'dial_color_hex',
        payload.dialColorHex,
      );
      await HomeWidget.saveWidgetData<bool>(
        'use_24_hour',
        payload.use24HourFormat,
      );
      await HomeWidget.saveWidgetData<bool>(
        'show_date',
        payload.showDate,
      );
      await HomeWidget.saveWidgetData<bool>(
        'dark_surface',
        payload.darkSurface,
      );
      await HomeWidget.saveWidgetData<bool>(
        'transparent_background',
        payload.transparentBackground,
      );
      await HomeWidget.saveWidgetData<bool>(
        'talking_clock_enabled',
        payload.talkingClockEnabled,
      );
      await HomeWidget.saveWidgetData<String>(
        'next_announcement_text',
        payload.nextAnnouncementText,
      );
      await HomeWidget.saveWidgetData<String>(
        'date_formatted_text',
        payload.dateFormattedText,
      );
      await HomeWidget.saveWidgetData<bool>(
        'tap_speaks_immediately',
        payload.tapSpeaksImmediately,
      );
      await HomeWidget.saveWidgetData<String>(
        'speak_button_label',
        payload.speakButtonLabel,
      );
      await HomeWidget.saveWidgetData<String>(
        'language_code',
        payload.languageCode,
      );
      await HomeWidget.saveWidgetData<String>(
        'tts_locale',
        payload.ttsLocale,
      );
      await HomeWidget.saveWidgetData<String>(
        'widget_face_png_path',
        payload.renderedFacePngPath,
      );
      await HomeWidget.saveWidgetData<String>(
        'widget_face_backdrop_png_path',
        payload.renderedBackdropPngPath,
      );
      await HomeWidget.saveWidgetData<int>(
        'widget_face_minute_key',
        payload.renderedMinuteKey,
      );
      await HomeWidget.saveWidgetData<String>(
        'world_clock_cities_json',
        payload.worldClockCitiesJson,
      );
      await HomeWidget.saveWidgetData<bool>(
        'app_is_dark_theme',
        payload.appIsDarkTheme,
      );

      for (final String provider in _androidProviders) {
        await HomeWidget.updateWidget(
          name: provider,
          androidName: provider,
          iOSName: 'TalkTimeWidget',
        );
      }

      await _nativeChannel.invokeMethod<void>('updateWidgetsNow');
    } on MissingPluginException {
      // Safe no-op in tests.
    } on PlatformException catch (e) {
      debugPrint('HomeWidget syncPayload error: ${e.message}');
    }
  }

  @override
  Future<bool> isPinWidgetSupported() async {
    try {
      return (await HomeWidget.isRequestPinWidgetSupported()) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> requestPinLargeWidget() async {
    try {
      await HomeWidget.requestPinWidget(
        name: 'TalkTimeLargeWidgetProvider',
        androidName: 'TalkTimeLargeWidgetProvider',
      );
    } on MissingPluginException {
      // Safe no-op on unsupported OS / tests.
    } on PlatformException {
      // Ignore if launcher blocks pinning.
    }
  }

  @override
  Future<void> requestPinWorldClockWidget() async {
    try {
      await HomeWidget.requestPinWidget(
        name: 'TalkTimeWorldClockWidgetProvider',
        androidName: 'TalkTimeWorldClockWidgetProvider',
      );
    } on MissingPluginException {
      // Safe no-op on unsupported OS / tests.
    } on PlatformException {
      // Ignore if launcher blocks pinning.
    }
  }

  @override
  Future<Uri?> getInitialWidgetLaunchUri() async {
    try {
      return await HomeWidget.initiallyLaunchedFromHomeWidget();
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Stream<Uri?> get widgetClicks {
    try {
      return HomeWidget.widgetClicked;
    } on MissingPluginException {
      return const Stream<Uri?>.empty();
    }
  }
}

final widgetServiceProvider = Provider<WidgetService>((ref) {
  return HomeWidgetBridgeService();
});