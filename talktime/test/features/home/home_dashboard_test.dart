import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';

import '../../helpers/test_storage_service.dart';

void main() {
  group('HomeDashboardState & Notifier', () {
    test('Computes exact next 15-minute boundary and midnight rollover', () {
      const HomeDashboardState state = HomeDashboardState(
        talkingClockEnabled: true,
        intervalMinutes: 15,
        use24HourFormat: false,
        showSeconds: true,
        showDate: true,
        activeWatchFaceId: 'classic_dress',
        isSpeaking: false,
        lastSpokenPhrase: null,
        nextReminder: null,
        speakingWindowEnabled: false,
      );

      final DateTime evening = DateTime(2026, 12, 4, 18, 45, 22);
      expect(
        state.computeNextAnnouncementTime(evening),
        DateTime(2026, 12, 4, 19, 0),
      );

      final DateTime lateNight = DateTime(2026, 12, 4, 23, 52, 0);
      expect(
        state.computeNextAnnouncementTime(lateNight),
        DateTime(2026, 12, 5, 0, 0),
      );
    });

    test('Returns null next announcement when talking clock is disabled', () {
      const HomeDashboardState disabledState = HomeDashboardState(
        talkingClockEnabled: false,
        intervalMinutes: 15,
        use24HourFormat: false,
        showSeconds: true,
        showDate: true,
        activeWatchFaceId: 'classic_dress',
        isSpeaking: false,
        lastSpokenPhrase: null,
        nextReminder: null,
        speakingWindowEnabled: false,
      );

      expect(
        disabledState.computeNextAnnouncementTime(DateTime(2026, 12, 4, 10, 0)),
        isNull,
      );
    });

    test('speakCurrentTime invokes TtsService and resets isSpeaking', () async {
      final TestStorageService storage = TestStorageService();
      final RecordingTtsService tts = RecordingTtsService();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(storage),
          ttsServiceProvider.overrideWithValue(tts),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(homeDashboardProvider.notifier)
          .speakCurrentTime(DateTime(2026, 12, 4, 9, 30));

      expect(tts.spokenPhrases, hasLength(1));
      expect(
        tts.spokenPhrases.first,
        'Good morning. The time is 9:30 AM. Today is Friday, December 4.',
      );
      expect(container.read(homeDashboardProvider).isSpeaking, isFalse);
    });
  });

  group('Full-Screen Clock Interaction & Features Hub Navigation', () {
    testWidgets('Tapping full-screen clock speaks current time', (tester) async {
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

      await tester.tap(find.byKey(const Key('hero_clock_card')));
      await tester.pump();

      expect(tts.spokenPhrases, hasLength(1));
      expect(tts.spokenPhrases.first, contains('The time is'));
    });

    testWidgets(
      'Features icon button opens Features Hub with Talking Clock controls',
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

        await tester.tap(find.byKey(const Key('open_features_hub_button')));
        await tester.pumpAndSettle();

        expect(find.text('Features & Tools'), findsOneWidget);
        expect(find.text('Talking Clock Active'), findsOneWidget);
      },
    );
  });
}