import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';

class _StudioAnalogSpec {
  const _StudioAnalogSpec({
    required this.dialFill,
    required this.bezelColor,
    required this.tickColor,
    required this.hourHandColor,
    required this.minuteHandColor,
    required this.secondHandColor,
    this.isSquircle = false,
    this.hasChronoSubDials = false,
    this.hasStarDots = false,
    this.hasPetalArt = false,
    this.bezelWidth = 4.0,
  });

  final Color dialFill;
  final Color bezelColor;
  final Color tickColor;
  final Color hourHandColor;
  final Color minuteHandColor;
  final Color secondHandColor;
  final bool isSquircle;
  final bool hasChronoSubDials;
  final bool hasStarDots;
  final bool hasPetalArt;
  final double bezelWidth;
}

class StudioCollectionAnalogPainter {
  const StudioCollectionAnalogPainter._();

  static const Map<WatchFaceRenderStyle, _StudioAnalogSpec> _specs = {
    WatchFaceRenderStyle.coralChronoRing: _StudioAnalogSpec(
      dialFill: Color(0xFF0A0B0F),
      bezelColor: Color(0xFFF43F5E),
      tickColor: Color(0xFFFB7185),
      hourHandColor: Colors.white,
      minuteHandColor: Colors.white,
      secondHandColor: Color(0xFFF43F5E),
      hasChronoSubDials: true,
      bezelWidth: 4.5,
    ),
    WatchFaceRenderStyle.midnightSilverDial: _StudioAnalogSpec(
      dialFill: Color(0xFF0B152C),
      bezelColor: Color(0xFF64748B),
      tickColor: Color(0xFFE2E8F0),
      hourHandColor: Colors.white,
      minuteHandColor: Color(0xFFCBD5E1),
      secondHandColor: Color(0xFF38BDF8),
    ),
    WatchFaceRenderStyle.cobaltSquircleClassic: _StudioAnalogSpec(
      dialFill: Color(0xFF1E3A8A),
      bezelColor: Color(0xFF60A5FA),
      tickColor: Colors.white,
      hourHandColor: Colors.white,
      minuteHandColor: Colors.white,
      secondHandColor: Color(0xFFFBBF24),
      isSquircle: true,
    ),
    WatchFaceRenderStyle.copperIvoryDress: _StudioAnalogSpec(
      dialFill: Color(0xFFFDF6EC),
      bezelColor: Color(0xFFD97706),
      tickColor: Color(0xFFB45309),
      hourHandColor: Color(0xFF78350F),
      minuteHandColor: Color(0xFFB45309),
      secondHandColor: Color(0xFFDC2626),
    ),
    WatchFaceRenderStyle.tealConstellation: _StudioAnalogSpec(
      dialFill: Color(0xFF06242C),
      bezelColor: Color(0xFF14B8A6),
      tickColor: Color(0xFF5EEAD4),
      hourHandColor: Colors.white,
      minuteHandColor: Color(0xFF2DD4BF),
      secondHandColor: Color(0xFFFBBF24),
      hasStarDots: true,
    ),
    WatchFaceRenderStyle.obsidianGoldSquircle: _StudioAnalogSpec(
      dialFill: Color(0xFF0C0C0E),
      bezelColor: Color(0xFFD4AF37),
      tickColor: Color(0xFFFDE68A),
      hourHandColor: Color(0xFFFDE68A),
      minuteHandColor: Color(0xFFD4AF37),
      secondHandColor: Colors.white,
      isSquircle: true,
    ),
    WatchFaceRenderStyle.pureAlabasterMinimal: _StudioAnalogSpec(
      dialFill: Color(0xFFFAFAFA),
      bezelColor: Color(0xFFD4D4D8),
      tickColor: Color(0xFF27272A),
      hourHandColor: Color(0xFF18181B),
      minuteHandColor: Color(0xFF3F3F46),
      secondHandColor: Color(0xFFEF4444),
    ),
    WatchFaceRenderStyle.monochromePetalArt: _StudioAnalogSpec(
      dialFill: Color(0xFFFFFFFF),
      bezelColor: Color(0xFF18181B),
      tickColor: Color(0xFF18181B),
      hourHandColor: Color(0xFF09090B),
      minuteHandColor: Color(0xFF09090B),
      secondHandColor: Color(0xFFEF4444),
      hasPetalArt: true,
    ),
    WatchFaceRenderStyle.deepOceanGold: _StudioAnalogSpec(
      dialFill: Color(0xFF0A1D42),
      bezelColor: Color(0xFFD4AF37),
      tickColor: Color(0xFFFDE68A),
      hourHandColor: Color(0xFFFDE68A),
      minuteHandColor: Colors.white,
      secondHandColor: Color(0xFFF59E0B),
    ),
    WatchFaceRenderStyle.emeraldForestSquircle: _StudioAnalogSpec(
      dialFill: Color(0xFF052E16),
      bezelColor: Color(0xFF10B981),
      tickColor: Color(0xFF6EE7B7),
      hourHandColor: Colors.white,
      minuteHandColor: Color(0xFF34D399),
      secondHandColor: Color(0xFFFBBF24),
      isSquircle: true,
    ),
    WatchFaceRenderStyle.champagnePeachDial: _StudioAnalogSpec(
      dialFill: Color(0xFFFDE8D7),
      bezelColor: Color(0xFFEA580C),
      tickColor: Color(0xFF7C2D12),
      hourHandColor: Color(0xFF1C1917),
      minuteHandColor: Color(0xFF44403C),
      secondHandColor: Color(0xFFEA580C),
    ),
    WatchFaceRenderStyle.arcticWhiteSquircle: _StudioAnalogSpec(
      dialFill: Color(0xFFF8FAFC),
      bezelColor: Color(0xFF94A3B8),
      tickColor: Color(0xFF334155),
      hourHandColor: Color(0xFF0F172A),
      minuteHandColor: Color(0xFF475569),
      secondHandColor: Color(0xFF2563EB),
      isSquircle: true,
    ),
    WatchFaceRenderStyle.rosePearlElegance: _StudioAnalogSpec(
      dialFill: Color(0xFFFFF7F8),
      bezelColor: Color(0xFFF43F5E),
      tickColor: Color(0xFFBE123C),
      hourHandColor: Color(0xFF881337),
      minuteHandColor: Color(0xFFE11D48),
      secondHandColor: Color(0xFFD97706),
    ),
    WatchFaceRenderStyle.indigoStarfieldDial: _StudioAnalogSpec(
      dialFill: Color(0xFF13112C),
      bezelColor: Color(0xFF6366F1),
      tickColor: Color(0xFFC7D2FE),
      hourHandColor: Colors.white,
      minuteHandColor: Color(0xFFA5B4FC),
      secondHandColor: Color(0xFF38BDF8),
      hasStarDots: true,
    ),
    WatchFaceRenderStyle.amberCharcoalDial: _StudioAnalogSpec(
      dialFill: Color(0xFF171614),
      bezelColor: Color(0xFFF59E0B),
      tickColor: Color(0xFFFBBF24),
      hourHandColor: Color(0xFFFEF3C7),
      minuteHandColor: Color(0xFFF59E0B),
      secondHandColor: Colors.white,
    ),
    WatchFaceRenderStyle.burgundyWineSquircle: _StudioAnalogSpec(
      dialFill: Color(0xFF2A0813),
      bezelColor: Color(0xFFFB7185),
      tickColor: Color(0xFFFECDD3),
      hourHandColor: Colors.white,
      minuteHandColor: Color(0xFFFDA4AF),
      secondHandColor: Color(0xFFFBBF24),
      isSquircle: true,
    ),
    WatchFaceRenderStyle.apricotSunsetDial: _StudioAnalogSpec(
      dialFill: Color(0xFFFED7AA),
      bezelColor: Color(0xFFC2410C),
      tickColor: Color(0xFF431407),
      hourHandColor: Color(0xFF1C1917),
      minuteHandColor: Color(0xFF7C2D12),
      secondHandColor: Color(0xFFDC2626),
    ),
    WatchFaceRenderStyle.stealthGraphiteRound: _StudioAnalogSpec(
      dialFill: Color(0xFF141416),
      bezelColor: Color(0xFF3F3F46),
      tickColor: Color(0xFF71717A),
      hourHandColor: Color(0xFFE4E4E7),
      minuteHandColor: Color(0xFFA1A1AA),
      secondHandColor: Color(0xFF38BDF8),
    ),
    WatchFaceRenderStyle.aquaMintPastel: _StudioAnalogSpec(
      dialFill: Color(0xFF99F6E4),
      bezelColor: Color(0xFF0D9488),
      tickColor: Color(0xFF042F2E),
      hourHandColor: Color(0xFF042F2E),
      minuteHandColor: Color(0xFF115E59),
      secondHandColor: Color(0xFFDC2626),
    ),
    WatchFaceRenderStyle.crimsonCobaltBezel: _StudioAnalogSpec(
      dialFill: Color(0xFF0F2557),
      bezelColor: Color(0xFFEF4444),
      tickColor: Colors.white,
      hourHandColor: Colors.white,
      minuteHandColor: Color(0xFF93C5FD),
      secondHandColor: Color(0xFFEF4444),
      bezelWidth: 5.5,
    ),
  };

