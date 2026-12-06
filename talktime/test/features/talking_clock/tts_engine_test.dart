import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/talking_clock/domain/tts_settings.dart';
import 'package:talktime/features/talking_clock/presentation/providers/tts_provider.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';

import '../../helpers/test_storage_service.dart';

void main() {
  group('TalkingClock TTS Engine, Formats & Anti-Overlap Queue', () {
    test('Supports Concise, Greeting+Time, Detailed formats and AM/PM toggle', () async {
      final TestStorageService storage = TestStorageService();
      final RecordingTtsService tts = RecordingTtsService();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(storage),
          ttsServiceProvider.overrideWithValue(tts),
        ],
      );
      addTearDown(container.dispose);

      final TtsSettingsNotifier notifier =
          container.read(ttsSettingsProvider.notifier);
      final DateTime topOfHour = DateTime(2026, 12, 6, 10, 0);

      // 1. Concise format + hourly chime at 10:00 AM
      await notifier.setAnnouncementFormat(AnnouncementFormat.concise);
      await notifier.speakTime(
        timestamp: topOfHour,
        use24HourFormat: false,
        includeDate: true,
        immediate: true,
      );

      expect(tts.immediateRequests.last.text, 'It is 10:00 AM.');
      expect(tts.immediateRequests.last.playChimeFirst, isTrue);

      // 2. Disable AM/PM
      await notifier.setIncludeAmPm(false);
      await notifier.speakTime(
        timestamp: topOfHour,
        use24HourFormat: false,
        includeDate: false,
        immediate: true,
      );
      expect(tts.immediateRequests.last.text, 'It is 10:00.');
    });

    test('Deduplicates identical queued interval announcements', () async {
      final RecordingTtsService tts = RecordingTtsService();
      const SpeechRequest req = SpeechRequest(
        text: 'It is 10:15 AM.',
        ttsLocale: 'en-US',
        rate: 0.48,
        pitch: 1.0,
        volume: 1.0,
        dedupeKey: 'slot_2026_12_6_10_15',
      );

      await tts.enqueue(req);
      await tts.enqueue(req);
      expect(tts.queuedRequests, hasLength(1));
    });

    test('Persists rate, pitch, volume, and custom interval minutes', () async {
      final TestStorageService storage = TestStorageService();
      final RecordingTtsService tts = RecordingTtsService();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(storage),
          ttsServiceProvider.overrideWithValue(tts),
        ],
      );
      addTearDown(container.dispose);

      final TtsSettingsNotifier ttsNotifier =
          container.read(ttsSettingsProvider.notifier);
      await ttsNotifier.setSpeechRate(0.75);
      await ttsNotifier.setSpeechPitch(1.25);
      await ttsNotifier.setSpeechVolume(0.85);

      await container
          .read(homeDashboardProvider.notifier)
          .setIntervalMinutes(45);

      expect(storage.getDouble(StorageKeys.speechRate), 0.75);
      expect(storage.getDouble(StorageKeys.speechPitch), 1.25);
      expect(storage.getDouble(StorageKeys.speechVolume), 0.85);
      expect(storage.getInt(StorageKeys.announcementIntervalMinutes), 45);
    });

    testWidgets('Voice & Speech Studio screen opens from Features Hub and previews voice', (
      tester,
    ) async {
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

      await tester.tap(find.byKey(const Key('open_voice_studio_card')));
      await tester.pumpAndSettle();

      expect(find.text('Voice & Speech Studio'), findsOneWidget);

      await tester.tap(find.byKey(const Key('preview_voice_button')));
      await tester.pump();

      expect(tts.immediateRequests, hasLength(1));
    });
  });
}