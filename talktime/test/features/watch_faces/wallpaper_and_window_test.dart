import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/watch_faces/presentation/providers/wallpaper_provider.dart';
import 'package:talktime/features/watch_faces/services/clock_wallpaper_service.dart';

import '../../helpers/test_storage_service.dart';

class _FakeWallpaperRepository implements WallpaperRepository {
  @override
  List<ClockWallpaperItem> curatedPresets() => const [
        ClockWallpaperItem(
          id: 'p1',
          title: 'Test Mountain',
          author: 'Tester',
          thumbnailUrl: '',
          fullImageUrl: '',
        ),
      ];

  @override
  Future<List<ClockWallpaperItem>> fetchFreeWallpapers({int page = 1}) async =>
      curatedPresets();
}

void main() {
  group('Custom Active Speaking Hours Range (8:00 AM to 9:00 PM)', () {
    test(
      'Skips announcements outside 8 AM - 9 PM and schedules next morning at 8:00 AM',
      () {
        const HomeDashboardState state = HomeDashboardState(
          talkingClockEnabled: true,
          intervalMinutes: 30,
          use24HourFormat: false,
          showSeconds: true,
          showDate: true,
          activeWatchFaceId: 'classic_dress',
          isSpeaking: false,
          lastSpokenPhrase: null,
          nextReminder: null,
          speakingWindowEnabled: true,
          speakingWindowStartMinutes: 8 * 60, // 8:00 AM
          speakingWindowEndMinutes: 21 * 60, // 9:00 PM
        );

        // At 9:10 PM (outside 8 AM - 9 PM), next valid announcement must be 8:00 AM tomorrow
        final DateTime nightTime = DateTime(2026, 12, 5, 21, 10);
        expect(state.isWithinSpeakingWindow(nightTime), isFalse);
        expect(
          state.computeNextAnnouncementTime(nightTime),
          DateTime(2026, 12, 6, 8, 0),
        );

        // At 10:12 AM (inside 8 AM - 9 PM), next announcement is 10:30 AM today
        final DateTime morningTime = DateTime(2026, 12, 5, 10, 12);
        expect(state.isWithinSpeakingWindow(morningTime), isTrue);
        expect(
          state.computeNextAnnouncementTime(morningTime),
          DateTime(2026, 12, 5, 10, 30),
        );
      },
    );

    test('Supports overnight active window ranges (e.g., 10:00 PM to 6:00 AM)', () {
      const HomeDashboardState overnightState = HomeDashboardState(
        talkingClockEnabled: true,
        intervalMinutes: 60,
        use24HourFormat: false,
        showSeconds: true,
        showDate: true,
        activeWatchFaceId: 'classic_dress',
        isSpeaking: false,
        lastSpokenPhrase: null,
        nextReminder: null,
        speakingWindowEnabled: true,
        speakingWindowStartMinutes: 22 * 60, // 10:00 PM
        speakingWindowEndMinutes: 6 * 60, // 6:00 AM
      );

      expect(
        overnightState.isWithinSpeakingWindow(DateTime(2026, 12, 5, 23, 30)),
        isTrue,
      );
      expect(
        overnightState.isWithinSpeakingWindow(DateTime(2026, 12, 5, 14, 0)),
        isFalse,
      );
    });
  });

  group('Full-Screen Clock Long-Press Slider & Wallpaper Toggle', () {
    testWidgets(
      'Long-pressing home clock opens Watch Face Slider overlay and updates face',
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
              wallpaperRepositoryProvider
                  .overrideWithValue(_FakeWallpaperRepository()),
            ],
            child: const TalkTimeApp(),
          ),
        );
        await tester.pump();

        expect(find.byKey(const Key('watch_face_slider_overlay')), findsNothing);

        // Long-press center of full-screen clock
        await tester.longPress(find.byKey(const Key('hero_clock_card')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('watch_face_slider_overlay')),
          findsOneWidget,
        );

        // Tap 'Roman Heritage' inside the horizontal slider strip
        await tester.tap(find.text('Roman Heritage'));
        await tester.pump();

        expect(
          storage.getString(StorageKeys.activeWatchFaceId),
          'roman_heritage',
        );

        // Tap Done to close slider
        await tester.tap(find.byKey(const Key('slider_done_button')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('watch_face_slider_overlay')), findsNothing);
      },
    );
  });
}