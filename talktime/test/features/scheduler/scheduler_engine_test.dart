import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/features/scheduler/domain/announcement_schedule.dart';
import 'package:talktime/features/scheduler/services/announcement_scheduler_service.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';

import '../../helpers/test_storage_service.dart';

void main() {
  group('AnnouncementSchedulerService (Profiles, Weekdays & Quiet Hours)', () {
    const AnnouncementSchedulerService service = AnnouncementSchedulerService();

    test('Matches Morning vs Afternoon profiles and skips Quiet Hours', () {
      final List<AnnouncementSchedule> profiles =
          AnnouncementSchedule.defaultProfiles();
      const QuietHoursConfig quietHours = QuietHoursConfig(
        enabled: true,
        startMinutes: 22 * 60, // 10:00 PM
        endMinutes: 7 * 60, // 7:00 AM
      );

      // 8:15 AM -> matches Morning Profile (every 15 min)
      final DateTime morning815 = DateTime(2026, 12, 7, 8, 15);
      final AnnouncementSchedule? m1 = service.findMatchingSchedule(
        timestamp: morning815,
        schedules: profiles,
        quietHours: quietHours,
      );
      expect(m1?.id, 'profile_morning');

      // 2:15 PM -> does NOT match Afternoon Profile (every 30 min)
      expect(
        service.findMatchingSchedule(
          timestamp: DateTime(2026, 12, 7, 14, 15),
          schedules: profiles,
          quietHours: quietHours,
        ),
        isNull,
      );

      // 2:30 PM -> matches Afternoon Profile
      expect(
        service
            .findMatchingSchedule(
              timestamp: DateTime(2026, 12, 7, 14, 30),
              schedules: profiles,
              quietHours: quietHours,
            )
            ?.id,
        'profile_afternoon',
      );

      // 11:00 PM -> suppressed by overnight Quiet Hours, next match is 7:00 AM next day
      final ScheduledAnnouncementMatch? nextAfterQuiet =
          service.computeNextAnnouncement(
        from: DateTime(2026, 12, 7, 23, 0),
        schedules: profiles,
        quietHours: quietHours,
        masterEnabled: true,
      );
      expect(nextAfterQuiet?.fireTime, DateTime(2026, 12, 8, 7, 0));
      expect(nextAfterQuiet?.schedule.id, 'profile_morning');
    });

    test('Respects specific weekday masks (Mon–Fri only)', () {
      final List<AnnouncementSchedule> weekdayOnly = [
        const AnnouncementSchedule(
          id: 'workdays',
          name: 'Workdays',
          enabled: true,
          intervalMinutes: 60,
          startMinutes: 9 * 60,
          endMinutes: 17 * 60,
          weekdays: {
            DateTime.monday,
            DateTime.tuesday,
            DateTime.wednesday,
            DateTime.thursday,
            DateTime.friday,
          },
        ),
      ];
      const QuietHoursConfig noQuiet = QuietHoursConfig(
        enabled: false,
        startMinutes: 22 * 60,
        endMinutes: 7 * 60,
      );

      // Saturday Dec 5, 2026 at 10:00 AM -> skips weekend and picks Monday Dec 7 at 9:00 AM
      final ScheduledAnnouncementMatch? next = service.computeNextAnnouncement(
        from: DateTime(2026, 12, 5, 10, 0),
        schedules: weekdayOnly,
        quietHours: noQuiet,
        masterEnabled: true,
      );
      expect(next?.fireTime, DateTime(2026, 12, 7, 9, 0));
    });

    test('Builds custom schedule announcement with optional note and toggles', () {
      const AnnouncementSchedule schedule = AnnouncementSchedule(
        id: 'custom',
        name: 'Focus',
        enabled: true,
        intervalMinutes: 30,
        startMinutes: 9 * 60,
        endMinutes: 12 * 60,
        weekdays: AnnouncementSchedule.allWeekdays,
        includeGreeting: false,
        includeAmPm: true,
        includeDate: false,
        customMessage: 'Drink water.',
      );

      final String phrase = service.buildPhraseForSchedule(
        timestamp: DateTime(2026, 12, 7, 10, 30),
        schedule: schedule,
        language: AppLanguage.english,
        use24HourFormat: false,
      );
      expect(phrase, 'It is 10:30 AM. Drink water.');
    });
  });

  group('SchedulerNotifier & UI Integration', () {
    testWidgets(
      'Opens Announcement Schedule and Announcement History from Features Hub',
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

        // Speak time once to create a history entry
        await tester.tap(find.byKey(const Key('speak_time_now_button')));
        await tester.pump();

        // Open Features Hub -> Announcement Schedule
        await tester.tap(find.byKey(const Key('open_features_hub_button')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('open_scheduler_card')));
        await tester.pumpAndSettle();

        expect(find.text('Quiet Hours'), findsOneWidget);
        expect(find.text('Morning Profile'), findsOneWidget);
        expect(find.text('Afternoon Profile'), findsOneWidget);

        // Open History via AppBar icon
        await tester.tap(find.byIcon(Icons.history_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Announcement History'), findsOneWidget);
        expect(find.textContaining('Manual'), findsOneWidget);
      },
    );
  });
}