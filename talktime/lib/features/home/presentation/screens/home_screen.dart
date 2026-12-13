import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:talktime/core/constants/app_constants.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/providers/theme_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/clock_engine/presentation/providers/clock_engine_provider.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_customization.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';
import 'package:talktime/features/watch_faces/presentation/providers/wallpaper_provider.dart';
import 'package:talktime/features/watch_faces/presentation/providers/watch_face_customization_provider.dart';
import 'package:talktime/features/watch_faces/widgets/live_watch_face_view.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _showQuickWatchFaceSlider(
    BuildContext context,
    WatchFaceDescriptor activeFace,
    HomeDashboardNotifier dashboardNotifier,
    AppLocalizations l10n,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final ThemeData theme = Theme.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.text('watch_faces'),
                      style: theme.textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        context.push(AppConstants.watchFacesRoute);
                      },
                      child: Text(l10n.text('all_faces')),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 64,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: WatchFaceDescriptor.allFaces.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, index) {
                      final WatchFaceDescriptor face =
                          WatchFaceDescriptor.allFaces[index];
                      final bool selected = face.id == activeFace.id;
                      return ChoiceChip(
                        avatar: Icon(
                          face.isAnalog
                              ? Icons.watch_rounded
                              : Icons.access_time_filled_rounded,
                          size: 16,
                        ),
                        label: Text(face.name),
                        selected: selected,
                        onSelected: (_) {
                          dashboardNotifier.selectWatchFace(face);
                          Navigator.of(sheetContext).pop();
                        },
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
    final DateTime now = ref.watch(liveClockProvider);
    final HomeDashboardState dashboardState = ref.watch(homeDashboardProvider);
    final HomeDashboardNotifier dashboardNotifier =
        ref.read(homeDashboardProvider.notifier);
    final WatchFaceCustomization customization =
        ref.watch(watchFaceCustomizationProvider);
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final WallpaperState wallpaperState = ref.watch(wallpaperProvider);
    final clockService = ref.read(clockServiceProvider);
    final AppLocalizations l10n = ref.watch(l10nProvider);

    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    final ClockSnapshot snapshot = clockService.buildSnapshot(
      timestamp: now,
      use24HourFormat: dashboardState.use24HourFormat,
      showSeconds: dashboardState.showSeconds,
      showDate: dashboardState.showDate,
      watchFaceName: dashboardState.activeWatchFace.name,
    );

    final String activeWallpaperUrl = wallpaperState.selectedImageUrl;
    final bool hasWallpaper =
        wallpaperState.enabled && activeWallpaperUrl.isNotEmpty;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (hasWallpaper) ...[
            Image.network(
              activeWallpaperUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
            Container(
              color: Colors.black.withValues(alpha: wallpaperState.scrimOpacity),
            ),
          ],
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Column(
                children: [
                  // 1. Minimal Top Bar
                  Row(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => dashboardNotifier.speakCurrentTime(now),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: colorScheme.outline,
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.volume_up_rounded,
                                size: 17,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.text('app_title'),
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      _TopCircleAction(
                        tooltip: l10n.text('talking_clock_active'),
                        icon: dashboardState.talkingClockEnabled
                            ? Icons.volume_up_outlined
                            : Icons.volume_off_outlined,
                        iconColor: dashboardState.talkingClockEnabled
                            ? colorScheme.onSurface
                            : colorScheme.onSurfaceVariant,
                        onTap: () => dashboardNotifier.toggleTalkingClock(
                          !dashboardState.talkingClockEnabled,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _TopCircleAction(
                        tooltip: l10n.text('watch_faces'),
                        icon: Icons.grid_view_rounded,
                        iconColor: colorScheme.onSurface,
                        onTap: () => context.push(AppConstants.watchFacesRoute),
                      ),
                      const SizedBox(width: 8),
                      _TopCircleAction(
                        key: const Key('home_settings_button'),
                        tooltip: l10n.text('settings'),
                        icon: Icons.settings_outlined,
                        iconColor: colorScheme.onSurface,
                        onTap: () => context.push(AppConstants.settingsRoute),
                      ),
                    ],
                  ),

                  // 2. Hero Live Watch Face Dial (80 Watch Faces)
                  Expanded(
                    child: Center(
                      child: GestureDetector(
                        key: const Key('hero_clock_card'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (themeState.hapticFeedbackEnabled) {
                            HapticFeedback.mediumImpact();
                          }
                          dashboardNotifier.speakCurrentTime(now);
                        },
                        onLongPress: () {
                          if (themeState.hapticFeedbackEnabled) {
                            HapticFeedback.heavyImpact();
                          }
                          _showQuickWatchFaceSlider(
                            context,
                            dashboardState.activeWatchFace,
                            dashboardNotifier,
                            l10n,
                          );
                        },
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final double maxSide = isLandscape
                                ? (constraints.maxHeight * 0.72)
                                    .clamp(160.0, 260.0)
                                : (constraints.maxWidth * 0.76)
                                    .clamp(210.0, 300.0);

                            return SingleChildScrollView(
                              physics: const NeverScrollableScrollPhysics(),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  LiveWatchFaceView(
                                    snapshot: snapshot,
                                    face: dashboardState.activeWatchFace,
                                    dialDiameter: maxSide,
                                    isFullScreen: true,
                                    customization: customization,
                                  ),
                                  if (dashboardState.showDate) ...[
                                    const SizedBox(height: AppSpacing.md),
                                    Text(
                                      '${snapshot.weekdayText}, ${snapshot.dateText}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        color: hasWallpaper
                                            ? Colors.white
                                            : colorScheme.onSurface,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 6),
                                  Text(
                                    dashboardState.isSpeaking
                                        ? l10n.text('speaking')
                                        : 'Tap dial to hear the time spoken aloud',
                                    style:
                                        theme.textTheme.labelMedium?.copyWith(
                                      color: dashboardState.isSpeaking
                                          ? colorScheme.primary
                                          : colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  // 3. Bottom Two Stadium Pills (Watch Faces + Tools)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Row(
                      children: [
                        Expanded(
                          child: _BottomNavPill(
                            key: const Key('open_watch_faces_button'),
                            icon: Icons.watch_rounded,
                            iconColor: colorScheme.secondary,
                            label: l10n.text('watch_faces'),
                            onTap: () =>
                                context.push(AppConstants.watchFacesRoute),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _BottomNavPill(
                            key: const Key('open_features_hub_button'),
                            icon: Icons.grid_view_rounded,
                            iconColor: colorScheme.primary,
                            label: 'Tools',
                            onTap: () =>
                                context.push(AppConstants.featuresHubRoute),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopCircleAction extends StatelessWidget {
  const _TopCircleAction({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: tooltip,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colorScheme.surface,
            border: Border.all(color: colorScheme.outline, width: 1.2),
          ),
          child: Icon(icon, size: 19, color: iconColor),
        ),
      ),
    );
  }
}

class _BottomNavPill extends StatelessWidget {
  const _BottomNavPill({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colorScheme.outline, width: 1.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(fontSize: 14.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}