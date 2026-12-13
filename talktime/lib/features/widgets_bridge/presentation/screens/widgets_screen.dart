import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/providers/theme_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/core/widgets/accessible_action_button.dart';
import 'package:talktime/core/widgets/accessible_card.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/clock_engine/presentation/providers/clock_engine_provider.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/utilities/domain/world_clock_city.dart';
import 'package:talktime/features/utilities/presentation/providers/utilities_provider.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_customization.dart';
import 'package:talktime/features/watch_faces/presentation/providers/watch_face_customization_provider.dart';
import 'package:talktime/features/watch_faces/widgets/live_watch_face_view.dart';
import 'package:talktime/features/widgets_bridge/domain/widget_config.dart';
import 'package:talktime/features/widgets_bridge/presentation/providers/widget_provider.dart';

class WidgetsScreen extends ConsumerWidget {
  const WidgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final WidgetConfigState widgetState = ref.watch(widgetConfigProvider);
    final WidgetConfigNotifier widgetNotifier =
        ref.read(widgetConfigProvider.notifier);
    final HomeDashboardState dashboard = ref.watch(homeDashboardProvider);
    final HomeDashboardNotifier dashboardNotifier =
        ref.read(homeDashboardProvider.notifier);
    final WatchFaceCustomization customization =
        ref.watch(watchFaceCustomizationProvider);
    final List<WorldClockCity> worldCities = ref.watch(worldClockProvider);
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final DateTime now = ref.watch(liveClockProvider);
    final clockService = ref.read(clockServiceProvider);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    final ClockSnapshot snapshot = clockService.buildSnapshot(
      timestamp: now,
      use24HourFormat: dashboard.use24HourFormat,
      showSeconds: false,
      showDate: widgetState.showDate,
      watchFaceName: dashboard.activeWatchFace.name,
    );

    final Color cardBg = widgetState.transparentBackground
        ? Colors.transparent
        : colorScheme.surface;
    final Color cardSubFg = colorScheme.onSurfaceVariant;
    final Color cardBorder = widgetState.transparentBackground
        ? colorScheme.outline.withValues(alpha: 0.45)
        : colorScheme.outline;

    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          header: true,
          child: Text(
            l10n.text('widgets_title'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // 1. Widget Configuration & Sync Controls
            AccessibleCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile.adaptive(
                    key: const Key('widget_transparent_bg_switch'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Transparent Widget Background',
                      style: theme.textTheme.titleMedium,
                    ),
                    value: widgetState.transparentBackground,
                    onChanged: widgetNotifier.setTransparentBackground,
                  ),
                  const Divider(),
                  SwitchListTile.adaptive(
                    key: const Key('widget_show_date_switch'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.text('widget_show_date'),
                      style: theme.textTheme.titleMedium,
                    ),
                    value: widgetState.showDate,
                    onChanged: widgetNotifier.setShowDate,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AccessibleActionButton(
                    key: const Key('sync_widgets_now_button'),
                    label: l10n.text('sync_widgets_now'),
                    icon: Icons.sync_rounded,
                    isPrimary: true,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: widgetNotifier.syncNow,
                  ),
                  if (widgetState.isPinSupported) ...[
                    const SizedBox(height: AppSpacing.sm),
                    AccessibleActionButton(
                      key: const Key('pin_android_widget_button'),
                      label: l10n.text('pin_android_widget'),
                      icon: Icons.add_to_home_screen_rounded,
                      isPrimary: false,
                      enableHaptics: themeState.hapticFeedbackEnabled,
                      onPressed: widgetNotifier.requestPinWidget,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AccessibleActionButton(
                      key: const Key('pin_world_clock_widget_button'),
                      label: 'Add World Clock Widget (4×4)',
                      icon: Icons.public_rounded,
                      isPrimary: false,
                      enableHaptics: themeState.hapticFeedbackEnabled,
                      onPressed: widgetNotifier.requestPinWorldClockWidget,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 2. Small Widget Preview (2x1)
            Text(
              l10n.text('widget_preview_small'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                key: const Key('small_widget_preview_card'),
                borderRadius: BorderRadius.circular(20),
                onTap: () => dashboardNotifier.speakCurrentTime(now),
                child: Container(
                  width: 196,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cardBorder, width: 1.5),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: LiveWatchFaceView(
                          snapshot: snapshot,
                          face: dashboard.activeWatchFace,
                          dialDiameter: 112,
                          showDigitalReadoutUnderAnalog: false,
                          customization: customization,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 3. Medium Widget Preview (4x2)
            Text(
              l10n.text('widget_preview_medium'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: cardBorder, width: 1.5),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: LiveWatchFaceView(
                        snapshot: snapshot,
                        face: dashboard.activeWatchFace,
                        dialDiameter: 120,
                        showDigitalReadoutUnderAnalog: false,
                        customization: customization,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.icon(
                    key: const Key('medium_widget_preview_speak_btn'),
                    onPressed: () => dashboardNotifier.speakCurrentTime(now),
                    icon: const Icon(Icons.volume_up_rounded, size: 18),
                    label: Text(l10n.text('speak_time_now')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 4. Large Selected Watch Face Widget Preview (4x4)
            Text(
              l10n.text('widget_preview_large'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: cardBorder, width: 1.5),
              ),
              child: Column(
                children: [
                  LiveWatchFaceView(
                    snapshot: snapshot,
                    face: dashboard.activeWatchFace,
                    dialDiameter: 180,
                    showDigitalReadoutUnderAnalog: false,
                    customization: customization,
                  ),
                  if (widgetState.showDate) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '${snapshot.weekdayText}, ${snapshot.dateText}',
                      style: TextStyle(
                        color: cardSubFg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('large_widget_preview_speak_btn'),
                      onPressed: () => dashboardNotifier.speakCurrentTime(now),
                      icon: const Icon(Icons.volume_up_rounded, size: 18),
                      label: Text(l10n.text('speak_time_now')),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 5. Large World Clock Widget Preview (4x4) - Same App Theme
            Text(
              'World Clock Large Widget (4×4)',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              key: const Key('world_clock_widget_preview_card'),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: cardBorder, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.public_rounded, color: colorScheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.text('world_clock_tab'),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        '${worldCities.length} Cities',
                        style: theme.textTheme.labelMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...worldCities.take(5).map((city) {
                    final DateTime cityTime = city.currentTimeInCity(now);
                    final String timeStr = dashboard.use24HourFormat
                        ? DateFormat('HH:mm').format(cityTime)
                        : DateFormat('h:mm a').format(cityTime);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  city.cityName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${city.relativeDayLabel(now)} • ${city.relativeOffsetLabel(now)}',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            timeStr,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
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