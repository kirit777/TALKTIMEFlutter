import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/services/storage_service.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/scheduler/presentation/providers/scheduler_provider.dart';
import 'package:talktime/features/scheduler/services/announcement_scheduler_service.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_customization.dart';
import 'package:talktime/features/watch_faces/presentation/providers/watch_face_customization_provider.dart';
import 'package:talktime/features/widgets_bridge/domain/widget_config.dart';
import 'package:talktime/features/widgets_bridge/services/watch_face_snapshot_exporter.dart';
import 'package:talktime/features/widgets_bridge/services/widget_service.dart';

final watchFaceSnapshotExporterProvider =
    Provider<WatchFaceSnapshotExporter>((ref) {
  return const WatchFaceSnapshotExporter();
});

class WidgetConfigNotifier extends Notifier<WidgetConfigState> {
  StorageService get _storage => ref.read(storageServiceProvider);
  WidgetService get _widgetService => ref.read(widgetServiceProvider);
  WatchFaceSnapshotExporter get _snapshotExporter =>
      ref.read(watchFaceSnapshotExporterProvider);

  @override
  WidgetConfigState build() {
    final bool showDate = _storage.getBool(
      StorageKeys.widgetShowDate,
      defaultValue: true,
    );
    final bool tapSpeaks = _storage.getBool(
      StorageKeys.widgetTapSpeaksImmediately,
      defaultValue: true,
    );
    final bool darkSurface = _storage.getBool(
      StorageKeys.widgetDarkTheme,
      defaultValue: true,
    );
    final bool transparentBg = _storage.getBool(
      StorageKeys.widgetTransparentBackground,
      defaultValue: true,
    );

    Future.microtask(() async {
      await _widgetService.initialize();
      final bool supported = await _widgetService.isPinWidgetSupported();
      if (ref.mounted) {
        state = state.copyWith(isPinSupported: supported);
      }
      await syncNow();
    });

    return WidgetConfigState(
      showDate: showDate,
      tapSpeaksImmediately: tapSpeaks,
      darkSurface: darkSurface,
      transparentBackground: transparentBg,
      isPinSupported: false,
      lastSyncedAt: null,
    );
  }

  String _colorToHex(Color color) {
    final int argb = color.toARGB32();
    final String rgbHex =
        (argb & 0x00FFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();
    return '#$rgbHex';
  }

  Future<void> setShowDate(bool value) async {
    state = state.copyWith(showDate: value);
    await _storage.setBool(StorageKeys.widgetShowDate, value);
    await syncNow();
  }

  Future<void> setTapSpeaksImmediately(bool value) async {
    state = state.copyWith(tapSpeaksImmediately: value);
    await _storage.setBool(StorageKeys.widgetTapSpeaksImmediately, value);
    await syncNow();
  }

  Future<void> setDarkSurface(bool value) async {
    state = state.copyWith(darkSurface: value);
    await _storage.setBool(StorageKeys.widgetDarkTheme, value);
    await syncNow();
  }

  Future<void> setTransparentBackground(bool value) async {
    state = state.copyWith(transparentBackground: value);
    await _storage.setBool(StorageKeys.widgetTransparentBackground, value);
    await syncNow();
  }

  Future<void> requestPinWidget() async {
    await _widgetService.requestPinLargeWidget();
  }

  Future<void> syncNow() async {
    final HomeDashboardState dashboard = ref.read(homeDashboardProvider);
    final WatchFaceCustomization customization =
        ref.read(watchFaceCustomizationProvider);
    final AppLanguage language = ref.read(localeProvider);
    final AppLocalizations l10n = AppLocalizations(language);
    final DateTime now = DateTime.now();

    final ScheduledAnnouncementMatch? nextMatch =
        ref.read(schedulerProvider.notifier).computeNextMatch(now);

    final String nextAnnouncementText;
    if (!dashboard.talkingClockEnabled || nextMatch == null) {
      nextAnnouncementText = l10n.text('announcements_paused');
    } else {
      final String formattedNext = dashboard.use24HourFormat
          ? DateFormat('HH:mm').format(nextMatch.fireTime)
          : DateFormat('h:mm a').format(nextMatch.fireTime);
      nextAnnouncementText = l10n.nextAnnouncementLabel(formattedNext);
    }

    final Color accentColor =
        customization.customAccentColor ?? const Color(0xFF38BDF8);
    final Color dialColor =
        customization.customDialColor ?? const Color(0xFF111827);

    final String? renderedPngPath =
        await _snapshotExporter.exportFaceTemplatePng(
      face: dashboard.activeWatchFace,
      customization: customization,
      use24HourFormat: dashboard.use24HourFormat,
      showDate: state.showDate,
      darkTheme: state.darkSurface,
    );

    final WidgetSyncPayload payload = WidgetSyncPayload(
      watchFaceId: dashboard.activeWatchFace.id,
      watchFaceName: dashboard.activeWatchFace.name,
      isAnalog: dashboard.activeWatchFace.isAnalog,
      accentColorHex: _colorToHex(accentColor),
      dialColorHex: _colorToHex(dialColor),
      use24HourFormat: dashboard.use24HourFormat,
      showDate: state.showDate,
      darkSurface: state.darkSurface,
      transparentBackground: state.transparentBackground,
      talkingClockEnabled: dashboard.talkingClockEnabled,
      nextAnnouncementText: nextAnnouncementText,
      dateFormattedText: DateFormat('EEE, MMM d').format(now),
      tapSpeaksImmediately: state.tapSpeaksImmediately,
      speakButtonLabel: l10n.text('speak_time_now'),
      languageCode: language.code,
      ttsLocale: language.ttsLocale,
      renderedFacePngPath: renderedPngPath ?? '',
    );

    await _widgetService.syncPayload(payload);
    if (ref.mounted) {
      state = state.copyWith(lastSyncedAt: now);
    }
  }
}

final widgetConfigProvider =
    NotifierProvider<WidgetConfigNotifier, WidgetConfigState>(
  WidgetConfigNotifier.new,
);

class WidgetAutoSyncCoordinator extends Notifier<void> {
  @override
  void build() {
    ref.listen<String>(
      homeDashboardProvider.select((s) => s.activeWatchFaceId),
      (_, _) => ref.read(widgetConfigProvider.notifier).syncNow(),
    );
    ref.listen<bool>(
      homeDashboardProvider.select((s) => s.use24HourFormat),
      (_, _) => ref.read(widgetConfigProvider.notifier).syncNow(),
    );
    ref.listen<bool>(
      homeDashboardProvider.select((s) => s.talkingClockEnabled),
      (_, _) => ref.read(widgetConfigProvider.notifier).syncNow(),
    );
    ref.listen<bool>(
      homeDashboardProvider.select((s) => s.showDate),
      (_, _) => ref.read(widgetConfigProvider.notifier).syncNow(),
    );
    ref.listen<AppLanguage>(
      localeProvider,
      (_, _) => ref.read(widgetConfigProvider.notifier).syncNow(),
    );
    ref.listen<WatchFaceCustomization>(
      watchFaceCustomizationProvider,
      (_, _) => ref.read(widgetConfigProvider.notifier).syncNow(),
    );
  }
}

final widgetAutoSyncCoordinatorProvider =
    NotifierProvider<WidgetAutoSyncCoordinator, void>(
  WidgetAutoSyncCoordinator.new,
);