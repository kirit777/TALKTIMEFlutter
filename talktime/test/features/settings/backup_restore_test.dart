import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/reminders/domain/date_reminder.dart';
import 'package:talktime/features/reminders/presentation/providers/reminders_provider.dart';
import 'package:talktime/features/settings/presentation/providers/backup_restore_provider.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';

import '../../helpers/test_storage_service.dart';

void main() {
  group('BackupRestoreService & BackupRestoreNotifier', () {
    test(
      'Exports complete preferences + Hive boxes to JSON, restores after wipe, and resets to defaults',
      () async {
        final TestStorageService storage = TestStorageService();
        final RecordingTtsService tts = RecordingTtsService();
        final ProviderContainer container = ProviderContainer(
          overrides: [
            storageServiceProvider.overrideWithValue(storage),
            ttsServiceProvider.overrideWithValue(tts),
          ],
        );
        addTearDown(container.dispose);

        // 1. Customize watch face, 24h format, and add a Birthday reminder
        await container
            .read(homeDashboardProvider.notifier)
            .selectWatchFace(
              WatchFaceDescriptor.fromStorageValue('obsidian_gold_chrono'),
            );
        await container
            .read(homeDashboardProvider.notifier)
            .toggle24HourFormat(true);
        await container.read(remindersProvider.notifier).addReminder(
              title: 'Dad Birthday',
              relationship: 'Family',
              category: ReminderCategory.birthday,
              month: 8,
              day: 14,
              startYear: 1965,
              notifyDaysBefore: {0, 1},
              reminderHour: 9,
              reminderMinute: 0,
              speakAloudEnabled: true,
            );

        // 2. Generate JSON backup
        final String exportedJson = container
            .read(backupRestoreProvider.notifier)
            .generateCurrentJson();
        expect(exportedJson, contains('obsidian_gold_chrono'));
        expect(exportedJson, contains('Dad Birthday'));

        // 3. Reset all settings to factory defaults
        await container
            .read(backupRestoreProvider.notifier)
            .resetAllDefaults();
        expect(
          container.read(homeDashboardProvider).activeWatchFaceId,
          'classic_dress',
        );
        expect(container.read(homeDashboardProvider).use24HourFormat, isFalse);
        expect(container.read(remindersProvider), isEmpty);

        // 4. Restore from exported JSON -> customized face & reminder return
        final bool restored = await container
            .read(backupRestoreProvider.notifier)
            .restoreFromJsonString(exportedJson);
        expect(restored, isTrue);
        expect(
          container.read(homeDashboardProvider).activeWatchFaceId,
          'obsidian_gold_chrono',
        );
        expect(container.read(homeDashboardProvider).use24HourFormat, isTrue);
        expect(container.read(remindersProvider), hasLength(1));
        expect(container.read(remindersProvider).first.title, 'Dad Birthday');
      },
    );

    test('Rejects malformed or non-TalkTime JSON safely', () async {
      final TestStorageService storage = TestStorageService();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(storage),
        ],
      );
      addTearDown(container.dispose);

      final bool result = await container
          .read(backupRestoreProvider.notifier)
          .restoreFromJsonString('{"appName":"OtherApp"}');
      expect(result, isFalse);
      expect(container.read(backupRestoreProvider).isError, isTrue);
    });

    testWidgets(
      'Settings screen opens Backup & Restore modal and saves/restores snapshot',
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

        // Open Settings via top-right Liquid Glass button
        await tester.tap(find.byKey(const Key('home_settings_button')));
        await tester.pumpAndSettle();

        final Finder backupBtn =
            find.byKey(const Key('open_backup_restore_button'));
        await tester.scrollUntilVisible(
          backupBtn,
          120.0,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(backupBtn);
        await tester.pumpAndSettle();

        await tester.tap(backupBtn);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('backup_json_text_field')), findsOneWidget);

        await tester.tap(find.byKey(const Key('save_local_snapshot_button')));
        await tester.pumpAndSettle();

        expect(
          storage.getString(StorageKeys.lastLocalBackupJson),
          contains('TalkTime'),
        );
        expect(
          find.byKey(const Key('restore_local_snapshot_button')),
          findsOneWidget,
        );
      },
    );
  });
}