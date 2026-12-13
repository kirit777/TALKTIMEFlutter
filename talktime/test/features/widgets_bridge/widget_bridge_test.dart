import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';
import 'package:talktime/features/watch_faces/widgets/live_watch_face_view.dart';
import 'package:talktime/features/widgets_bridge/domain/widget_config.dart';
import 'package:talktime/features/widgets_bridge/presentation/providers/widget_provider.dart';
import 'package:talktime/features/widgets_bridge/services/widget_service.dart';

import '../../helpers/test_storage_service.dart';

class _RecordingWidgetService implements WidgetService {
  final List<WidgetSyncPayload> syncedPayloads = [];
  final StreamController<Uri?> _clickController =
      StreamController<Uri?>.broadcast();
  bool pinRequested = false;
  bool worldClockPinRequested = false;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> syncPayload(WidgetSyncPayload payload) async {
    syncedPayloads.add(payload);
  }

  @override
  Future<bool> isPinWidgetSupported() async => true;

  @override
  Future<void> requestPinLargeWidget() async {
    pinRequested = true;
  }

  @override
  Future<void> requestPinWorldClockWidget() async {
    worldClockPinRequested = true;
  }

  @override
  Future<Uri?> getInitialWidgetLaunchUri() async => null;

  @override
  Stream<Uri?> get widgetClicks => _clickController.stream;

  void emitClick(Uri uri) {
    _clickController.add(uri);
  }

  void dispose() {
    _clickController.close();
  }
}

void main() {
  group('WidgetConfigNotifier & WidgetService Synchronization', () {
    test(
      'Syncs selected analog/digital face, World Clock cities, and transparent background to widgets',
      () async {
        final TestStorageService storage = TestStorageService();
        final _RecordingWidgetService widgetService =
            _RecordingWidgetService();
        addTearDown(widgetService.dispose);

        final ProviderContainer container = ProviderContainer(
          overrides: [
            storageServiceProvider.overrideWithValue(storage),
            widgetServiceProvider.overrideWithValue(widgetService),
          ],
        );
        addTearDown(container.dispose);

        container.read(widgetAutoSyncCoordinatorProvider);
        container.read(widgetConfigProvider);
        await Future<void>.delayed(Duration.zero);

        expect(widgetService.syncedPayloads, isNotEmpty);
        expect(
          widgetService.syncedPayloads.last.watchFaceId,
          'classic_dress',
        );
        expect(widgetService.syncedPayloads.last.isAnalog, isTrue);
        expect(widgetService.syncedPayloads.last.transparentBackground, isTrue);
        expect(
          widgetService.syncedPayloads.last.worldClockCitiesJson,
          contains('New Delhi'),
        );

        await container
            .read(homeDashboardProvider.notifier)
            .selectWatchFace(
              WatchFaceDescriptor.fromStorageValue('cyber_circuit_hud'),
            );
        await Future<void>.delayed(Duration.zero);

        expect(
          widgetService.syncedPayloads.last.watchFaceId,
          'cyber_circuit_hud',
        );
        expect(widgetService.syncedPayloads.last.isAnalog, isFalse);

        await container
            .read(widgetConfigProvider.notifier)
            .setTransparentBackground(false);
        expect(
          storage.getBool(StorageKeys.widgetTransparentBackground),
          isFalse,
        );
        expect(widgetService.syncedPayloads.last.transparentBackground, isFalse);
      },
    );

    testWidgets(
      'Tapping talktime://speak-time widget deep link speaks current time immediately',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final TestStorageService storage = TestStorageService();
        final RecordingTtsService tts = RecordingTtsService();
        final _RecordingWidgetService widgetService =
            _RecordingWidgetService();
        addTearDown(widgetService.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              storageServiceProvider.overrideWithValue(storage),
              ttsServiceProvider.overrideWithValue(tts),
              widgetServiceProvider.overrideWithValue(widgetService),
            ],
            child: const TalkTimeApp(),
          ),
        );
        await tester.pump();

        widgetService.emitClick(Uri.parse('talktime://speak-time'));
        await tester.pump();

        expect(tts.immediateRequests, hasLength(1));
        expect(tts.immediateRequests.first.text, contains('The time is'));
      },
    );

    testWidgets(
      'Widgets screen renders selected face previews and World Clock Large Widget preview',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final TestStorageService storage = TestStorageService();
        final RecordingTtsService tts = RecordingTtsService();
        final _RecordingWidgetService widgetService =
            _RecordingWidgetService();
        addTearDown(widgetService.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              storageServiceProvider.overrideWithValue(storage),
              ttsServiceProvider.overrideWithValue(tts),
              widgetServiceProvider.overrideWithValue(widgetService),
            ],
            child: const TalkTimeApp(),
          ),
        );
        await tester.pump();

        await tester.tap(find.byKey(const Key('open_features_hub_button')));
        await tester.pumpAndSettle();

        final Finder widgetsCard = find.byKey(const Key('open_widgets_card'));
        await tester.scrollUntilVisible(
          widgetsCard,
          120.0,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(widgetsCard);
        await tester.pumpAndSettle();

        await tester.tap(widgetsCard);
        await tester.pumpAndSettle();

        expect(find.text('Home Screen Widgets'), findsOneWidget);
        expect(find.byType(LiveWatchFaceView), findsAtLeastNWidgets(2));

        await tester.tap(find.byKey(const Key('small_widget_preview_card')));
        await tester.pump();

        expect(tts.immediateRequests, hasLength(1));
      },
    );
  });
}