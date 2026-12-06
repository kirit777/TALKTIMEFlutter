import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/clock_engine/services/clock_service.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';

import '../../helpers/test_storage_service.dart';

void main() {
  group('SystemClockService & ClockSnapshot', () {
    const SystemClockService service = SystemClockService();

    test('Formats 12-hour and 24-hour snapshots accurately', () {
      final DateTime sample = DateTime(2026, 12, 4, 21, 15, 42);

      final ClockSnapshot twelveHour = service.buildSnapshot(
        timestamp: sample,
        use24HourFormat: false,
        showSeconds: true,
        showDate: true,
        watchFaceName: 'Classic Dress',
      );
      expect(twelveHour.digitalMainText, '9:15');
      expect(twelveHour.secondsText, ':42');
      expect(twelveHour.periodLabel, 'PM');

      final ClockSnapshot twentyFourHour = service.buildSnapshot(
        timestamp: sample,
        use24HourFormat: true,
        showSeconds: false,
        showDate: false,
        watchFaceName: 'Precision Chronometer',
      );
      expect(twentyFourHour.digitalMainText, '21:15');
      expect(twentyFourHour.periodLabel, '24H');
    });

    test('Computes exact radian hand angles at cardinal clock positions', () {
      final ClockSnapshot threeOClock = service.buildSnapshot(
        timestamp: DateTime(2026, 12, 4, 3, 0, 0),
        use24HourFormat: false,
        showSeconds: true,
        showDate: true,
        watchFaceName: 'Classic Dress',
      );

      expect(threeOClock.hourHandAngle, closeTo(0.0, 0.0001));
      expect(threeOClock.minuteHandAngle, closeTo(-math.pi / 2.0, 0.0001));
      expect(threeOClock.secondHandAngle, closeTo(-math.pi / 2.0, 0.0001));
    });
  });

  group('20 Watch Faces & Persistence', () {
    test('Contains 10 unique Analog and 10 unique Digital watch faces', () {
      final List<WatchFaceDescriptor> all = WatchFaceDescriptor.allFaces;
      expect(all, hasLength(20));
      expect(all.where((f) => f.isAnalog), hasLength(10));
      expect(all.where((f) => !f.isAnalog), hasLength(10));
      expect(all.map((f) => f.id).toSet(), hasLength(20));
    });

    testWidgets(
      'Cycling watch face on HomeScreen switches to Bauhaus Modern and persists',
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

        expect(find.text('Classic Dress'), findsOneWidget);

        await tester.tap(find.text('Classic Dress'));
        await tester.pump();

        expect(find.text('Bauhaus Modern'), findsOneWidget);
        expect(
          storage.getString(StorageKeys.activeWatchFaceId),
          'bauhaus_modern',
        );
      },
    );
  });
}