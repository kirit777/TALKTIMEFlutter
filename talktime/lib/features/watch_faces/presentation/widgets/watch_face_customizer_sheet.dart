import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/clock_engine/presentation/providers/clock_engine_provider.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_customization.dart';
import 'package:talktime/features/watch_faces/presentation/providers/watch_face_customization_provider.dart';
import 'package:talktime/features/watch_faces/widgets/live_watch_face_view.dart';

class WatchFaceCustomizerSheet extends ConsumerWidget {
  const WatchFaceCustomizerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final HomeDashboardState dashboard = ref.watch(homeDashboardProvider);
    final HomeDashboardNotifier dashboardNotifier =
        ref.read(homeDashboardProvider.notifier);
    final WatchFaceCustomization customization =
        ref.watch(watchFaceCustomizationProvider);
    final WatchFaceCustomizationNotifier customNotifier =
        ref.read(watchFaceCustomizationProvider.notifier);
    final DateTime now = ref.watch(liveClockProvider);
    final clockService = ref.read(clockServiceProvider);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    final ClockSnapshot snapshot = clockService.buildSnapshot(
      timestamp: now,
      use24HourFormat: dashboard.use24HourFormat,
      showSeconds: dashboard.showSeconds,
      showDate: dashboard.showDate,
      watchFaceName: dashboard.activeWatchFace.name,
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.palette_rounded, color: colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.text('customize_studio'),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  key: const Key('reset_watch_style_button'),
                  onPressed: customNotifier.resetCustomColors,
                  child: Text(l10n.text('reset_style')),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            // Live Watch Face Preview
            Center(
              child: LiveWatchFaceView(
                snapshot: snapshot,
                face: dashboard.activeWatchFace,
                dialDiameter: 184,
                customization: customization,
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 1. Accent & Hands Color Swatches
            Text(
              l10n.text('accent_color'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _ColorSwatchCircle(
                  color: colorScheme.primary,
                  isDefault: true,
                  selected: customization.customAccentColorValue == null,
                  onTap: () => customNotifier.setCustomAccentColor(null),
                ),
                ...WatchFaceCustomization.accentSwatches.map((color) {
                  return _ColorSwatchCircle(
                    color: color,
                    selected:
                        customization.customAccentColorValue == color.toARGB32(),
                    onTap: () => customNotifier.setCustomAccentColor(color),
                  );
                }),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // 2. Dial Background Tint Swatches
            Text(
              l10n.text('dial_color'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _ColorSwatchCircle(
                  color: colorScheme.surfaceContainerHighest,
                  isDefault: true,
                  selected: customization.customDialColorValue == null,
                  onTap: () => customNotifier.setCustomDialColor(null),
                ),
                ...WatchFaceCustomization.dialSwatches.map((color) {
                  return _ColorSwatchCircle(
                    color: color,
                    selected:
                        customization.customDialColorValue == color.toARGB32(),
                    onTap: () => customNotifier.setCustomDialColor(color),
                  );
                }),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // 3. Clock Typography Style
            Text(
              l10n.text('clock_typography'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ClockTypographyStyle.values.map((style) {
                final bool selected = customization.typographyStyle == style;
                return ChoiceChip(
                  label: Text(style.label),
                  selected: selected,
                  onSelected: (_) => customNotifier.setTypographyStyle(style),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),

            // 4. Quick Clock Display Toggles
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.text('show_seconds')),
              value: dashboard.showSeconds,
              onChanged: dashboardNotifier.toggleShowSeconds,
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.text('show_date')),
              value: dashboard.showDate,
              onChanged: dashboardNotifier.toggleShowDate,
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.text('format_24h')),
              value: dashboard.use24HourFormat,
              onChanged: dashboardNotifier.toggle24HourFormat,
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorSwatchCircle extends StatelessWidget {
  const _ColorSwatchCircle({
    required this.color,
    required this.selected,
    required this.onTap,
    this.isDefault = false,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final bool isDefault;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(
            color: selected ? cs.primary : cs.outline,
            width: selected ? 3.2 : 1.4,
          ),
        ),
        child: isDefault
            ? Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: cs.onSurface,
              )
            : selected
                ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                : null,
      ),
    );
  }
}