import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/features/reminders/domain/date_reminder.dart';
import 'package:talktime/features/reminders/presentation/providers/reminders_provider.dart';
import 'package:talktime/features/reminders/services/reminder_service.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';

import '../../helpers/test_storage_service.dart';

void main() {
  group('DateReminder Domain & Leap-Year Feb 29 Resolution', () {
    test('Resolves Feb 29 to Feb 28 in non-leap years and Feb 29 in leap years', () {
      const DateReminder leapBirthday = DateReminder(
        id: 'leap_1',
        title: 'Aarav Birthday',
        relationship: 'Family',
        category: ReminderCategory.birthday,
        month: 2,
        day: 29,
        startYear: 2000,
      );

      // 2026 is NOT a leap year -> resolves to Feb 28, 2026
      expect(leapBirthday.occurrenceInYear(2026), DateTime(2026, 2, 28));
      // 2028 IS a leap year -> resolves to Feb 29, 2028
      expect(leapBirthday.occurrenceInYear(2028), DateTime(2028, 2, 29));

      // On Feb 28, 2026 -> 0 days remaining, turning 26
      final DateTime feb28_2026 = DateTime(2026, 2, 28, 8, 0);
      expect(leapBirthday.daysUntil(feb28_2026), 0);
      expect(leapBirthday.turningYears(feb28_2026), 26);
    });

    test('Matches advance alert offsets (7 days before, 1 day before, on the day)', () {
      const ReminderService service = ReminderService();
      const DateReminder anniversary = DateReminder(
        id: 'anniv_1',
        title: 'Wedding Anniversary',
        relationship: 'Spouse',
        category: ReminderCategory.anniversary,
        month: 12,
        day: 15,
        startYear: 2020,
        notifyDaysBefore: {7, 1, 0},
        reminderHour: 9,
        reminderMinute: 30,
      );

      // Dec 8 at 9:30 AM (7 days before Dec 15) -> due!
      expect(
        service.findDueReminders(
          now: DateTime(2026, 12, 8, 9, 30),
          reminders: [anniversary],
        ),
        hasLength(1),
      );

      // Dec 14 at 9:30 AM (1 day before Dec 15) -> due!
      expect(
        service.findDueReminders(
          now: DateTime(2026, 12, 14, 9, 30),
          reminders: [anniversary],
        ),
        hasLength(1),
      );

      // Dec 10 at 9:30 AM (5 days before Dec 15) -> NOT due
      expect(
        service.findDueReminders(
          now: DateTime(2026, 12, 10, 9, 30),
          reminders: [anniversary],
        ),
        isEmpty,
      );
    });

    test('Builds localized spoken birthday wish in English and Gujarati', () {
      const ReminderService service = ReminderService();
      const DateReminder bday = DateReminder(
        id: 'bday_1',
        title: 'Riya Birthday',
        relationship: 'Friend',
        category: ReminderCategory.birthday,
        month: 12,
        day: 6,
        startYear: 2001,
        customWish: 'Have a wonderful year ahead!',
      );

      final DateTime today = DateTime(2026, 12, 6, 9, 0);
      final String enWish = service.buildSpokenWish(
        reminder: bday,
        now: today,
        language: AppLanguage.english,
      );
      expect(
        enWish,
        'Reminder: Today is Riya Birthday, turning 25. Have a wonderful year ahead!',
      );

      final String guWish = service.buildSpokenWish(
        reminder: bday,
        now: today,
        language: AppLanguage.gujarati,
      );
      expect(guWish, contains('Riya Birthday'));
      expect(guWish, contains('25મું વર્ષ'));
    });
  });

  group('RemindersNotifier & UI Flow', () {
    testWidgets(
      'Creates a reminder in RemindersScreen and speaks wish on tap',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final TestStorageService storage = TestStorageService();
        final RecordingTtsService tts = RecordingTtsService();

        final ProviderContainer container = ProviderContainer(
          overrides: [
            storageServiceProvider.overrideWithValue(storage),
            ttsServiceProvider.overrideWithValue(tts),
          ],
        );
        addTearDown(container.dispose);

        await container.read(remindersProvider.notifier).addReminder(
              title: 'Mom Birthday',
              relationship: 'Family',
              category: ReminderCategory.birthday,
              month: 12,
              day: 10,
              startYear: 1970,
              notifyDaysBefore: {0, 1, 7},
              reminderHour: 9,
              reminderMinute: 0,
              speakAloudEnabled: true,
              customWish: 'Happy Birthday Mom!',
            );

        expect(container.read(remindersProvider), hasLength(1));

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

        final Finder remindersCard =
            find.byKey(const Key('open_reminders_card'));
        await tester.scrollUntilVisible(
          remindersCard,
          120.0,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(remindersCard);
        await tester.pumpAndSettle();

        await tester.tap(remindersCard);
        await tester.pumpAndSettle();

        expect(find.text('Birthday & Date Reminders'), findsOneWidget);
        expect(find.text('Mom Birthday'), findsWidgets);

        await tester.tap(find.text('Speak Wish').first);
        await tester.pump();

        expect(tts.immediateRequests, hasLength(1));
        expect(tts.immediateRequests.first.text, contains('Mom Birthday'));
      },
    );
  });
}