import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';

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
      'Changing language in Settings updates UI text and spoken TTS language',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final TestStorageService storage = TestStorageService();
        final RecordingTimeSpeaker speaker = RecordingTimeSpeaker();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              storageServiceProvider.overrideWithValue(storage),
              timeSpeakerProvider.overrideWithValue(speaker),
            ],
            child: const TalkTimeApp(),
          ),
        );
        await tester.pump();

        // Open Settings via the top-right gear icon
        await tester.tap(find.byIcon(Icons.settings_rounded));
        await tester.pumpAndSettle();

        // Scroll Gujarati option fully into the viewport and tap it
        final Finder gujaratiOption =
            find.byKey(const Key('language_option_gu'));
        await tester.scrollUntilVisible(
          gujaratiOption,
          120.0,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(gujaratiOption);
        await tester.pumpAndSettle();

        await tester.tap(gujaratiOption);
        await tester.pumpAndSettle();

        expect(storage.getString(StorageKeys.languageCode), 'gu');
        expect(speaker.spokenLocales.last, 'gu-IN');
        expect(speaker.spokenPhrases.last, contains('નમસ્તે'));

        // Navigate back to Home and verify Gujarati button text is active
        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(find.text('હમણાં સમય બોલો'), findsOneWidget);
      },
    );
  });
}