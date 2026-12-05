import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';

import 'helpers/test_storage_service.dart';

void main() {
  testWidgets(
    'TalkTimeApp renders full-face clock home screen and navigation buttons',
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

      expect(find.text('TalkTime'), findsOneWidget);
      expect(find.text('Speak Time Now'), findsOneWidget);
      expect(find.text('Watch Faces'), findsOneWidget);
      expect(find.text('Features'), findsOneWidget);
    },
  );
}