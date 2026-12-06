import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';

import 'helpers/test_storage_service.dart';

void main() {
  testWidgets(
    'TalkTimeApp renders full-screen clock with Liquid Glass icon controls in Portrait and Landscape',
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

      expect(find.byKey(const Key('hero_clock_card')), findsOneWidget);
      expect(find.byKey(const Key('home_theme_toggle_button')), findsOneWidget);
      expect(find.byKey(const Key('home_wallpaper_button')), findsOneWidget);
      expect(find.byKey(const Key('home_settings_button')), findsOneWidget);
      expect(find.byKey(const Key('open_watch_faces_button')), findsOneWidget);
      expect(find.byKey(const Key('open_features_hub_button')), findsOneWidget);

      // Verify Landscape / Horizontal layout renders cleanly with zero overflows
      tester.view.physicalSize = const Size(915, 412);
      await tester.pump();

      expect(find.byKey(const Key('hero_clock_card')), findsOneWidget);
      expect(find.byKey(const Key('open_watch_faces_button')), findsOneWidget);
      expect(find.byKey(const Key('open_features_hub_button')), findsOneWidget);
    },
  );
}