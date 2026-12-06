import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/providers/theme_provider.dart';
import 'package:talktime/core/router/app_router.dart';
import 'package:talktime/core/theme/app_theme.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/reminders/presentation/providers/reminders_provider.dart';
import 'package:talktime/features/talking_clock/presentation/providers/tts_provider.dart';
import 'package:talktime/features/widgets_bridge/presentation/providers/widget_provider.dart';
import 'package:talktime/features/widgets_bridge/services/widget_service.dart';

class TalkTimeApp extends ConsumerStatefulWidget {
  const TalkTimeApp({super.key});

  @override
  ConsumerState<TalkTimeApp> createState() => _TalkTimeAppState();
}

class _TalkTimeAppState extends ConsumerState<TalkTimeApp> {
  StreamSubscription<Uri?>? _widgetClickSubscription;

  @override
  void initState() {
    super.initState();
    Future.microtask(_bindWidgetLaunchActions);
  }

  Future<void> _bindWidgetLaunchActions() async {
    final WidgetService widgetService = ref.read(widgetServiceProvider);
    final Uri? initialUri = await widgetService.getInitialWidgetLaunchUri();
    if (initialUri != null && mounted) {
      _handleWidgetUri(initialUri);
    }
    _widgetClickSubscription = widgetService.widgetClicks.listen((Uri? uri) {
      if (uri != null && mounted) {
        _handleWidgetUri(uri);
      }
    });
  }

  void _handleWidgetUri(Uri uri) {
    if (uri.host == 'speak-time' || uri.path.contains('speak-time')) {
      ref.read(homeDashboardProvider.notifier).speakCurrentTime();
    }
  }

  @override
  void dispose() {
    _widgetClickSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final AppLanguage language = ref.watch(localeProvider);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final GoRouter router = ref.watch(appRouterProvider);

    // Keep foreground auto-announcements, reminders & home screen widgets active
    ref.watch(autoAnnouncementCoordinatorProvider);
    ref.watch(reminderAutoAnnouncerProvider);
    ref.watch(widgetAutoSyncCoordinatorProvider);

    return MaterialApp.router(
      title: l10n.text('app_title'),
      debugShowCheckedModeBanner: false,
      themeMode: themeState.themeMode,
      theme: AppTheme.build(brightness: Brightness.light),
      darkTheme: AppTheme.build(brightness: Brightness.dark),
      routerConfig: router,
      builder: (context, child) {
        return Directionality(
          textDirection: language.textDirection,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}