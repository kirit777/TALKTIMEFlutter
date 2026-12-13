import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:talktime/core/constants/app_constants.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/providers/theme_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/core/widgets/accessible_card.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/reminders/presentation/providers/reminders_provider.dart';
import 'package:talktime/features/scheduler/presentation/providers/scheduler_provider.dart';
import 'package:talktime/features/scheduler/services/announcement_scheduler_service.dart';
import 'package:talktime/features/talking_clock/services/background_clock_bridge.dart';
import 'package:talktime/features/watch_faces/presentation/widgets/wallpaper_picker_sheet.dart';

class FeaturesHubScreen extends ConsumerWidget {
  const FeaturesHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final HomeDashboardState dashboardState = ref.watch(homeDashboardProvider);
    final HomeDashboardNotifier dashboardNotifier =
        ref.read(homeDashboardProvider.notifier);
    final SchedulerState schedulerState = ref.watch(schedulerProvider);
    final SchedulerNotifier schedulerNotifier =
        ref.read(schedulerProvider.notifier);
    final reminders = ref.watch(remindersProvider);
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final DateTime now = ref.watch(liveClockProvider);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final BackgroundClockService bgService =
        ref.read(backgroundClockServiceProvider);

    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final ScheduledAnnouncementMatch? nextMatch =
        schedulerNotifier.computeNextMatch(now);

