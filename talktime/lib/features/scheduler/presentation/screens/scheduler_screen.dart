import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:talktime/core/constants/app_constants.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/providers/theme_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/core/widgets/accessible_action_button.dart';
import 'package:talktime/core/widgets/accessible_card.dart';
import 'package:talktime/features/scheduler/domain/announcement_schedule.dart';
import 'package:talktime/features/scheduler/presentation/providers/scheduler_provider.dart';
import 'package:talktime/features/scheduler/presentation/widgets/schedule_editor_sheet.dart';

class SchedulerScreen extends ConsumerWidget {
  const SchedulerScreen({super.key});

  String _weekdaySummary(Set<int> weekdays) {
    if (weekdays.length == 7) return 'Every day';
    const Map<int, String> names = {
      1: 'Mon',
      2: 'Tue',
      3: 'Wed',
      4: 'Thu',
      5: 'Fri',
      6: 'Sat',
      7: 'Sun',
    };
    final List<int> sorted = weekdays.toList()..sort();
    return sorted.map((d) => names[d] ?? '').join(', ');
  }

  void _openEditor(
    BuildContext context,
    SchedulerNotifier notifier,
    AppLocalizations l10n, {
    AnnouncementSchedule? existing,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ScheduleEditorSheet(
        l10n: l10n,
        existing: existing,
        onSave: ({
          required String name,
          required int intervalMinutes,
          required int startMinutes,
          required int endMinutes,
          required Set<int> weekdays,
          required bool includeGreeting,
          required bool includeAmPm,
          required bool includeDate,
          required bool playChime,
          required String customMessage,
        }) {
          if (existing == null) {
            notifier.addSchedule(
              name: name,
              intervalMinutes: intervalMinutes,
              startMinutes: startMinutes,
              endMinutes: endMinutes,
              weekdays: weekdays,
              includeGreeting: includeGreeting,
              includeAmPm: includeAmPm,
              includeDate: includeDate,
              playChime: playChime,
              customMessage: customMessage,
            );
          } else {
            notifier.updateSchedule(
              existing.copyWith(
                name: name,
                intervalMinutes: intervalMinutes,
                startMinutes: startMinutes,
                endMinutes: endMinutes,
                weekdays: weekdays,
                includeGreeting: includeGreeting,
                includeAmPm: includeAmPm,
                includeDate: includeDate,
                playChime: playChime,
                customMessage: customMessage,
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SchedulerState schedulerState = ref.watch(schedulerProvider);
    final SchedulerNotifier schedulerNotifier =
        ref.read(schedulerProvider.notifier);
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          header: true,
          child: Text(
            l10n.text('schedule_title'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        actions: [
          IconButton(
            tooltip: l10n.text('announcement_history'),
            icon: const Icon(Icons.history_rounded),
            onPressed: () =>
                context.push(AppConstants.announcementHistoryRoute),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // 1. Global Quiet Hours Card
            AccessibleCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.do_not_disturb_on_total_silence_rounded,
                        color: colorScheme.secondary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.text('quiet_hours'),
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      Switch.adaptive(
                        key: const Key('quiet_hours_switch'),
                        value: schedulerState.quietHours.enabled,
                        onChanged: schedulerNotifier.setQuietHoursEnabled,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.text('quiet_hours_desc'),
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('quiet_start_button'),
                          onPressed: schedulerState.quietHours.enabled
                              ? () async {
                                  final TimeOfDay? picked =
                                      await showTimePicker(
                                    context: context,
                                    initialTime: schedulerState
                                        .quietHours.startTimeOfDay,
                                  );
                                  if (picked != null) {
                                    await schedulerNotifier.setQuietHoursRange(
                                      start: picked,
                                      end: schedulerState
                                          .quietHours.endTimeOfDay,
                                    );
                                  }
                                }
                              : null,
                          icon: const Icon(Icons.bedtime_outlined, size: 18),
                          label: Text(
                            schedulerState.quietHours.startTimeOfDay
                                .format(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('quiet_end_button'),
                          onPressed: schedulerState.quietHours.enabled
                              ? () async {
                                  final TimeOfDay? picked =
                                      await showTimePicker(
                                    context: context,
                                    initialTime:
                                        schedulerState.quietHours.endTimeOfDay,
                                  );
                                  if (picked != null) {
                                    await schedulerNotifier.setQuietHoursRange(
                                      start: schedulerState
                                          .quietHours.startTimeOfDay,
                                      end: picked,
                                    );
                                  }
                                }
                              : null,
                          icon: const Icon(Icons.wb_sunny_outlined, size: 18),
                          label: Text(
                            schedulerState.quietHours.endTimeOfDay
                                .format(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 2. Day & Night Multi-Profile Schedules
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.text('day_night_profiles'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton.icon(
                  key: const Key('add_schedule_button'),
                  onPressed: () =>
                      _openEditor(context, schedulerNotifier, l10n),
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: Text(
                    l10n.text('add_schedule'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            ...schedulerState.schedules.map((schedule) {
              final String timeRange =
                  '${schedule.startTimeOfDay.format(context)} – ${schedule.endTimeOfDay.format(context)}';
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: AccessibleCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  schedule.name,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$timeRange • ${l10n.intervalLabel(schedule.intervalMinutes)}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  _weekdaySummary(schedule.weekdays),
                                  style: theme.textTheme.labelMedium,
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: schedule.enabled,
                            onChanged: (v) => schedulerNotifier.toggleSchedule(
                              schedule.id,
                              v,
                            ),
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
                                  schedulerNotifier.previewSchedule(schedule),
                              icon: const Icon(
                                Icons.play_arrow_rounded,
                                size: 18,
                              ),
                              label: Text(
                                l10n.text('preview_schedule'),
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
                                schedulerNotifier,
                                l10n,
                                existing: schedule,
                              ),
                              icon: const Icon(Icons.edit_outlined, size: 18),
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
                                schedulerNotifier.deleteSchedule(schedule.id),
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              color: colorScheme.error,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),

            OutlinedButton.icon(
              onPressed: schedulerNotifier.restoreDefaultProfiles,
              icon: const Icon(Icons.restore_rounded),
              label: Text(
                l10n.text('restore_presets'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 3. Daily Morning Briefing Card
            AccessibleCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.wb_twilight_rounded,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.text('daily_briefing'),
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      Switch.adaptive(
                        value: schedulerState.dailyBriefingEnabled,
                        onChanged: schedulerNotifier.setDailyBriefingEnabled,
                      ),
                    ],
                  ),
                  Text(
                    l10n.text('daily_briefing_desc'),
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 12,
                            ),
                          ),
                          onPressed: () async {
                            final TimeOfDay? picked = await showTimePicker(
                              context: context,
                              initialTime:
                                  schedulerState.dailyBriefingTimeOfDay,
                            );
                            if (picked != null) {
                              await schedulerNotifier
                                  .setDailyBriefingTime(picked);
                            }
                          },
                          icon: const Icon(Icons.access_time_rounded, size: 18),
                          label: Text(
                            '${l10n.text('briefing_time')}: ${schedulerState.dailyBriefingTimeOfDay.format(context)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 12,
                            ),
                          ),
                          onPressed: schedulerNotifier.triggerDailyBriefingNow,
                          icon: const Icon(Icons.volume_up_rounded, size: 18),
                          label: Text(
                            l10n.text('preview_schedule'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 4. Announcement History Shortcut
            AccessibleActionButton(
              label:
                  '${l10n.text('announcement_history')} (${schedulerState.history.length})',
              icon: Icons.history_rounded,
              isPrimary: false,
              enableHaptics: themeState.hapticFeedbackEnabled,
              onPressed: () =>
                  context.push(AppConstants.announcementHistoryRoute),
            ),
          ],
        ),
      ),
    );
  }
}