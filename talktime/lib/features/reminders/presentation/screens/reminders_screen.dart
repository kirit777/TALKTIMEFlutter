import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/providers/theme_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/core/widgets/accessible_card.dart';
import 'package:talktime/features/reminders/domain/date_reminder.dart';
import 'package:talktime/features/reminders/presentation/providers/reminders_provider.dart';
import 'package:talktime/features/reminders/presentation/widgets/reminder_editor_sheet.dart';
import 'package:talktime/features/reminders/services/reminder_service.dart';

enum _ReminderFilter { all, upcoming30, birthdays, anniversaries }

class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  _ReminderFilter _filter = _ReminderFilter.all;

  String _countdownBadge(int days, AppLocalizations l10n) {
    if (days == 0) return l10n.text('today_badge');
    if (days == 1) return l10n.text('tomorrow_badge');
    return l10n.text('in_n_days').replaceAll('{n}', '$days');
  }

  void _openEditor(
    BuildContext context,
    RemindersNotifier notifier,
    AppLocalizations l10n, {
    DateReminder? existing,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ReminderEditorSheet(
        l10n: l10n,
        existing: existing,
        onSave: ({
          required String title,
          required String relationship,
          required ReminderCategory category,
          required int month,
          required int day,
          int? startYear,
          required Set<int> notifyDaysBefore,
          required int reminderHour,
          required int reminderMinute,
          required bool speakAloudEnabled,
          required String customWish,
        }) {
          if (existing == null) {
            notifier.addReminder(
              title: title,
              relationship: relationship,
              category: category,
              month: month,
              day: day,
              startYear: startYear,
              notifyDaysBefore: notifyDaysBefore,
              reminderHour: reminderHour,
              reminderMinute: reminderMinute,
              speakAloudEnabled: speakAloudEnabled,
              customWish: customWish,
            );
          } else {
            notifier.updateReminder(
              existing.copyWith(
                title: title,
                relationship: relationship,
                category: category,
                month: month,
                day: day,
                startYear: startYear,
                clearStartYear: startYear == null,
                notifyDaysBefore: notifyDaysBefore,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                speakAloudEnabled: speakAloudEnabled,
                customWish: customWish,
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<DateReminder> allReminders = ref.watch(remindersProvider);
    final RemindersNotifier notifier = ref.read(remindersProvider.notifier);
    final ReminderService service = ref.read(reminderServiceProvider);
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final DateTime now = DateTime.now();

    final List<DateReminder> filtered = allReminders.where((r) {
      switch (_filter) {
        case _ReminderFilter.all:
          return true;
        case _ReminderFilter.upcoming30:
          return r.daysUntil(now) <= 30;
        case _ReminderFilter.birthdays:
          return r.category == ReminderCategory.birthday;
        case _ReminderFilter.anniversaries:
          return r.category == ReminderCategory.anniversary;
      }
    }).toList();

    final DateReminder? nextSpotlight = allReminders
        .where((r) => r.enabled)
        .cast<DateReminder?>()
        .firstWhere((_) => true, orElse: () => null);

    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          header: true,
          child: Text(
            l10n.text('reminders_title'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: FilledButton.icon(
              key: const Key('add_reminder_button'),
              onPressed: () => _openEditor(context, notifier, l10n),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(l10n.text('add_reminder')),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter Strip
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text('All (${allReminders.length})'),
                    selected: _filter == _ReminderFilter.all,
                    onSelected: (_) =>
                        setState(() => _filter = _ReminderFilter.all),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Next 30 Days'),
                    selected: _filter == _ReminderFilter.upcoming30,
                    onSelected: (_) =>
                        setState(() => _filter = _ReminderFilter.upcoming30),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Birthdays'),
                    selected: _filter == _ReminderFilter.birthdays,
                    onSelected: (_) =>
                        setState(() => _filter = _ReminderFilter.birthdays),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Anniversaries'),
                    selected: _filter == _ReminderFilter.anniversaries,
                    onSelected: (_) =>
                        setState(() => _filter = _ReminderFilter.anniversaries),
                  ),
                ],
              ),
            ),

            // Upcoming Spotlight Banner
            if (nextSpotlight != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        nextSpotlight.category.icon,
                        color: colorScheme.primary,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nextSpotlight.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${service.formatMonthDay(nextSpotlight, now)} • ${_countdownBadge(nextSpotlight.daysUntil(now), l10n)}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => notifier.speakReminder(nextSpotlight),
                        icon: const Icon(Icons.volume_up_rounded, size: 18),
                        label: Text(l10n.text('speak_wish_now')),
                      ),
                    ],
                  ),
                ),
              ),

            // Reminder List
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Text(
                          l10n.text('no_reminders'),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final DateReminder item = filtered[index];
                        final int daysLeft = item.daysUntil(now);
                        final int? years = item.turningYears(now);
                        final String formattedDate =
                            service.formatMonthDay(item, now);
                        final String yearSuffix =
                            years != null ? ' • $years yrs' : '';

                        return AccessibleCard(
                          enableHaptics: themeState.hapticFeedbackEnabled,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: colorScheme.primary
                                        .withValues(alpha: 0.16),
                                    child: Icon(
                                      item.category.icon,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          '$formattedDate$yearSuffix • ${item.relationship}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                        Text(
                                          '${_countdownBadge(daysLeft, l10n)} • ${item.reminderTimeOfDay.format(context)}',
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                            color: colorScheme.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Switch.adaptive(
                                    value: item.enabled,
                                    onChanged: (v) =>
                                        notifier.toggleReminder(item.id, v),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 12,
                                        ),
                                      ),
                                      onPressed: () =>
                                          notifier.speakReminder(item),
                                      icon: const Icon(
                                        Icons.volume_up_rounded,
                                        size: 18,
                                      ),
                                      label: Text(
                                        l10n.text('speak_wish_now'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 12,
                                        ),
                                      ),
                                      onPressed: () => _openEditor(
                                        context,
                                        notifier,
                                        l10n,
                                        existing: item,
                                      ),
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 18,
                                      ),
                                      label: Text(
                                        l10n.text('edit_schedule'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    tooltip: l10n.text('delete'),
                                    onPressed: () =>
                                        notifier.deleteReminder(item.id),
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      color: colorScheme.error,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}