    final String nextAnnouncementText;
    if (!dashboardState.talkingClockEnabled || nextMatch == null) {
      nextAnnouncementText = l10n.text('announcements_paused');
    } else {
      final String formattedNext = dashboardState.use24HourFormat
          ? DateFormat('HH:mm').format(nextMatch.fireTime)
          : DateFormat('h:mm a').format(nextMatch.fireTime);
      nextAnnouncementText =
          'Next at $formattedNext • ${nextMatch.schedule.name}';
    }

    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          header: true,
          child: Text(l10n.text('features_hub')),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // 1. Talking Clock & Background Voice Engine Card
            AccessibleCard(
              enableHaptics: themeState.hapticFeedbackEnabled,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colorScheme.surfaceContainerHighest,
                        ),
                        child: Icon(
                          dashboardState.talkingClockEnabled
                              ? Icons.volume_up_rounded
                              : Icons.volume_off_rounded,
                          color: dashboardState.talkingClockEnabled
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dashboardState.talkingClockEnabled
                                  ? l10n.text('talking_clock_active')
                                  : l10n.text('talking_clock_off'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              nextAnnouncementText,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: dashboardState.talkingClockEnabled
                                    ? colorScheme.primary
                                    : colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: dashboardState.talkingClockEnabled,
                        onChanged: (value) {
                          if (themeState.hapticFeedbackEnabled) {
                            HapticFeedback.selectionClick();
                          }
                          dashboardNotifier.toggleTalkingClock(value);
                        },
                      ),
                    ],
                  ),
                  const Divider(),
                  Text(
                    l10n.text('background_service_title'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.text('background_service_desc'),
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        shape: const StadiumBorder(),
                      ),
                      onPressed: bgService.requestUnrestrictedBattery,
                      icon: Icon(
                        Icons.battery_saver_rounded,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      label: Text(
                        l10n.text('battery_opt_button'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm + 4),

            // 2. Announcement Schedule
            _FeatureNavCard(
              key: const Key('open_scheduler_card'),
              icon: Icons.record_voice_over_rounded,
              iconColor: colorScheme.primary,
              title: l10n.text('schedule_title'),
              subtitle:
                  '${schedulerState.schedules.where((s) => s.enabled).length} active profiles • ${l10n.text('quiet_hours')}',
              hapticEnabled: themeState.hapticFeedbackEnabled,
              onTap: () => context.push(AppConstants.schedulerRoute),
            ),
            const SizedBox(height: AppSpacing.sm + 4),

            // 3. Announcement History
            _FeatureNavCard(
              key: const Key('open_history_card'),
              icon: Icons.history_rounded,
              iconColor: colorScheme.onSurfaceVariant,
              title: l10n.text('announcement_history'),
              subtitle:
                  '${l10n.text('announcement_history_desc')} (${schedulerState.history.length})',
              hapticEnabled: themeState.hapticFeedbackEnabled,
              onTap: () => context.push(AppConstants.announcementHistoryRoute),
            ),
            const SizedBox(height: AppSpacing.sm + 4),

            // 4. Voice & Speech Studio
            _FeatureNavCard(
              key: const Key('open_voice_studio_card'),
              icon: Icons.spatial_audio_off_rounded,
              iconColor: colorScheme.secondary,
              title: l10n.text('voice_studio_title'),
              subtitle: l10n.text('voice_studio_subtitle'),
              hapticEnabled: themeState.hapticFeedbackEnabled,
              onTap: () => context.push(AppConstants.voiceSettingsRoute),
            ),
            const SizedBox(height: AppSpacing.sm + 4),

            // 5. Voice Control (Optional)
            _FeatureNavCard(
              key: const Key('open_voice_control_card'),
              icon: Icons.mic_rounded,
              iconColor: colorScheme.primary,
              title: l10n.text('voice_control_title'),
              subtitle: l10n.text('voice_control_subtitle'),
              hapticEnabled: themeState.hapticFeedbackEnabled,
              onTap: () => context.push(AppConstants.voiceControlRoute),
            ),
            const SizedBox(height: AppSpacing.sm + 4),

            // 6. World Clock, Stopwatch & Timer
            _FeatureNavCard(
              icon: Icons.timer_rounded,
              iconColor: colorScheme.secondary,
              title: l10n.text('utilities_title'),
              subtitle: l10n.text('utilities_subtitle'),
              hapticEnabled: themeState.hapticFeedbackEnabled,
              onTap: () => context.push(AppConstants.utilitiesRoute),
            ),
            const SizedBox(height: AppSpacing.sm + 4),

            // 7. Home Screen Widgets
            _FeatureNavCard(
              key: const Key('open_widgets_card'),
              icon: Icons.widgets_rounded,
              iconColor: colorScheme.primary,
              title: l10n.text('widgets_title'),
              subtitle: l10n.text('widgets_subtitle'),
              hapticEnabled: themeState.hapticFeedbackEnabled,
              onTap: () => context.push(AppConstants.widgetsRoute),
            ),
            const SizedBox(height: AppSpacing.sm + 4),

            // 8. Birthday & Date Reminders
            _FeatureNavCard(
              key: const Key('open_reminders_card'),
              icon: Icons.cake_rounded,
              iconColor: colorScheme.secondary,
              title: l10n.text('reminders_title'),
              subtitle:
                  '${l10n.text('reminders_subtitle')} (${reminders.length})',
              hapticEnabled: themeState.hapticFeedbackEnabled,
              onTap: () => context.push(AppConstants.remindersRoute),
            ),
            const SizedBox(height: AppSpacing.sm + 4),

            // 9. Watch Faces Gallery
            _FeatureNavCard(
              icon: Icons.watch_rounded,
              iconColor: colorScheme.secondary,
              title: l10n.text('watch_faces'),
              subtitle:
                  '40 Analog + 40 Digital • ${dashboardState.activeWatchFace.name}',
              hapticEnabled: themeState.hapticFeedbackEnabled,
              onTap: () => context.push(AppConstants.watchFacesRoute),
            ),
            const SizedBox(height: AppSpacing.sm + 4),

            // 10. Clock Background Photo
            _FeatureNavCard(
              icon: Icons.wallpaper_rounded,
              iconColor: colorScheme.primary,
              title: l10n.text('background_photo'),
              subtitle: l10n.text('background_photo_desc'),
              hapticEnabled: themeState.hapticFeedbackEnabled,
              onTap: () {
                showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  builder: (_) => const WallpaperPickerSheet(),
                );
              },
            ),
            const SizedBox(height: AppSpacing.sm + 4),

            // 11. Settings & Languages
            _FeatureNavCard(
              icon: Icons.settings_rounded,
              iconColor: colorScheme.onSurfaceVariant,
              title: l10n.text('settings'),
              subtitle: l10n.text('language_section'),
              hapticEnabled: themeState.hapticFeedbackEnabled,
              onTap: () => context.push(AppConstants.settingsRoute),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureNavCard extends StatelessWidget {
  const _FeatureNavCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.hapticEnabled,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool hapticEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return AccessibleCard(
      onTap: onTap,
      enableHaptics: hapticEnabled,
      semanticLabel: '$title. $subtitle',
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.surfaceContainerHighest,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}