  static bool supports(WatchFaceRenderStyle style) => _specs.containsKey(style);

  static void paint({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required ClockSnapshot snapshot,
    required WatchFaceRenderStyle style,
    Color? customAccent,
    Color? customDial,
    bool showHands = true,
  }) {
    final _StudioAnalogSpec? spec = _specs[style];
    if (spec == null) return;

    final Color fill = customDial ?? spec.dialFill;
    final Color bezel = customAccent ?? spec.bezelColor;
    final Color tick = customAccent ?? spec.tickColor;
    final Color minColor = customAccent ?? spec.minuteHandColor;

    if (spec.isSquircle) {
      final Rect rect = Rect.fromCircle(center: center, radius: radius);
      final RRect rrect = RRect.fromRectAndRadius(
        rect,
        Radius.circular(radius * 0.42),
      );
      canvas.drawRRect(
        rrect.shift(const Offset(0, 4)),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.30)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      canvas.drawRRect(rrect, Paint()..color = fill);
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = bezel
          ..style = PaintingStyle.stroke
          ..strokeWidth = spec.bezelWidth,
      );
    } else {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.30)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Color.lerp(fill, Colors.white, 0.10) ?? fill,
              fill,
              Color.lerp(fill, Colors.black, 0.18) ?? fill,
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = bezel
          ..style = PaintingStyle.stroke
          ..strokeWidth = spec.bezelWidth,
      );
    }

    if (spec.hasChronoSubDials) {
      final double subR = radius * 0.18;
      final Paint subPaint = Paint()
        ..color = bezel.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8;
      for (final Offset sc in [
        Offset(center.dx - radius * 0.35, center.dy),
        Offset(center.dx + radius * 0.35, center.dy),
        Offset(center.dx, center.dy + radius * 0.35),
      ]) {
        canvas.drawCircle(sc, subR, subPaint);
        canvas.drawLine(
          sc,
          Offset(sc.dx, sc.dy - subR * 0.72),
          subPaint,
        );
      }
    }

    if (spec.hasStarDots) {
      final Paint starPaint = Paint()..color = Colors.white.withValues(alpha: 0.65);
      for (final Offset p in const [
        Offset(-0.35, -0.30),
        Offset(0.32, -0.36),
        Offset(-0.22, 0.34),
        Offset(0.38, 0.24),
        Offset(0.0, -0.45),
      ]) {
        canvas.drawCircle(
          Offset(center.dx + p.dx * radius, center.dy + p.dy * radius),
          1.8,
          starPaint,
        );
      }
    }

    if (spec.hasPetalArt) {
      final Paint petalPaint = Paint()..color = const Color(0xFF18181B);
      for (int p = 0; p < 4; p++) {
        final double a = (p / 4.0) * 2.0 * math.pi + math.pi / 4.0;
        final Offset petalCenter = Offset(
          center.dx + math.cos(a) * radius * 0.25,
          center.dy + math.sin(a) * radius * 0.25,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: petalCenter,
            width: radius * 0.32,
            height: radius * 0.20,
          ),
          petalPaint,
        );
      }
    }

    // 60 minute ticks + 12 cardinal batons
    final double innerMax = spec.isSquircle ? 0.72 : 0.78;
    final double outerMax = spec.isSquircle ? 0.84 : 0.90;
    for (int i = 0; i < 60; i++) {
      final bool isHour = i % 5 == 0;
      final bool isCardinal = i % 15 == 0;
      final double a = (i / 60.0) * 2.0 * math.pi - math.pi / 2.0;
      final double r1 = radius *
          (isCardinal
              ? innerMax - 0.05
              : isHour
                  ? innerMax
                  : innerMax + 0.04);
      final double r2 = radius * outerMax;
      canvas.drawLine(
        Offset(center.dx + math.cos(a) * r1, center.dy + math.sin(a) * r1),
        Offset(center.dx + math.cos(a) * r2, center.dy + math.sin(a) * r2),
        Paint()
          ..color = isHour ? tick : tick.withValues(alpha: 0.35)
          ..strokeWidth = isCardinal
              ? 3.2
              : isHour
                  ? 2.0
                  : 1.0
          ..strokeCap = StrokeCap.round,
      );
    }

    if (showHands) {
      _drawSingleHand(
        canvas: canvas,
        center: center,
        angle: snapshot.hourHandAngle,
        length: radius * 0.50,
        tail: radius * 0.12,
        width: 5.8,
        color: spec.hourHandColor,
      );
      _drawSingleHand(
        canvas: canvas,
        center: center,
        angle: snapshot.minuteHandAngle,
        length: radius * 0.72,
        tail: radius * 0.14,
        width: 3.8,
        color: minColor,
      );
      if (snapshot.showSeconds) {
        _drawSingleHand(
          canvas: canvas,
          center: center,
          angle: snapshot.secondHandAngle,
          length: radius * 0.80,
          tail: radius * 0.20,
          width: 1.8,
          color: spec.secondHandColor,
        );
      }
      canvas.drawCircle(center, 6.5, Paint()..color = minColor);
      canvas.drawCircle(center, 2.5, Paint()..color = fill);
    }
  }

  static void _drawSingleHand({
    required Canvas canvas,
    required Offset center,
    required double angle,
    required double length,
    required double tail,
    required double width,
    required Color color,
  }) {
    final double cosA = math.cos(angle);
    final double sinA = math.sin(angle);
    canvas.drawLine(
      Offset(center.dx - cosA * tail, center.dy - sinA * tail),
      Offset(center.dx + cosA * length, center.dy + sinA * length),
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }
}