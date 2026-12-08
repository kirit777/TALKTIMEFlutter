import 'package:flutter/material.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_customization.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';
import 'package:talktime/features/watch_faces/widgets/analog_watch_face_painter.dart';
import 'package:talktime/features/watch_faces/widgets/painters/digital_watch_faces.dart';

class LiveWatchFaceView extends StatelessWidget {
  const LiveWatchFaceView({
    super.key,
    required this.snapshot,
    required this.face,
    this.dialDiameter = 280.0,
    this.showDigitalReadoutUnderAnalog = true,
    this.isFullScreen = false,
    this.showHands = true,
    this.backdropOnly = false,
    this.customization = const WatchFaceCustomization(
      favoriteIds: {},
      typographyStyle: ClockTypographyStyle.modern,
    ),
  });

  final ClockSnapshot snapshot;
  final WatchFaceDescriptor face;
  final double dialDiameter;
  final bool showDigitalReadoutUnderAnalog;
  final bool isFullScreen;
  final bool showHands;
  final bool backdropOnly;
  final WatchFaceCustomization customization;

  @override
  Widget build(BuildContext context) {
    if (face.isAnalog) {
      return _buildAnalogDial(context);
    }
    return DigitalWatchFaceRenderer(
      snapshot: snapshot,
      style: face.renderStyle,
      isFullScreen: isFullScreen,
      backdropOnly: backdropOnly,
      customization: customization,
    );
  }

  Widget _buildAnalogDial(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: dialDiameter,
          height: dialDiameter,
          child: CustomPaint(
            painter: AnalogWatchFacePainter(
              snapshot: snapshot,
              style: face.renderStyle,
              primaryColor:
                  customization.customAccentColor ?? colorScheme.primary,
              accentColor: colorScheme.secondary,
              dialBackgroundColor:
                  colorScheme.surfaceContainerHighest.withValues(alpha: 0.90),
              borderColor: colorScheme.outline,
              textColor: colorScheme.onSurface,
              customAccentOverride: customization.customAccentColor,
              customDialOverride: customization.customDialColor,
              showHands: showHands,
            ),
          ),
        ),
        if (showDigitalReadoutUnderAnalog) ...[
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs + 2,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surface.withValues(alpha: 0.86),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colorScheme.outline),
            ),
            child: Text(
              '${snapshot.digitalMainText}${snapshot.showSeconds ? snapshot.secondsText : ''} ${snapshot.periodLabel}',
              style: customization.typographyStyle.applyTo(
                theme.textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}