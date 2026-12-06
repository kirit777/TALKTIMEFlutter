import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/clock_engine/services/clock_service.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_customization.dart';
import 'package:talktime/features/watch_faces/widgets/live_watch_face_view.dart';

class HeroClockCard extends StatelessWidget {
  const HeroClockCard({
    super.key,
    required this.now,
    required this.dashboardState,
    required this.customization,
    required this.l10n,
    required this.hapticEnabled,
    required this.hasWallpaperBackground,
    required this.isLandscape,
    required this.onTapClock,
    required this.onLongPressClock,
  });

  final DateTime now;
  final HomeDashboardState dashboardState;
  final WatchFaceCustomization customization;
  final AppLocalizations l10n;
  final bool hapticEnabled;
  final bool hasWallpaperBackground;
  final bool isLandscape;
  final VoidCallback onTapClock;
  final VoidCallback onLongPressClock;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final ClockSnapshot snapshot = dashboardState.buildClockSnapshot(
      now,
      const SystemClockService(),
    );

    final Color foregroundText =
        hasWallpaperBackground ? Colors.white : colorScheme.onSurfaceVariant;

    return MergeSemantics(
      child: Semantics(
        button: true,
        label: snapshot.accessibleSummary,
        hint: l10n.text('tap_to_speak'),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (hapticEnabled) {
              HapticFeedback.mediumImpact();
            }
            onTapClock();
          },
          onLongPress: () {
            if (hapticEnabled) {
              HapticFeedback.heavyImpact();
            }
            onLongPressClock();
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double maxW = constraints.maxWidth * (isLandscape ? 0.84 : 0.94);
              final double maxH = constraints.maxHeight * (isLandscape ? 0.84 : 0.82);
              final double fullDial =
                  math.min(maxW, maxH).clamp(170.0, 440.0);

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Center(
                      child: LiveWatchFaceView(
                        snapshot: snapshot,
                        face: dashboardState.activeWatchFace,
                        dialDiameter: fullDial,
                        isFullScreen: true,
                        showDigitalReadoutUnderAnalog: !isLandscape,
                        customization: customization,
                      ),
                    ),
                  ),
                  if (snapshot.showDate)
                    Padding(
                      padding: EdgeInsets.only(bottom: isLandscape ? 4.0 : 8.0),
                      child: Text(
                        '${snapshot.weekdayText}, ${snapshot.dateText}',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: (isLandscape
                                ? theme.textTheme.titleMedium
                                : theme.textTheme.titleLarge)
                            ?.copyWith(
                          color: foregroundText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}