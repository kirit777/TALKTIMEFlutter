import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';

class AnalogWatchFacePainter extends CustomPainter {
  const AnalogWatchFacePainter({
    required this.snapshot,
    required this.style,
    required this.primaryColor,
    required this.accentColor,
    required this.dialBackgroundColor,
    required this.borderColor,
    required this.textColor,
  });

  final ClockSnapshot snapshot;
  final WatchFaceRenderStyle style;
  final Color primaryColor;
  final Color accentColor;
  final Color dialBackgroundColor;
  final Color borderColor;
  final Color textColor;

  static const List<String> _romanNumerals = [
    'XII',
    'I',
    'II',
    'III',
    'IV',
    'V',
    'VI',
    'VII',
    'VIII',
    'IX',
    'X',
    'XI',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2.0, size.height / 2.0);
    final double radius = math.min(size.width, size.height) / 2.0 - 4.0;
    if (radius <= 14) return;

    switch (style) {
      case WatchFaceRenderStyle.classicDress:
        _paintClassicDress(canvas, center, radius);
        break;
      case WatchFaceRenderStyle.bauhausModern:
        _paintBauhausModern(canvas, center, radius);
        break;
      case WatchFaceRenderStyle.romanHeritage:
        _paintRomanHeritage(canvas, center, radius);
        break;
      case WatchFaceRenderStyle.aviatorPilot:
        _paintAviatorPilot(canvas, center, radius);
        break;
      case WatchFaceRenderStyle.diverSubmariner:
        _paintDiverSubmariner(canvas, center, radius);
        break;
      case WatchFaceRenderStyle.skeletonGear:
        _paintSkeletonGear(canvas, center, radius);
        break;
      case WatchFaceRenderStyle.celestialMoon:
        _paintCelestialMoon(canvas, center, radius);
        break;
      case WatchFaceRenderStyle.racingTachymeter:
        _paintRacingTachymeter(canvas, center, radius);
        break;
      case WatchFaceRenderStyle.artDecoSunburst:
        _paintArtDecoSunburst(canvas, center, radius);
        break;
      case WatchFaceRenderStyle.nordicRegulator:
        _paintNordicRegulator(canvas, center, radius);
        break;
      default:
        _paintClassicDress(canvas, center, radius);
    }
  }

  void _paintBaseDial(
    Canvas canvas,
    Offset center,
    double radius, {
    Color? fillOverride,
    Color? bezelOverride,
    double bezelWidth = 3.2,
  }) {
    final Color baseFill = fillOverride ?? dialBackgroundColor;

    // Outer ambient shadow ring
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Radial horological dial gradient for depth
    final Rect dialRect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(baseFill, Colors.white, 0.08) ?? baseFill,
            baseFill,
            Color.lerp(baseFill, Colors.black, 0.16) ?? baseFill,
          ],
          stops: const [0.0, 0.72, 1.0],
        ).createShader(dialRect),
    );

    // Metallic outer bezel
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = bezelOverride ?? borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = bezelWidth,
    );

    // Inner chamfer highlight
    canvas.drawCircle(
      center,
      radius - bezelWidth * 0.8,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  // 1. Classic Dress
  void _paintClassicDress(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(canvas, center, radius);
    canvas.drawCircle(
      center,
      radius * 0.85,
      Paint()
        ..color = borderColor.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    _paintMinuteTicks(canvas, center, radius, 0.85, 0.93);
    _paintNumerals(
      canvas,
      center,
      radius * 0.67,
      List.generate(12, (i) => i == 0 ? '12' : '$i'),
      radius * 0.145,
    );
    _paintStandardHands(canvas, center, radius);
  }

  // 2. Bauhaus Modern
  void _paintBauhausModern(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(canvas, center, radius, bezelWidth: 2.0);
    for (int i = 0; i < 60; i++) {
      final double angle = (i / 60.0) * 2.0 * math.pi - math.pi / 2.0;
      final bool isHour = i % 5 == 0;
      final bool cardinal = i % 15 == 0;
      final double r1 = radius *
          (cardinal
              ? 0.70
              : isHour
                  ? 0.78
                  : 0.89);
      final double r2 = radius * 0.93;
      canvas.drawLine(
        Offset(center.dx + math.cos(angle) * r1, center.dy + math.sin(angle) * r1),
        Offset(center.dx + math.cos(angle) * r2, center.dy + math.sin(angle) * r2),
        Paint()
          ..color = cardinal
              ? primaryColor
              : isHour
                  ? textColor
                  : textColor.withValues(alpha: 0.35)
          ..strokeWidth = cardinal
              ? 3.6
              : isHour
                  ? 2.0
                  : 1.0
          ..strokeCap = StrokeCap.round,
      );
    }
    _paintStandardHands(canvas, center, radius, hourWidth: 4.2, minuteWidth: 2.6);
  }

  // 3. Roman Heritage
  void _paintRomanHeritage(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(canvas, center, radius, bezelWidth: 3.6);
    canvas.drawCircle(
      center,
      radius * 0.48,
      Paint()
        ..color = borderColor.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    _paintMinuteTicks(canvas, center, radius, 0.87, 0.94);
    _paintNumerals(
      canvas,
      center,
      radius * 0.67,
      _romanNumerals,
      radius * 0.135,
    );
    _paintStandardHands(canvas, center, radius);
  }

  // 4. Aviator Pilot
  void _paintAviatorPilot(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(
      canvas,
      center,
      radius,
      fillOverride: const Color(0xFF0B1120),
      bezelOverride: const Color(0xFF94A3B8),
      bezelWidth: 4.0,
    );
    final Path triangle = Path()
      ..moveTo(center.dx, center.dy - radius * 0.91)
      ..lineTo(center.dx - radius * 0.085, center.dy - radius * 0.75)
      ..lineTo(center.dx + radius * 0.085, center.dy - radius * 0.75)
      ..close();
    canvas.drawPath(triangle, Paint()..color = const Color(0xFFFBBF24));

    final List<String> pilotLabels = [
      '',
      '05',
      '10',
      '15',
      '20',
      '25',
      '30',
      '35',
      '40',
      '45',
      '50',
      '55',
    ];
    _paintNumerals(
      canvas,
      center,
      radius * 0.68,
      pilotLabels,
      radius * 0.135,
      overrideTextColor: Colors.white,
      overrideCardinalColor: const Color(0xFFFBBF24),
    );
    _paintHand(
      canvas: canvas,
      center: center,
      angle: snapshot.hourHandAngle,
      length: radius * 0.50,
      tailLength: radius * 0.12,
      width: 7.5,
      color: Colors.white,
    );
    _paintHand(
      canvas: canvas,
      center: center,
      angle: snapshot.minuteHandAngle,
      length: radius * 0.76,
      tailLength: radius * 0.15,
      width: 4.8,
      color: const Color(0xFF38BDF8),
    );
    if (snapshot.showSeconds) {
      _paintHand(
        canvas: canvas,
        center: center,
        angle: snapshot.secondHandAngle,
        length: radius * 0.85,
        tailLength: radius * 0.22,
        width: 2.0,
        color: const Color(0xFFFBBF24),
      );
    }
    canvas.drawCircle(center, 7.0, Paint()..color = const Color(0xFFFBBF24));
  }

  // 5. Submariner Diver
  void _paintDiverSubmariner(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(
      canvas,
      center,
      radius,
      fillOverride: const Color(0xFF042F2E),
      bezelOverride: const Color(0xFF14B8A6),
      bezelWidth: 7.0,
    );
    for (int i = 0; i < 12; i++) {
      final double angle = (i / 12.0) * 2.0 * math.pi - math.pi / 2.0;
      final Offset pos = Offset(
        center.dx + math.cos(angle) * radius * 0.73,
        center.dy + math.sin(angle) * radius * 0.73,
      );
      if (i == 0) {
        canvas.drawCircle(
          pos,
          radius * 0.08,
          Paint()..color = const Color(0xFF5EEAD4),
        );
      } else if (i % 3 == 0) {
        canvas.drawRect(
          Rect.fromCenter(
            center: pos,
            width: radius * 0.12,
            height: radius * 0.065,
          ),
          Paint()..color = Colors.white,
        );
      } else {
        canvas.drawCircle(pos, radius * 0.048, Paint()..color = Colors.white);
      }
    }
    _paintHand(
      canvas: canvas,
      center: center,
      angle: snapshot.hourHandAngle,
      length: radius * 0.48,
      tailLength: radius * 0.10,
      width: 8.0,
      color: Colors.white,
    );
    _paintHand(
      canvas: canvas,
      center: center,
      angle: snapshot.minuteHandAngle,
      length: radius * 0.74,
      tailLength: radius * 0.14,
      width: 5.0,
      color: const Color(0xFF5EEAD4),
    );
    if (snapshot.showSeconds) {
      _paintHand(
        canvas: canvas,
        center: center,
        angle: snapshot.secondHandAngle,
        length: radius * 0.82,
        tailLength: radius * 0.20,
        width: 2.2,
        color: const Color(0xFFF97316),
      );
    }
    canvas.drawCircle(center, 7.0, Paint()..color = const Color(0xFF5EEAD4));
  }

  // 6. Skeleton Gearwork
  void _paintSkeletonGear(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(canvas, center, radius, bezelWidth: 3.6);
    final Paint gearPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    final Offset gear1 =
        Offset(center.dx - radius * 0.26, center.dy - radius * 0.22);
    final Offset gear2 =
        Offset(center.dx + radius * 0.28, center.dy + radius * 0.24);
    _drawGearWheel(canvas, gear1, radius * 0.25, 12, gearPaint);
    _drawGearWheel(canvas, gear2, radius * 0.21, 10, gearPaint);

    final Paint bridgePaint = Paint()
      ..color = borderColor.withValues(alpha: 0.55)
      ..strokeWidth = 4.5;
    canvas.drawLine(
      Offset(center.dx - radius * 0.76, center.dy),
      Offset(center.dx + radius * 0.76, center.dy),
      bridgePaint,
    );
    _paintMinuteTicks(canvas, center, radius, 0.84, 0.93);
    _paintStandardHands(canvas, center, radius);
  }

  void _drawGearWheel(
    Canvas canvas,
    Offset c,
    double r,
    int teeth,
    Paint paint,
  ) {
    canvas.drawCircle(c, r * 0.75, paint);
    canvas.drawCircle(c, r * 0.30, paint);
    for (int i = 0; i < teeth; i++) {
      final double a = (i / teeth) * 2.0 * math.pi;
      canvas.drawLine(
        Offset(c.dx + math.cos(a) * r * 0.75, c.dy + math.sin(a) * r * 0.75),
        Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r),
        paint,
      );
    }
  }

  // 7. Celestial Starlight
  void _paintCelestialMoon(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(
      canvas,
      center,
      radius,
      fillOverride: const Color(0xFF090D16),
      bezelOverride: const Color(0xFFFBBF24),
      bezelWidth: 3.2,
    );
    canvas.drawCircle(
      center,
      radius * 0.62,
      Paint()
        ..color = const Color(0xFFFBBF24).withValues(alpha: 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    for (int i = 0; i < 12; i++) {
      final double a = (i / 12.0) * 2.0 * math.pi - math.pi / 2.0;
      final Offset p = Offset(
        center.dx + math.cos(a) * radius * 0.78,
        center.dy + math.sin(a) * radius * 0.78,
      );
      canvas.drawCircle(
        p,
        i % 3 == 0 ? 4.5 : 2.5,
        Paint()..color = const Color(0xFFFDE68A),
      );
    }
    _paintHand(
      canvas: canvas,
      center: center,
      angle: snapshot.hourHandAngle,
      length: radius * 0.50,
      tailLength: radius * 0.12,
      width: 5.8,
      color: const Color(0xFFFDE68A),
    );
    _paintHand(
      canvas: canvas,
      center: center,
      angle: snapshot.minuteHandAngle,
      length: radius * 0.75,
      tailLength: radius * 0.15,
      width: 3.8,
      color: Colors.white,
    );
    if (snapshot.showSeconds) {
      _paintHand(
        canvas: canvas,
        center: center,
        angle: snapshot.secondHandAngle,
        length: radius * 0.84,
        tailLength: radius * 0.20,
        width: 1.8,
        color: const Color(0xFF60A5FA),
      );
    }
    canvas.drawCircle(center, 6.0, Paint()..color = const Color(0xFFFBBF24));
  }

  // 8. Racing Tachymeter
  void _paintRacingTachymeter(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(canvas, center, radius, bezelWidth: 5.2);
    final double subR = radius * 0.19;
    final List<Offset> subCenters = [
      Offset(center.dx - radius * 0.38, center.dy),
      Offset(center.dx + radius * 0.38, center.dy),
      Offset(center.dx, center.dy + radius * 0.38),
    ];
    for (final Offset sc in subCenters) {
      canvas.drawCircle(
        sc,
        subR,
        Paint()
          ..color = borderColor.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      canvas.drawLine(
        sc,
        Offset(sc.dx, sc.dy - subR * 0.75),
        Paint()
          ..color = accentColor
          ..strokeWidth = 1.8,
      );
    }
    _paintMinuteTicks(canvas, center, radius, 0.84, 0.94);
    _paintStandardHands(
      canvas,
      center,
      radius,
      secondOverride: const Color(0xFFEF4444),
    );
  }

  // 9. Art Deco Sunburst
  void _paintArtDecoSunburst(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(canvas, center, radius, bezelWidth: 3.4);
    final Paint rayPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.16)
      ..strokeWidth = 1.4;
    for (int i = 0; i < 24; i++) {
      final double a = (i / 24.0) * 2.0 * math.pi;
      canvas.drawLine(
        center,
        Offset(
          center.dx + math.cos(a) * radius * 0.88,
          center.dy + math.sin(a) * radius * 0.88,
        ),
        rayPaint,
      );
    }
    final List<String> decoNumerals = [
      '12',
      '',
      '',
      '3',
      '',
      '',
      '6',
      '',
      '',
      '9',
      '',
      '',
    ];
    _paintNumerals(
      canvas,
      center,
      radius * 0.70,
      decoNumerals,
      radius * 0.18,
    );
    _paintStandardHands(canvas, center, radius);
  }

  // 10. Nordic Regulator
  void _paintNordicRegulator(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(canvas, center, radius, bezelWidth: 3.0);
    _paintMinuteTicks(canvas, center, radius, 0.86, 0.94);

    final Offset hourCenter = Offset(center.dx, center.dy - radius * 0.36);
    final double hourSubR = radius * 0.25;
    canvas.drawCircle(
      hourCenter,
      hourSubR,
      Paint()
        ..color = primaryColor.withValues(alpha: 0.14)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      hourCenter,
      hourSubR,
      Paint()
        ..color = primaryColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    _paintHand(
      canvas: canvas,
      center: hourCenter,
      angle: snapshot.hourHandAngle,
      length: hourSubR * 0.78,
      tailLength: hourSubR * 0.15,
      width: 4.5,
      color: textColor,
    );
    canvas.drawCircle(hourCenter, 4.0, Paint()..color = primaryColor);

    final Offset secCenter = Offset(center.dx, center.dy + radius * 0.38);
    final double secSubR = radius * 0.22;
    canvas.drawCircle(
      secCenter,
      secSubR,
      Paint()
        ..color = borderColor.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    if (snapshot.showSeconds) {
      _paintHand(
        canvas: canvas,
        center: secCenter,
        angle: snapshot.secondHandAngle,
        length: secSubR * 0.82,
        tailLength: secSubR * 0.18,
        width: 2.0,
        color: accentColor,
      );
    }
    canvas.drawCircle(secCenter, 3.5, Paint()..color = accentColor);

    _paintHand(
      canvas: canvas,
      center: center,
      angle: snapshot.minuteHandAngle,
      length: radius * 0.83,
      tailLength: radius * 0.18,
      width: 4.8,
      color: primaryColor,
    );
    canvas.drawCircle(center, 6.5, Paint()..color = primaryColor);
    canvas.drawCircle(center, 2.8, Paint()..color = dialBackgroundColor);
  }

  void _paintMinuteTicks(
    Canvas canvas,
    Offset center,
    double radius,
    double innerFactor,
    double outerFactor,
  ) {
    for (int i = 0; i < 60; i++) {
      final bool isHour = i % 5 == 0;
      final bool isCardinal = i % 15 == 0;
      final double angle = (i / 60.0) * 2.0 * math.pi - math.pi / 2.0;
      final double r1 = radius *
          (isCardinal
              ? innerFactor - 0.05
              : isHour
                  ? innerFactor
                  : innerFactor + 0.03);
      final double r2 = radius * outerFactor;
      canvas.drawLine(
        Offset(center.dx + math.cos(angle) * r1, center.dy + math.sin(angle) * r1),
        Offset(center.dx + math.cos(angle) * r2, center.dy + math.sin(angle) * r2),
        Paint()
          ..color = isCardinal
              ? primaryColor
              : isHour
                  ? textColor
                  : textColor.withValues(alpha: 0.40)
          ..strokeWidth = isCardinal
              ? 3.2
              : isHour
                  ? 2.0
                  : 1.1
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _paintNumerals(
    Canvas canvas,
    Offset center,
    double numeralRadius,
    List<String> labels,
    double fontSize, {
    Color? overrideTextColor,
    Color? overrideCardinalColor,
  }) {
    for (int i = 0; i < labels.length && i < 12; i++) {
      final String label = labels[i];
      if (label.isEmpty) continue;
      final double angle = (i / 12.0) * 2.0 * math.pi - math.pi / 2.0;
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: i % 3 == 0
                ? (overrideCardinalColor ?? primaryColor)
                : (overrideTextColor ?? textColor),
            fontSize: fontSize,
            fontWeight: i % 3 == 0 ? FontWeight.w800 : FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          center.dx + math.cos(angle) * numeralRadius - tp.width / 2.0,
          center.dy + math.sin(angle) * numeralRadius - tp.height / 2.0,
        ),
      );
    }
  }

  void _paintStandardHands(
    Canvas canvas,
    Offset center,
    double radius, {
    double hourWidth = 6.2,
    double minuteWidth = 4.2,
    Color? secondOverride,
  }) {
    _paintHand(
      canvas: canvas,
      center: center,
      angle: snapshot.hourHandAngle,
      length: radius * 0.53,
      tailLength: radius * 0.12,
      width: hourWidth,
      color: textColor,
    );
    _paintHand(
      canvas: canvas,
      center: center,
      angle: snapshot.minuteHandAngle,
      length: radius * 0.76,
      tailLength: radius * 0.15,
      width: minuteWidth,
      color: primaryColor,
    );
    if (snapshot.showSeconds) {
      _paintHand(
        canvas: canvas,
        center: center,
        angle: snapshot.secondHandAngle,
        length: radius * 0.85,
        tailLength: radius * 0.22,
        width: 2.0,
        color: secondOverride ?? accentColor,
      );
    }
    canvas.drawCircle(center, 7.0, Paint()..color = primaryColor);
    canvas.drawCircle(center, 2.8, Paint()..color = dialBackgroundColor);
  }

  void _paintHand({
    required Canvas canvas,
    required Offset center,
    required double angle,
    required double length,
    required double tailLength,
    required double width,
    required Color color,
  }) {
    final double cosA = math.cos(angle);
    final double sinA = math.sin(angle);
    final Offset start =
        Offset(center.dx - cosA * tailLength, center.dy - sinA * tailLength);
    final Offset end =
        Offset(center.dx + cosA * length, center.dy + sinA * length);

    // Subtle elevation shadow beneath hand
    canvas.drawLine(
      start + const Offset(1.5, 2.5),
      end + const Offset(1.5, 2.5),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.28)
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant AnalogWatchFacePainter oldDelegate) {
    return oldDelegate.snapshot.timestamp.second != snapshot.timestamp.second ||
        oldDelegate.snapshot.timestamp.minute != snapshot.timestamp.minute ||
        oldDelegate.snapshot.timestamp.hour != snapshot.timestamp.hour ||
        oldDelegate.snapshot.showSeconds != snapshot.showSeconds ||
        oldDelegate.style != style ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.dialBackgroundColor != dialBackgroundColor;
  }
}