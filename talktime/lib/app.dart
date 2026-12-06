import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/providers/theme_provider.dart';
import 'package:talktime/core/router/app_router.dart';
import 'package:talktime/core/theme/app_theme.dart';
import 'package:talktime/features/talking_clock/presentation/providers/tts_provider.dart';

class TalkTimeApp extends ConsumerWidget {
  const TalkTimeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final AppLanguage language = ref.watch(localeProvider);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final GoRouter router = ref.watch(appRouterProvider);

    // Keep foreground automatic interval announcements active while app is open
    ref.watch(autoAnnouncementCoordinatorProvider);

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