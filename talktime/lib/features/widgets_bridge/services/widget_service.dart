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
  Future<Uri?> getInitialWidgetLaunchUri();
  Stream<Uri?> get widgetClicks;
}

class HomeWidgetBridgeService implements WidgetService {
  static const String iosAppGroupId = 'group.com.talktime.talktime';
  static const List<String> _androidProviders = [
    'TalkTimeSmallWidgetProvider',
    'TalkTimeMediumWidgetProvider',
    'TalkTimeLargeWidgetProvider',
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
      final Map<String, Object> entries = payload.toStorageMap();
      for (final MapEntry<String, Object> entry in entries.entries) {
        await HomeWidget.saveWidgetData<Object>(entry.key, entry.value);
      }

      for (final String provider in _androidProviders) {
        await HomeWidget.updateWidget(
          name: provider,
          androidName: provider,
          iOSName: 'TalkTimeWidget',
        );
      }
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