import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_customization.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';

class _StudioDigitalSpec {
  const _StudioDigitalSpec({
    required this.bgStart,
    required this.bgEnd,
    required this.borderColor,
    required this.hourColor,
    required this.minuteColor,
    required this.badgeColor,
    this.isRound = false,
    this.isStacked = false,
    this.hasProgressRing = false,
    this.hasLeftBar = false,
    this.isSplitHalf = false,
    this.hasGrid = false,
    this.hasEqualizer = false,
    this.hasBauhausShapes = false,
    this.hasCrescentMoon = false,
  });

  final Color bgStart;
  final Color bgEnd;
  final Color borderColor;
  final Color hourColor;
  final Color minuteColor;
  final Color badgeColor;
  final bool isRound;
  final bool isStacked;
  final bool hasProgressRing;
  final bool hasLeftBar;
  final bool isSplitHalf;
  final bool hasGrid;
  final bool hasEqualizer;
  final bool hasBauhausShapes;
  final bool hasCrescentMoon;
}

class StudioCollectionDigitalFaces {
  const StudioCollectionDigitalFaces._();

  static const Map<WatchFaceRenderStyle, _StudioDigitalSpec> _specs = {
    WatchFaceRenderStyle.crimsonStackRound: _StudioDigitalSpec(
      bgStart: Color(0xFF14151A),
      bgEnd: Color(0xFF090A0D),
      borderColor: Color(0xFF3F3F46),
      hourColor: Colors.white,
      minuteColor: Color(0xFFF43F5E),
      badgeColor: Color(0xFFFB7185),
      isRound: true,
      isStacked: true,
    ),
    WatchFaceRenderStyle.creamCoralBar: _StudioDigitalSpec(
      bgStart: Color(0xFFFAF5EC),
      bgEnd: Color(0xFFF3E8D6),
      borderColor: Color(0xFFE7D5B8),
      hourColor: Color(0xFF18181B),
      minuteColor: Color(0xFF18181B),
      badgeColor: Color(0xFFF43F5E),
      hasLeftBar: true,
    ),
    WatchFaceRenderStyle.emeraldNeonRing: _StudioDigitalSpec(
      bgStart: Color(0xFF06130E),
      bgEnd: Color(0xFF030806),
      borderColor: Color(0xFF10B981),
      hourColor: Colors.white,
      minuteColor: Color(0xFF34D399),
      badgeColor: Color(0xFF10B981),
      isRound: true,
      hasProgressRing: true,
    ),
    WatchFaceRenderStyle.espressoAmberStack: _StudioDigitalSpec(
      bgStart: Color(0xFF1E140C),
      bgEnd: Color(0xFF0D0805),
      borderColor: Color(0xFFD97706),
      hourColor: Color(0xFFFDE68A),
      minuteColor: Color(0xFFF59E0B),
      badgeColor: Color(0xFFFBBF24),
      isStacked: true,
    ),
    WatchFaceRenderStyle.cobaltSplitPanel: _StudioDigitalSpec(
      bgStart: Color(0xFF172554),
      bgEnd: Color(0xFF0F172A),
      borderColor: Color(0xFF3B82F6),
      hourColor: Colors.white,
      minuteColor: Color(0xFF93C5FD),
      badgeColor: Color(0xFF60A5FA),
      isSplitHalf: true,
    ),
    WatchFaceRenderStyle.crimsonEclipseFocus: _StudioDigitalSpec(
      bgStart: Color(0xFF18080D),
      bgEnd: Color(0xFF090305),
      borderColor: Color(0xFFE11D48),
      hourColor: Colors.white,
      minuteColor: Color(0xFFFB7185),
      badgeColor: Color(0xFFF43F5E),
      isRound: true,
    ),
    WatchFaceRenderStyle.icyMintCard: _StudioDigitalSpec(
      bgStart: Color(0xFFCCFBF1),
      bgEnd: Color(0xFF99F6E4),
      borderColor: Color(0xFF14B8A6),
      hourColor: Color(0xFF042F2E),
      minuteColor: Color(0xFF0F766E),
      badgeColor: Color(0xFF0D9488),
    ),
    WatchFaceRenderStyle.crimsonNoirSplit: _StudioDigitalSpec(
      bgStart: Color(0xFF09090B),
      bgEnd: Color(0xFF18181B),
      borderColor: Color(0xFFEF4444),
      hourColor: Colors.white,
      minuteColor: Colors.white,
      badgeColor: Color(0xFFEF4444),
      isSplitHalf: true,
    ),
    WatchFaceRenderStyle.amberArcChronograph: _StudioDigitalSpec(
      bgStart: Color(0xFF171411),
      bgEnd: Color(0xFF0A0908),
      borderColor: Color(0xFFF59E0B),
      hourColor: Colors.white,
      minuteColor: Color(0xFFFBBF24),
      badgeColor: Color(0xFFF59E0B),
      isRound: true,
      hasProgressRing: true,
    ),
    WatchFaceRenderStyle.tealHudBrackets: _StudioDigitalSpec(
      bgStart: Color(0xFF051C21),
      bgEnd: Color(0xFF030D10),
      borderColor: Color(0xFF06B6D4),
      hourColor: Color(0xFF67E8F9),
      minuteColor: Colors.white,
      badgeColor: Color(0xFF22D3EE),
      hasGrid: true,
    ),
    WatchFaceRenderStyle.emeraldSegmentedRing: _StudioDigitalSpec(
      bgStart: Color(0xFF071A14),
      bgEnd: Color(0xFF030B08),
      borderColor: Color(0xFF22C55E),
      hourColor: Colors.white,
      minuteColor: Color(0xFF86EFAC),
      badgeColor: Color(0xFF4ADE80),
      isRound: true,
      hasProgressRing: true,
    ),
    WatchFaceRenderStyle.violetNeonStack: _StudioDigitalSpec(
      bgStart: Color(0xFF1E1035),
      bgEnd: Color(0xFF0B0616),
      borderColor: Color(0xFFA855F7),
      hourColor: Colors.white,
      minuteColor: Color(0xFFD8B4FE),
      badgeColor: Color(0xFFC084FC),
      isStacked: true,
    ),
    WatchFaceRenderStyle.limeMatrixFrame: _StudioDigitalSpec(
      bgStart: Color(0xFF111809),
      bgEnd: Color(0xFF070A04),
      borderColor: Color(0xFF84CC16),
      hourColor: Color(0xFFBEF264),
      minuteColor: Colors.white,
      badgeColor: Color(0xFFA3E635),
    ),
    WatchFaceRenderStyle.navyBlueprintGrid: _StudioDigitalSpec(
      bgStart: Color(0xFF0F2347),
      bgEnd: Color(0xFF081226),
      borderColor: Color(0xFF38BDF8),
      hourColor: Colors.white,
      minuteColor: Color(0xFF7DD3FC),
      badgeColor: Color(0xFF38BDF8),
      hasGrid: true,
    ),
    WatchFaceRenderStyle.sageRetroLcd: _StudioDigitalSpec(
      bgStart: Color(0xFFCBD5C0),
      bgEnd: Color(0xFFB5C4A8),
      borderColor: Color(0xFF4D5D42),
      hourColor: Color(0xFF1C2418),
      minuteColor: Color(0xFF1C2418),
      badgeColor: Color(0xFF36452E),
    ),
    WatchFaceRenderStyle.magentaNeonBox: _StudioDigitalSpec(
      bgStart: Color(0xFF160718),
      bgEnd: Color(0xFF09030B),
      borderColor: Color(0xFFEC4899),
      hourColor: Colors.white,
      minuteColor: Color(0xFFF9A8D4),
      badgeColor: Color(0xFFF472B6),
    ),
    WatchFaceRenderStyle.indigoEqualizerBars: _StudioDigitalSpec(
      bgStart: Color(0xFF131638),
      bgEnd: Color(0xFF090B1E),
      borderColor: Color(0xFF6366F1),
      hourColor: Colors.white,
      minuteColor: Color(0xFFA5B4FC),
      badgeColor: Color(0xFF818CF8),
      hasEqualizer: true,
    ),
    WatchFaceRenderStyle.solarFlameRing: _StudioDigitalSpec(
      bgStart: Color(0xFF120C08),
      bgEnd: Color(0xFF070504),
      borderColor: Color(0xFFF97316),
      hourColor: Colors.white,
      minuteColor: Color(0xFFFDBA74),
      badgeColor: Color(0xFFFB923C),
      isRound: true,
      hasProgressRing: true,
    ),
    WatchFaceRenderStyle.bauhausGeometricCard: _StudioDigitalSpec(
      bgStart: Color(0xFFFFFFFF),
      bgEnd: Color(0xFFF4F4F5),
      borderColor: Color(0xFFD4D4D8),
      hourColor: Color(0xFF18181B),
      minuteColor: Color(0xFF18181B),
      badgeColor: Color(0xFFEF4444),
      hasBauhausShapes: true,
    ),
    WatchFaceRenderStyle.goldenCrescentMoon: _StudioDigitalSpec(
      bgStart: Color(0xFF0D0B07),
      bgEnd: Color(0xFF050403),
      borderColor: Color(0xFFD4AF37),
      hourColor: Color(0xFFFDE68A),
      minuteColor: Colors.white,
      badgeColor: Color(0xFFD4AF37),
      isRound: true,
      hasCrescentMoon: true,
    ),
  };

