import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/constants/app_constants.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/providers/theme_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/core/widgets/accessible_action_button.dart';
import 'package:talktime/core/widgets/accessible_card.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';

class SchedulerScreen extends ConsumerWidget {
  const SchedulerScreen({super.key});

  Future<void> _pickStartTime(
    BuildContext context,
    HomeDashboardState state,
    HomeDashboardNotifier notifier,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: state.windowStartTimeOfDay,
    );
    if (picked != null) {
      await notifier.setSpeakingWindowRange(
        start: picked,
        end: state.windowEndTimeOfDay,
      );
    }
  }

  Future<void> _pickEndTime(
    BuildContext context,
    HomeDashboardState state,
    HomeDashboardNotifier notifier,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: state.windowEndTimeOfDay,
    );
    if (picked != null) {
      await notifier.setSpeakingWindowRange(
        start: state.windowStartTimeOfDay,
        end: picked,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final HomeDashboardState dashboardState = ref.watch(homeDashboardProvider);
    final HomeDashboardNotifier dashboardNotifier =
        ref.read(homeDashboardProvider.notifier);
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    final String startFormatted =
        dashboardState.windowStartTimeOfDay.format(context);
    final String endFormatted =
        dashboardState.windowEndTimeOfDay.format(context);

    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          header: true,
          child: Text(l10n.text('schedule_title')),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // 1. Custom Active Speaking Hours Range (e.g., 8:00 AM to 9:00 PM)
            AccessibleCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.text('active_window_title'),
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      Switch.adaptive(
                        key: const Key('speaking_window_switch'),
                        value: dashboardState.speakingWindowEnabled,
                        onChanged: dashboardNotifier.setSpeakingWindowEnabled,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.text('active_window_desc'),
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('window_start_time_button'),
                          onPressed: dashboardState.speakingWindowEnabled
                              ? () => _pickStartTime(
                                    context,
                                    dashboardState,
                                    dashboardNotifier,
                                  )
                              : null,
                          icon: const Icon(Icons.wb_sunny_outlined, size: 18),
                          label: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.text('start_time'),
                                style: theme.textTheme.labelMedium,
                              ),
                              Text(
                                startFormatted,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('window_end_time_button'),
                          onPressed: dashboardState.speakingWindowEnabled
                              ? () => _pickEndTime(
                                    context,
                                    dashboardState,
                                    dashboardNotifier,
                                  )
                              : null,
                          icon:
                              const Icon(Icons.nights_stay_outlined, size: 18),
                          label: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.text('end_time'),
                                style: theme.textTheme.labelMedium,
                              ),
                              Text(
                                endFormatted,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 2. Interval Presets
            AccessibleCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.text('schedule_subtitle'),
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ...AppConstants.presetIntervalsMinutes.map((minutes) {
                    final bool isSelected =
                        dashboardState.intervalMinutes == minutes;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: AccessibleActionButton(
                        label: l10n.intervalLabel(minutes),
                        icon: isSelected
                            ? Icons.check_circle_rounded
                            : Icons.schedule_rounded,
                        isPrimary: isSelected,
                        enableHaptics: themeState.hapticFeedbackEnabled,
                        onPressed: () =>
                            dashboardNotifier.setIntervalMinutes(minutes),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}