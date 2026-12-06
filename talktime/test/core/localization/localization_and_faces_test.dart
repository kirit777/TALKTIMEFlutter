import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';

import '../../helpers/test_storage_service.dart';

void main() {
  group('14-Language Localization & Spoken Time Announcements', () {
    test('Supports all 14 languages with unique spoken phrases and RTL flags', () {
      expect(AppLanguage.values, hasLength(14));
      expect(AppLanguage.arabic.isRtl, isTrue);
      expect(AppLanguage.urdu.isRtl, isTrue);
      expect(AppLanguage.gujarati.isRtl, isFalse);

      final DateTime sample = DateTime(2026, 12, 5, 19, 30);
      for (final AppLanguage lang in AppLanguage.values) {
        final AppLocalizations l10n = AppLocalizations(lang);
        final String spoken = l10n.buildSpokenTimeAnnouncement(
          timestamp: sample,
          use24HourFormat: false,
          includeDate: true,
        );
        expect(spoken, isNotEmpty);
        expect(l10n.text('speak_time_now'), isNotEmpty);
      }
    });

    testWidgets(
      'Tapping selected language in Settings opens picker modal and updates UI & TTS language',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final TestStorageService storage = TestStorageService();
        final RecordingTtsService tts = RecordingTtsService();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              storageServiceProvider.overrideWithValue(storage),
              ttsServiceProvider.overrideWithValue(tts),
            ],
            child: const TalkTimeApp(),
          ),
        );
        await tester.pump();

        // Open Settings via top-right Liquid Glass Settings icon
        await tester.tap(find.byKey(const Key('home_settings_button')));
        await tester.pumpAndSettle();

        // Tap the compact selected language selector card to open the picker
        await tester.tap(find.byKey(const Key('language_selector_tile')));
        await tester.pumpAndSettle();

        final Finder gujaratiOption =
            find.byKey(const Key('language_option_gu'));
        await tester.scrollUntilVisible(
          gujaratiOption,
          120.0,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(gujaratiOption);
        await tester.pumpAndSettle();

        await tester.tap(gujaratiOption);
        await tester.pumpAndSettle();

        expect(storage.getString(StorageKeys.languageCode), 'gu');
        expect(tts.spokenLocales.last, 'gu-IN');
        expect(tts.spokenPhrases.last, contains('નમસ્તે'));
        expect(find.text('ગુજરાતી'), findsOneWidget);
      },
    );
  });
}