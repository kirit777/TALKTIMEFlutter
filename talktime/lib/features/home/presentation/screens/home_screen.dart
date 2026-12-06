import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:talktime/core/constants/app_constants.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/providers/theme_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/core/widgets/liquid_glass_button.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/home/presentation/widgets/hero_clock_card.dart';
import 'package:talktime/features/home/presentation/widgets/watch_face_slider_overlay.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_customization.dart';
import 'package:talktime/features/watch_faces/presentation/providers/wallpaper_provider.dart';
import 'package:talktime/features/watch_faces/presentation/providers/watch_face_customization_provider.dart';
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

  void _cycleThemeMode(
    ThemeSettingsState themeState,
    ThemeSettingsNotifier themeNotifier,
  ) {
    final ThemeMode nextMode;
    switch (themeState.themeMode) {
      case ThemeMode.system:
        nextMode = ThemeMode.light;
        break;
      case ThemeMode.light:
        nextMode = ThemeMode.dark;
        break;
      case ThemeMode.dark:
        nextMode = ThemeMode.system;
        break;
    }
    themeNotifier.setThemeMode(nextMode);
  }

  IconData _themeIconFor(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return Icons.light_mode_rounded;
      case ThemeMode.dark:
        return Icons.dark_mode_rounded;
      case ThemeMode.system:
        return Icons.brightness_auto_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final ThemeSettingsNotifier themeNotifier =
        ref.read(themeSettingsProvider.notifier);
    final HomeDashboardState dashboardState = ref.watch(homeDashboardProvider);
    final HomeDashboardNotifier dashboardNotifier =
        ref.read(homeDashboardProvider.notifier);
    final WatchFaceCustomization customization =
        ref.watch(watchFaceCustomizationProvider);
    final WallpaperState wallpaperState = ref.watch(wallpaperProvider);
    final DateTime now = ref.watch(liveClockProvider);
    final AppLocalizations l10n = ref.watch(l10nProvider);

    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool hasWallpaper =
        wallpaperState.enabled && wallpaperState.selectedImageUrl.isNotEmpty;
    final bool isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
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

          // Layer 2: Full-Screen Edge-to-Edge Watch Face (Tap to Speak, Long-Press for Faces)
          SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                isLandscape ? AppSpacing.xs : 64.0,
                AppSpacing.md,
                isLandscape ? AppSpacing.xs : 76.0,
              ),
              child: HeroClockCard(
                key: const Key('hero_clock_card'),
                now: now,
                dashboardState: dashboardState,
                customization: customization,
                l10n: l10n,
                hapticEnabled: themeState.hapticFeedbackEnabled,
                hasWallpaperBackground: hasWallpaper,
                isLandscape: isLandscape,
                onTapClock: () => dashboardNotifier.speakCurrentTime(now),
                onLongPressClock: () {
                  setState(() {
                    _showFaceSlider = true;
                  });
                },
              ),
            ),
          ),

          // Layer 3: Top-Right Liquid Glass Action Icons (Theme, Background Image, Settings)
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LiquidGlassIconButton(
                      key: const Key('home_theme_toggle_button'),
                      icon: _themeIconFor(themeState.themeMode),
                      tooltip: l10n.text('switch_theme'),
                      isDarkBackground: hasWallpaper,
                      enableHaptics: themeState.hapticFeedbackEnabled,
                      onPressed: () =>
                          _cycleThemeMode(themeState, themeNotifier),
                    ),
                    const SizedBox(width: 10),
                    LiquidGlassIconButton(
                      key: const Key('home_wallpaper_button'),
                      icon: Icons.wallpaper_rounded,
                      tooltip: l10n.text('background_photo'),
                      isDarkBackground: hasWallpaper,
                      enableHaptics: themeState.hapticFeedbackEnabled,
                      onPressed: _openWallpaperSheet,
                    ),
                    const SizedBox(width: 10),
                    LiquidGlassIconButton(
                      key: const Key('home_settings_button'),
                      icon: Icons.settings_rounded,
                      tooltip: l10n.text('settings'),
                      isDarkBackground: hasWallpaper,
                      enableHaptics: themeState.hapticFeedbackEnabled,
                      onPressed: () => context.push(AppConstants.settingsRoute),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Layer 4: Bottom Liquid Glass Icon-Only Buttons (Watch Faces & Features)
          if (!_showFaceSlider)
            SafeArea(
              child: Align(
                alignment: isLandscape
                    ? Alignment.bottomRight
                    : Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    mainAxisSize:
                        isLandscape ? MainAxisSize.min : MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      LiquidGlassIconButton(
                        key: const Key('open_watch_faces_button'),
                        icon: Icons.watch_rounded,
                        tooltip: l10n.text('watch_faces'),
                        isDarkBackground: hasWallpaper,
                        enableHaptics: themeState.hapticFeedbackEnabled,
                        isPill: true,
                        pillWidth: isLandscape ? 64.0 : 88.0,
                        size: 54.0,
                        iconSize: 26.0,
                        onPressed: () =>
                            context.push(AppConstants.watchFacesRoute),
                      ),
                      const SizedBox(width: 16),
                      LiquidGlassIconButton(
                        key: const Key('open_features_hub_button'),
                        icon: Icons.grid_view_rounded,
                        tooltip: l10n.text('features'),
                        isDarkBackground: hasWallpaper,
                        enableHaptics: themeState.hapticFeedbackEnabled,
                        isPill: true,
                        pillWidth: isLandscape ? 64.0 : 88.0,
                        size: 54.0,
                        iconSize: 26.0,
                        onPressed: () =>
                            context.push(AppConstants.featuresHubRoute),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Layer 5: Long-Press Watch Face Slider Overlay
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