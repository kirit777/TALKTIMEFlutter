import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:talktime/core/constants/app_constants.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/providers/theme_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/core/widgets/accessible_action_button.dart';
import 'package:talktime/core/widgets/accessible_card.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/reminders/presentation/providers/reminders_provider.dart';
import 'package:talktime/features/scheduler/presentation/providers/scheduler_provider.dart';
import 'package:talktime/features/settings/presentation/providers/backup_restore_provider.dart';
import 'package:talktime/features/settings/presentation/widgets/backup_restore_sheet.dart';
import 'package:talktime/features/utilities/presentation/providers/utilities_provider.dart';
import 'package:talktime/features/watch_faces/presentation/providers/wallpaper_provider.dart';
import 'package:talktime/features/watch_faces/presentation/widgets/wallpaper_picker_sheet.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _openLanguagePicker({
    required BuildContext context,
    required AppLanguage selectedLanguage,
    required LocaleNotifier localeNotifier,
    required HomeDashboardNotifier dashboardNotifier,
    required AppLocalizations l10n,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final ThemeData theme = Theme.of(sheetContext);
        final ColorScheme colorScheme = theme.colorScheme;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.75,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: Text(
                    l10n.text('select_language'),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    itemCount: AppLanguage.values.length,
                    itemBuilder: (_, index) {
                      final AppLanguage lang = AppLanguage.values[index];
                      final bool isSelected = selectedLanguage == lang;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: InkWell(
                          key: Key('language_option_${lang.code}'),
                          borderRadius: BorderRadius.circular(14),
                          onTap: () async {
                            Navigator.of(sheetContext).pop();
                            await localeNotifier.setLanguage(lang);
                            await dashboardNotifier.speakCurrentTime();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colorScheme.primary.withValues(alpha: 0.14)
                                  : colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? colorScheme.primary
                                    : colorScheme.outline,
                                width: isSelected ? 1.6 : 1.0,
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  lang.flag,
                                  style: const TextStyle(fontSize: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lang.nativeName,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        lang.englishName,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  isSelected
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  color: isSelected
                                      ? colorScheme.primary
                                      : colorScheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmResetDefaults(
    BuildContext context,
    BackupRestoreNotifier backupNotifier,
    AppLocalizations l10n,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text(l10n.text('reset_defaults_title')),
          content: Text(l10n.text('reset_defaults_desc')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: Text(l10n.text('cancel')),
            ),
            FilledButton(
              key: const Key('confirm_reset_defaults_button'),
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: Text(l10n.text('reset_defaults_button')),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await backupNotifier.resetAllDefaults();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final ThemeSettingsNotifier themeNotifier =
        ref.read(themeSettingsProvider.notifier);
    final HomeDashboardState dashboardState = ref.watch(homeDashboardProvider);
    final HomeDashboardNotifier dashboardNotifier =
        ref.read(homeDashboardProvider.notifier);
    final WallpaperState wallpaperState = ref.watch(wallpaperProvider);
    final WallpaperNotifier wallpaperNotifier =
        ref.read(wallpaperProvider.notifier);
    final BackupRestoreNotifier backupNotifier =
        ref.read(backupRestoreProvider.notifier);
    final AppLanguage selectedLanguage = ref.watch(localeProvider);
    final LocaleNotifier localeNotifier = ref.read(localeProvider.notifier);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    final int activeProfiles = ref
        .watch(schedulerProvider)
        .schedules
        .where((s) => s.enabled)
        .length;
    final int savedReminders = ref.watch(remindersProvider).length;
    final int savedCities = ref.watch(worldClockProvider).length;

    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          header: true,
          child: Text(l10n.text('settings')),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // 1. Language Selector
            AccessibleCard(
              key: const Key('language_selector_tile'),
              enableHaptics: themeState.hapticFeedbackEnabled,
              onTap: () => _openLanguagePicker(
                context: context,
                selectedLanguage: selectedLanguage,
                localeNotifier: localeNotifier,
                dashboardNotifier: dashboardNotifier,
                l10n: l10n,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.text('language_section'),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Text(
                        selectedLanguage.flag,
                        style: const TextStyle(fontSize: 28),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedLanguage.nativeName,
                              style: theme.textTheme.titleLarge,
                            ),
                            Text(
                              selectedLanguage.englishName,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.expand_more_rounded,
                        color: colorScheme.primary,
                        size: 28,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 2. Quick Studio & Tools Shortcuts
            AccessibleCard(
              child: Column(
                children: [
                  AccessibleActionButton(
                    label: l10n.text('voice_studio_title'),
                    icon: Icons.spatial_audio_off_rounded,
                    isPrimary: false,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () =>
                        context.push(AppConstants.voiceSettingsRoute),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AccessibleActionButton(
                    label: l10n.text('schedule_title'),
                    icon: Icons.schedule_rounded,
                    isPrimary: false,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () => context.push(AppConstants.schedulerRoute),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AccessibleActionButton(
                    label: l10n.text('widgets_title'),
                    icon: Icons.widgets_rounded,
                    isPrimary: false,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () => context.push(AppConstants.widgetsRoute),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AccessibleActionButton(
                    label: l10n.text('reminders_title'),
                    icon: Icons.cake_rounded,
                    isPrimary: false,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () => context.push(AppConstants.remindersRoute),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AccessibleActionButton(
                    label: l10n.text('voice_control_title'),
                    icon: Icons.mic_rounded,
                    isPrimary: false,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () =>
                        context.push(AppConstants.voiceControlRoute),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 3. Background Photo
            AccessibleCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.text('background_photo'),
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      l10n.text('background_photo_desc'),
                      style: theme.textTheme.bodyMedium,
                    ),
                    value: wallpaperState.enabled,
                    onChanged: wallpaperNotifier.setEnabled,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AccessibleActionButton(
                    label: l10n.text('background_photo'),
                    icon: Icons.wallpaper_rounded,
                    isPrimary: false,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () {
                      showModalBottomSheet<void>(
                        context: context,
                        showDragHandle: true,
                        builder: (_) => const WallpaperPickerSheet(),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 4. Clock Display Preferences
            AccessibleCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.text('clock_prefs'),
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.text('format_24h'),
                      style: theme.textTheme.titleMedium,
                    ),
                    value: dashboardState.use24HourFormat,
                    onChanged: dashboardNotifier.toggle24HourFormat,
                  ),
                  const Divider(),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.text('show_seconds'),
                      style: theme.textTheme.titleMedium,
                    ),
                    value: dashboardState.showSeconds,
                    onChanged: dashboardNotifier.toggleShowSeconds,
                  ),
                  const Divider(),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.text('show_date'),
                      style: theme.textTheme.titleMedium,
                    ),
                    value: dashboardState.showDate,
                    onChanged: dashboardNotifier.toggleShowDate,
                  ),
                  const Divider(),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.text('haptic_feedback'),
                      style: theme.textTheme.titleMedium,
                    ),
                    value: themeState.hapticFeedbackEnabled,
                    onChanged: themeNotifier.setHapticFeedback,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 5. Color Theme Selection
            AccessibleCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.text('theme_section'),
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AccessibleActionButton(
                    label: l10n.text('dark_theme'),
                    icon: Icons.dark_mode_rounded,
                    isPrimary: themeState.themeMode == ThemeMode.dark,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () =>
                        themeNotifier.setThemeMode(ThemeMode.dark),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AccessibleActionButton(
                    label: l10n.text('light_theme'),
                    icon: Icons.light_mode_rounded,
                    isPrimary: themeState.themeMode == ThemeMode.light,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () =>
                        themeNotifier.setThemeMode(ThemeMode.light),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AccessibleActionButton(
                    label: l10n.text('system_theme'),
                    icon: Icons.brightness_auto_rounded,
                    isPrimary: themeState.themeMode == ThemeMode.system,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () =>
                        themeNotifier.setThemeMode(ThemeMode.system),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 6. Backup, Restore & Factory Reset
            AccessibleCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.text('backup_restore_title'),
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.text('backup_restore_subtitle'),
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AccessibleActionButton(
                    key: const Key('open_backup_restore_button'),
                    label: l10n.text('backup_restore_title'),
                    icon: Icons.backup_rounded,
                    isPrimary: true,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () {
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        showDragHandle: true,
                        builder: (_) => const BackupRestoreSheet(),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AccessibleActionButton(
                    key: const Key('open_reset_defaults_button'),
                    label: l10n.text('reset_defaults_title'),
                    icon: Icons.restore_page_rounded,
                    isPrimary: false,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () => _confirmResetDefaults(
                      context,
                      backupNotifier,
                      l10n,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 7. About, App Intro Replay & Diagnostics
            AccessibleCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.text('about_talktime'),
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Version ${AppConstants.appVersion} • ${dashboardState.activeWatchFace.name}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  Text(
                    '$activeProfiles active schedules • $savedReminders reminders • $savedCities world cities',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AccessibleActionButton(
                    key: const Key('replay_intro_button'),
                    label: l10n.text('intro_replay'),
                    icon: Icons.auto_awesome_rounded,
                    isPrimary: false,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () =>
                        context.push(AppConstants.onboardingRoute),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AccessibleActionButton(
                    label: l10n.text('preview_voice'),
                    icon: Icons.record_voice_over_rounded,
                    isPrimary: false,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () => dashboardNotifier.speakCurrentTime(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}