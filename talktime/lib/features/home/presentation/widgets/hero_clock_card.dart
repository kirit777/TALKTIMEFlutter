import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/clock_engine/services/clock_service.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/watch_faces/widgets/live_watch_face_view.dart';

class HeroClockCard extends StatelessWidget {
  const HeroClockCard({
    super.key,
    required this.now,
    required this.dashboardState,
    required this.l10n,
    required this.hapticEnabled,
    required this.hasWallpaperBackground,
    required this.onTapClock,
    required this.onLongPressClock,
    this.onCycleWatchFace,
  });

  final DateTime now;
  final HomeDashboardState dashboardState;
  final AppLocalizations l10n;
  final bool hapticEnabled;
  final bool hasWallpaperBackground;
  final VoidCallback onTapClock;
  final VoidCallback onLongPressClock;
  final VoidCallback? onCycleWatchFace;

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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Status & Active Face Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: onCycleWatchFace == null
                          ? null
                          : () {
                              if (hapticEnabled) {
                                HapticFeedback.selectionClick();
                              }
                              onCycleWatchFace!();
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surface.withValues(alpha: 0.84),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: colorScheme.primary.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.watch_rounded,
                              size: 16,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                dashboardState.activeWatchFace.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (onCycleWatchFace != null) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.swap_horiz_rounded,
                                size: 16,
                                color: colorScheme.primary,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: dashboardState.isSpeaking
                            ? colorScheme.primary
                            : colorScheme.surface.withValues(alpha: 0.84),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colorScheme.outline),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            dashboardState.isSpeaking
                                ? Icons.graphic_eq_rounded
                                : Icons.touch_app_rounded,
                            size: 16,
                            color: dashboardState.isSpeaking
                                ? colorScheme.onPrimary
                                : colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              dashboardState.isSpeaking
                                  ? l10n.text('speaking')
                                  : l10n.text('tap_to_speak'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: dashboardState.isSpeaking
                                    ? colorScheme.onPrimary
                                    : colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Full-Screen Expanding Centerpiece Watch Face
              Expanded(
                child: Center(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final double availableW = constraints.maxWidth * 0.92;
                      final double availableH = constraints.maxHeight * 0.78;
                      final double fullDial =
                          math.min(availableW, availableH).clamp(180.0, 420.0);

                      return LiveWatchFaceView(
                        snapshot: snapshot,
                        face: dashboardState.activeWatchFace,
                        dialDiameter: fullDial,
                        isFullScreen: true,
                      );
                    },
                  ),
                ),
              ),

              // Date, Weekday & Timezone Readout
              Column(
                children: [
                  if (snapshot.showDate)
                    Text(
                      '${snapshot.weekdayText}, ${snapshot.dateText}',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: foregroundText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    snapshot.timeZoneSummary,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: foregroundText.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}