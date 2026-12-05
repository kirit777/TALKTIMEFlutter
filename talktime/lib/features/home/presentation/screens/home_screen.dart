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
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/home/presentation/widgets/hero_clock_card.dart';
import 'package:talktime/features/home/presentation/widgets/watch_face_slider_overlay.dart';
import 'package:talktime/features/watch_faces/presentation/providers/wallpaper_provider.dart';
import 'package:talktime/features/watch_faces/presentation/widgets/wallpaper_picker_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _showFaceSlider = false;

  void _openWallpaperSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const WallpaperPickerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final HomeDashboardState dashboardState = ref.watch(homeDashboardProvider);
    final HomeDashboardNotifier dashboardNotifier =
        ref.read(homeDashboardProvider.notifier);
    final WallpaperState wallpaperState = ref.watch(wallpaperProvider);
    final DateTime now = ref.watch(liveClockProvider);
    final AppLanguage language = ref.watch(localeProvider);
    final AppLocalizations l10n = ref.watch(l10nProvider);

    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool hasWallpaper =
        wallpaperState.enabled && wallpaperState.selectedImageUrl.isNotEmpty;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Semantics(
          header: true,
          child: Text(
            l10n.text('app_title'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              color: hasWallpaper ? Colors.white : colorScheme.onSurface,
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: ActionChip(
              avatar: Text(language.flag, style: const TextStyle(fontSize: 16)),
              label: Text(
                language.nativeName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              onPressed: () => context.push(AppConstants.settingsRoute),
            ),
          ),
          IconButton(
            tooltip: l10n.text('background_photo'),
            icon: Icon(
              Icons.wallpaper_rounded,
              color: hasWallpaper ? Colors.white : colorScheme.onSurface,
            ),
            onPressed: _openWallpaperSheet,
          ),
          IconButton(
            tooltip: l10n.text('settings'),
            icon: Icon(
              Icons.settings_rounded,
              color: hasWallpaper ? Colors.white : colorScheme.onSurface,
            ),
            onPressed: () => context.push(AppConstants.settingsRoute),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Layer 1: Full-Bleed Internet Wallpaper or Horological Gradient
          if (hasWallpaper) ...[
            Image.network(
              wallpaperState.selectedImageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      colorScheme.surface,
                      theme.scaffoldBackgroundColor,
                    ],
                  ),
                ),
              ),
            ),
            Container(
              color: Colors.black.withValues(alpha: wallpaperState.scrimOpacity),
            ),
          ] else
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.15,
                  colors: [
                    colorScheme.surface,
                    theme.scaffoldBackgroundColor,
                  ],
                ),
              ),
            ),

          // Layer 2: Full-Screen Watch Face + Floating Controls
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                children: [
                  Expanded(
                    child: HeroClockCard(
                      key: const Key('hero_clock_card'),
                      now: now,
                      dashboardState: dashboardState,
                      l10n: l10n,
                      hapticEnabled: themeState.hapticFeedbackEnabled,
                      hasWallpaperBackground: hasWallpaper,
                      onTapClock: () => dashboardNotifier.speakCurrentTime(now),
                      onLongPressClock: () {
                        setState(() {
                          _showFaceSlider = true;
                        });
                      },
                      onCycleWatchFace: dashboardNotifier.cycleNextWatchFace,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AccessibleActionButton(
                    key: const Key('speak_time_now_button'),
                    label: dashboardState.isSpeaking
                        ? l10n.text('speaking')
                        : l10n.text('speak_time_now'),
                    icon: Icons.record_voice_over_rounded,
                    isPrimary: true,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () => dashboardNotifier.speakCurrentTime(now),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('open_watch_faces_button'),
                          style: OutlinedButton.styleFrom(
                            backgroundColor:
                                colorScheme.surface.withValues(alpha: 0.86),
                          ),
                          onPressed: () =>
                              context.push(AppConstants.watchFacesRoute),
                          icon: const Icon(Icons.watch_rounded, size: 20),
                          label: Text(
                            l10n.text('watch_faces'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('open_features_hub_button'),
                          style: OutlinedButton.styleFrom(
                            backgroundColor:
                                colorScheme.surface.withValues(alpha: 0.86),
                          ),
                          onPressed: () =>
                              context.push(AppConstants.featuresHubRoute),
                          icon: const Icon(Icons.grid_view_rounded, size: 20),
                          label: Text(
                            l10n.text('features'),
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
          ),

          // Layer 3: Long-Press Watch Face Slider Overlay
          if (_showFaceSlider)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: WatchFaceSliderOverlay(
                activeFace: dashboardState.activeWatchFace,
                l10n: l10n,
                hapticEnabled: themeState.hapticFeedbackEnabled,
                onSelectFace: dashboardNotifier.selectWatchFace,
                onOpenWallpaperPicker: _openWallpaperSheet,
                onClose: () {
                  setState(() {
                    _showFaceSlider = false;
                  });
                },
              ),
            ),
        ],
      ),
    );
  }
}