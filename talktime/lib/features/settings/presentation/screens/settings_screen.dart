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
                          borderRadius: BorderRadius.circular(12),
                          onTap: () async {
                            Navigator.of(sheetContext).pop();
                            await localeNotifier.setLanguage(lang);
                            await dashboardNotifier.speakCurrentTime();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colorScheme.primary.withValues(alpha: 0.14)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? colorScheme.primary
                                    : colorScheme.outline.withValues(alpha: 0.5),
                                width: isSelected ? 1.8 : 1.0,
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
    final AppLanguage selectedLanguage = ref.watch(localeProvider);
    final LocaleNotifier localeNotifier = ref.read(localeProvider.notifier);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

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
            // 1. Compact Selected Language Selector (Opens Modal Picker)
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

            // 2. Background Photo & Active Speaking Window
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
                  const Divider(),
                  AccessibleActionButton(
                    label:
                        '${l10n.text('active_window_title')} (${dashboardState.windowStartTimeOfDay.format(context)} – ${dashboardState.windowEndTimeOfDay.format(context)})',
                    icon: Icons.schedule_rounded,
                    isPrimary: false,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () => context.push(AppConstants.schedulerRoute),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 3. Clock Display Preferences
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

            // 4. Color Theme Selection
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
                    label: l10n.text('system_theme'),
                    icon: Icons.brightness_auto_rounded,
                    isPrimary: themeState.themeMode == ThemeMode.system,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () =>
                        themeNotifier.setThemeMode(ThemeMode.system),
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
                    label: l10n.text('dark_theme'),
                    icon: Icons.dark_mode_rounded,
                    isPrimary: themeState.themeMode == ThemeMode.dark,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () =>
                        themeNotifier.setThemeMode(ThemeMode.dark),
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