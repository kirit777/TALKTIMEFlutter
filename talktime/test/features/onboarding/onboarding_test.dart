import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';

import '../../helpers/test_storage_service.dart';

void main() {
  group('First-Time User Intro & Persistence', () {
    testWidgets(
      'Shows 4-page Intro on first app launch, persists completion, and navigates to HomeScreen',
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
              onboardingForceShowInTestsProvider.overrideWithValue(false),
            ],
            child: const TalkTimeApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Page 1: Welcome to TalkTime
        expect(find.text('Welcome to TalkTime'), findsOneWidget);

        // Tap Sample Voice button
        await tester.tap(find.byKey(const Key('onboarding_sample_voice_button')));
        await tester.pump();
        expect(tts.spokenPhrases, hasLength(1));

        // Advance through pages 2 -> 3 -> 4 -> Get Started
        await tester.tap(find.byKey(const Key('onboarding_next_button')));
        await tester.pumpAndSettle();
        expect(find.text('40 Analog & Digital Watch Faces'), findsOneWidget);

        await tester.tap(find.byKey(const Key('onboarding_next_button')));
        await tester.pumpAndSettle();
        expect(find.text('Smart Schedules & Reminders'), findsOneWidget);

        await tester.tap(find.byKey(const Key('onboarding_next_button')));
        await tester.pumpAndSettle();
        expect(find.text('Home Screen Widgets & Voice Control'), findsOneWidget);

        // Tap Get Started -> marks onboarding completed & navigates to Home
        await tester.tap(find.byKey(const Key('onboarding_next_button')));
        await tester.pumpAndSettle();

        expect(storage.getBool(StorageKeys.hasSeenOnboarding), isTrue);
        expect(find.byKey(const Key('hero_clock_card')), findsOneWidget);
      },
    );

    testWidgets(
      'Renders Intro cleanly in Landscape orientation and supports Skip button',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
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
              onboardingForceShowInTestsProvider.overrideWithValue(false),
            ],
            child: const TalkTimeApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Welcome to TalkTime'), findsOneWidget);

        await tester.tap(find.byKey(const Key('onboarding_skip_button')));
        await tester.pumpAndSettle();

        expect(storage.getBool(StorageKeys.hasSeenOnboarding), isTrue);
        expect(find.byKey(const Key('hero_clock_card')), findsOneWidget);
      },
    );
  });
}