  static bool supports(WatchFaceRenderStyle style) => _specs.containsKey(style);

  static Widget build({
    required ClockSnapshot snapshot,
    required WatchFaceRenderStyle style,
    required bool isFullScreen,
    required WatchFaceCustomization customization,
    bool backdropOnly = false,
  }) {
    final _StudioDigitalSpec spec = _specs[style]!;
    final double size = isFullScreen ? 290.0 : 204.0;
    final Color activeBorder = customization.customAccentColor ?? spec.borderColor;
    final Color activeBgStart = customization.customDialColor ?? spec.bgStart;
    final Color activeBgEnd = customization.customDialColor ?? spec.bgEnd;
    final Color activeMinute = customization.customAccentColor ?? spec.minuteColor;

    final List<String> parts = snapshot.digitalMainText.split(':');
    final String hours = parts.first.padLeft(2, '0');
    final String mins = parts.length > 1 ? parts[1] : '00';

    return Container(
      width: size,
      height: spec.isRound ? size : size * 0.86,
      decoration: BoxDecoration(
        shape: spec.isRound ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: spec.isRound ? null : BorderRadius.circular(size * 0.22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [activeBgStart, activeBgEnd],
        ),
        border: Border.all(color: activeBorder, width: 3.0),
        boxShadow: [
          BoxShadow(
            color: activeBorder.withValues(alpha: 0.22),
            blurRadius: 16,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (spec.hasProgressRing)
            CustomPaint(
              painter: _ProgressRingPainter(
                accent: activeBorder,
                progress: snapshot.timestamp.second / 60.0,
              ),
            ),
          if (spec.isSplitHalf)
            Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.46,
                heightFactor: 1.0,
                child: Container(
                  color: activeBorder.withValues(alpha: 0.85),
                ),
              ),
            ),
          if (spec.hasLeftBar)
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 8,
                margin: const EdgeInsets.symmetric(vertical: 22, horizontal: 14),
                decoration: BoxDecoration(
                  color: activeBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          if (spec.hasGrid)
            CustomPaint(
              painter: _BlueprintGridPainter(
                color: activeBorder.withValues(alpha: 0.16),
              ),
            ),
          if (spec.hasEqualizer)
            CustomPaint(
              painter: _EqualizerBarsPainter(
                color: activeBorder.withValues(alpha: 0.35),
              ),
            ),
          if (spec.hasCrescentMoon)
            CustomPaint(
              painter: _CrescentMoonPainter(
                color: activeBorder.withValues(alpha: 0.32),
              ),
            ),
          if (!backdropOnly)
            Padding(
              padding: EdgeInsets.all(size * 0.11),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (spec.hasBauhausShapes) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: size * 0.12,
                          height: size * 0.12,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFEF4444),
                          ),
                        ),
                        const SizedBox(width: 10),
                        CustomPaint(
                          size: Size(size * 0.13, size * 0.12),
                          painter: const _BlueTrianglePainter(),
                        ),
                      ],
                    ),
                    SizedBox(height: size * 0.04),
                  ] else ...[
                    Text(
                      snapshot.weekdayText.substring(0, 3).toUpperCase(),
                      style: TextStyle(
                        color: spec.badgeColor,
                        fontSize: size * 0.055,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                    SizedBox(height: size * 0.02),
                  ],
                  if (spec.isStacked) ...[
                    Text(
                      hours,
                      style: customization.typographyStyle.applyTo(
                        TextStyle(
                          fontSize: size * 0.25,
                          height: 0.94,
                          fontWeight: FontWeight.w900,
                          color: spec.hourColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    Text(
                      mins,
                      style: customization.typographyStyle.applyTo(
                        TextStyle(
                          fontSize: size * 0.25,
                          height: 0.94,
                          fontWeight: FontWeight.w900,
                          color: activeMinute,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ] else
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            hours,
                            style: customization.typographyStyle.applyTo(
                              TextStyle(
                                fontSize: size * 0.24,
                                fontWeight: FontWeight.w800,
                                color: spec.hourColor,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          Text(
                            ':',
                            style: TextStyle(
                              fontSize: size * 0.22,
                              fontWeight: FontWeight.w800,
                              color: activeMinute,
                            ),
                          ),
                          Text(
                            mins,
                            style: customization.typographyStyle.applyTo(
                              TextStyle(
                                fontSize: size * 0.24,
                                fontWeight: FontWeight.w800,
                                color: activeMinute,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(height: size * 0.02),
                  Text(
                    snapshot.periodLabel,
                    style: TextStyle(
                      color: spec.badgeColor,
                      fontSize: size * 0.052,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.accent,
    required this.progress,
  });

  final Color accent;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double r = math.min(size.width, size.height) / 2 - 12;
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..color = accent.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.08, 1.0),
      false,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) =>
      oldDelegate.accent != accent || oldDelegate.progress != progress;
}

class _BlueprintGridPainter extends CustomPainter {
  const _BlueprintGridPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = color
      ..strokeWidth = 1.0;
    const double step = 20.0;
    for (double x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant _BlueprintGridPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _EqualizerBarsPainter extends CustomPainter {
  const _EqualizerBarsPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint bar = Paint()..color = color;
    const List<double> heights = [0.22, 0.36, 0.28, 0.42, 0.30, 0.20];
    final double barW = size.width / (heights.length * 2.2);
    for (int i = 0; i < heights.length; i++) {
      final double h = size.height * heights[i];
      final double x = size.width * 0.16 + i * barW * 1.8;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, size.height - h - 12, barW, h),
          const Radius.circular(4),
        ),
        bar,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EqualizerBarsPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _BlueTrianglePainter extends CustomPainter {
  const _BlueTrianglePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF2563EB));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CrescentMoonPainter extends CustomPainter {
  const _CrescentMoonPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width * 0.32, size.height * 0.48);
    final double r = size.width * 0.26;
    final Path moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: c, radius: r)),
      Path()
        ..addOval(
          Rect.fromCircle(
            center: Offset(c.dx + r * 0.42, c.dy - r * 0.12),
            radius: r * 0.85,
          ),
        ),
    );
    canvas.drawPath(moon, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _CrescentMoonPainter oldDelegate) =>
      oldDelegate.color != color;
}