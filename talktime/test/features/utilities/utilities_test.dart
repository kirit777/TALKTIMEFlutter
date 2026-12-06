import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';
import 'package:talktime/features/utilities/domain/world_clock_city.dart';
import 'package:talktime/features/utilities/presentation/providers/utilities_provider.dart';

import '../../helpers/test_storage_service.dart';

void main() {
  group('WorldClockCity, Stopwatch & CountdownTimer Logic', () {
    test('Calculates exact UTC+5:30 New Delhi vs UTC-5 New York wall-clock time', () {
      // 12:00 UTC on Dec 6, 2026
      final DateTime sampleUtc = DateTime.utc(2026, 12, 6, 12, 0);
      final WorldClockCity delhi = WorldClockCity.catalog.firstWhere(
        (c) => c.id == 'new_delhi',
      );
      final WorldClockCity newYork = WorldClockCity.catalog.firstWhere(
        (c) => c.id == 'new_york',
      );

      final DateTime delhiTime = delhi.currentTimeInCity(sampleUtc);
      expect(delhiTime.hour, 17);
      expect(delhiTime.minute, 30);

      final DateTime nyTime = newYork.currentTimeInCity(sampleUtc);
      expect(nyTime.hour, 7);
      expect(nyTime.minute, 0);

      final String spoken = delhi.buildSpokenCityTime(
        referenceLocalNow: sampleUtc,
        use24HourFormat: false,
        language: AppLanguage.english,
      );
      expect(spoken, 'In New Delhi, the time is 5:30 PM.');
    });

    test('Stopwatch records lap splits and enqueues spoken lap cues', () async {
      final TestStorageService storage = TestStorageService();
      final RecordingTtsService tts = RecordingTtsService();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(storage),
          ttsServiceProvider.overrideWithValue(tts),
        ],
      );
      addTearDown(container.dispose);

      final StopwatchNotifier sw = container.read(stopwatchProvider.notifier);
      sw.start();
      await sw.recordLap();
      sw.pause();

      expect(container.read(stopwatchProvider).laps, hasLength(1));
      expect(tts.queuedRequests, hasLength(1));
      expect(tts.queuedRequests.first.text, contains('Lap 1:'));

      sw.reset();
      expect(container.read(stopwatchProvider).laps, isEmpty);
    });

    test('CountdownTimer updates preset duration and label cleanly', () {
      final TestStorageService storage = TestStorageService();
      final RecordingTtsService tts = RecordingTtsService();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(storage),
          ttsServiceProvider.overrideWithValue(tts),
        ],
      );
      addTearDown(container.dispose);

      final CountdownTimerNotifier timer =
          container.read(countdownTimerProvider.notifier);
      timer.setLabel('Tea Timer');
      timer.setDuration(const Duration(minutes: 3));

      final CountdownTimerState state = container.read(countdownTimerProvider);
      expect(state.label, 'Tea Timer');
      expect(state.formattedRemaining, '03:00');
      expect(state.progress, 1.0);
    });
  });

  group('UtilitiesScreen Tabbed UI Flow', () {
    testWidgets(
      'Navigates to World Clock, Stopwatch, and Timer tabs and speaks city time',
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

        // Open Features Hub -> Utilities
        await tester.tap(find.byKey(const Key('open_features_hub_button')));
        await tester.pumpAndSettle();

        final Finder utilitiesTile =
            find.text('World Clock, Stopwatch & Timer');
        await tester.scrollUntilVisible(
          utilitiesTile,
          120.0,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(utilitiesTile);
        await tester.pumpAndSettle();

        await tester.tap(utilitiesTile);
        await tester.pumpAndSettle();

        // Tab 1: World Clock
        expect(find.text('New Delhi'), findsOneWidget);
        await tester.tap(find.byKey(const Key('speak_city_new_delhi')));
        await tester.pump();
        expect(tts.immediateRequests.last.text, contains('New Delhi'));

        // Tab 2: Stopwatch
        await tester.tap(find.text('Stopwatch'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('stopwatch_readout_text')), findsOneWidget);

        // Tab 3: Timer
        await tester.tap(find.text('Timer'));
        await tester.pumpAndSettle();
        expect(find.text('05:00'), findsOneWidget);

        await tester.tap(find.byKey(const Key('timer_preset_10m')));
        await tester.pumpAndSettle();
        expect(find.text('10:00'), findsOneWidget);
      },
    );
  });
}