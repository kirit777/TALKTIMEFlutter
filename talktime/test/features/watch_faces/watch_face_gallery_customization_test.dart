import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_customization.dart';
import 'package:talktime/features/watch_faces/presentation/providers/watch_face_customization_provider.dart';

import '../../helpers/test_storage_service.dart';

void main() {
  group('Watch Face Customization & Favorites Persistence', () {
    test('Persists favorite faces, custom accent/dial colors & typography', () async {
      final TestStorageService storage = TestStorageService();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(storage),
        ],
      );
      addTearDown(container.dispose);

      final WatchFaceCustomizationNotifier notifier =
          container.read(watchFaceCustomizationProvider.notifier);

      await notifier.toggleFavorite('sakura_midnight_blossom');
      expect(
        container
            .read(watchFaceCustomizationProvider)
            .isFavorite('sakura_midnight_blossom'),
        isTrue,
      );

      await notifier.setCustomAccentColor(const Color(0xFFD4AF37));
      await notifier.setTypographyStyle(ClockTypographyStyle.serif);

      expect(
        storage.getInt(StorageKeys.customClockAccentColor),
        const Color(0xFFD4AF37).toARGB32(),
      );
      expect(storage.getString(StorageKeys.clockTypographyStyle), 'serif');
    });

    testWidgets(
      'Watch Face Gallery filters 40 faces, searches new Smartwatch Collection faces, and opens Customizer Studio',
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

        // Open Watch Faces gallery from Home
        await tester.tap(find.byKey(const Key('open_watch_faces_button')));
        await tester.pumpAndSettle();

        expect(find.text('Watch Faces (40)'), findsOneWidget);

        // Search for one of the new Smartwatch Collection faces
        await tester.enterText(
          find.byKey(const Key('watch_face_search_input')),
          'Sakura',
        );
        await tester.pumpAndSettle();

        expect(find.text('Sakura Midnight Blossom'), findsOneWidget);

        // Open Customize Style studio
        await tester.tap(find.byKey(const Key('open_customizer_studio_button')));
        await tester.pumpAndSettle();

        expect(find.text('Watch Face Studio'), findsOneWidget);
        expect(find.text('Classic Serif'), findsOneWidget);
      },
    );
  });
}