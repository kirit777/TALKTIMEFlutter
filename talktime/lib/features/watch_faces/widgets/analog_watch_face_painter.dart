import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';
import 'package:talktime/features/watch_faces/widgets/painters/smartwatch_analog_painter.dart';
import 'package:talktime/features/watch_faces/widgets/painters/studio_collection_analog_painter.dart';

class AnalogWatchFacePainter extends CustomPainter {
  const AnalogWatchFacePainter({
    required this.snapshot,
    required this.style,
    required this.primaryColor,
    required this.accentColor,
    required this.dialBackgroundColor,
    required this.borderColor,
    required this.textColor,
    this.customAccentOverride,
    this.customDialOverride,
    this.showHands = true,
  });

  final ClockSnapshot snapshot;
  final WatchFaceRenderStyle style;
  final Color primaryColor;
  final Color accentColor;
  final Color dialBackgroundColor;
  final Color borderColor;
  final Color textColor;
  final Color? customAccentOverride;
  final Color? customDialOverride;
  final bool showHands;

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

    if (SmartwatchAnalogPainter.supports(style)) {
      SmartwatchAnalogPainter.paint(
        canvas: canvas,
        center: center,
        radius: radius,
        snapshot: snapshot,
        style: style,
        customAccent: customAccentOverride,
        customDial: customDialOverride,
        showHands: showHands,
      );
      return;
    }

    if (StudioCollectionAnalogPainter.supports(style)) {
      StudioCollectionAnalogPainter.paint(
        canvas: canvas,
        center: center,
        radius: radius,
        snapshot: snapshot,
        style: style,
        customAccent: customAccentOverride,
        customDial: customDialOverride,
        showHands: showHands,
      );
      return;
    }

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
    double bezelWidth = 4.2,
  }) {
    final Color baseFill = customDialOverride ?? fillOverride ?? dialBackgroundColor;
    final Color activeBezel = customAccentOverride ?? bezelOverride ?? borderColor;
    final Rect dialRect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.32)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(baseFill, Colors.white, 0.12) ?? baseFill,
            baseFill,
            Color.lerp(baseFill, Colors.black, 0.22) ?? baseFill,
          ],
          stops: const [0.0, 0.68, 1.0],
        ).createShader(dialRect),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = SweepGradient(
          colors: [
            activeBezel,
            Color.lerp(activeBezel, Colors.white, 0.45) ?? activeBezel,
            activeBezel,
            Color.lerp(activeBezel, Colors.black, 0.35) ?? activeBezel,
            activeBezel,
          ],
        ).createShader(dialRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = bezelWidth,
    );

    canvas.drawCircle(
      center,
      radius * 0.91,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  void _paintClassicDress(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(canvas, center, radius);
    canvas.drawCircle(
      center,
      radius * 0.84,
      Paint()
        ..color = borderColor.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    _paintMinuteTicks(canvas, center, radius, 0.84, 0.92);
    _paintNumerals(
      canvas,
      center,
      radius * 0.67,
      List.generate(12, (i) => i == 0 ? '12' : '$i'),
      radius * 0.145,
    );
    _paintDateAperture(canvas, center, radius, textColor);
    if (showHands) {
      _paintTaperedHands(canvas, center, radius, textColor, primaryColor);
    }
  }

  void _paintBauhausModern(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(canvas, center, radius, bezelWidth: 3.0);
    for (int i = 0; i < 60; i++) {
      final double angle = (i / 60.0) * 2.0 * math.pi - math.pi / 2.0;
      final bool isHour = i % 5 == 0;
      final bool cardinal = i % 15 == 0;
      final double r1 = radius * (cardinal ? 0.68 : isHour ? 0.77 : 0.88);
      final double r2 = radius * 0.92;
      canvas.drawLine(
        Offset(center.dx + math.cos(angle) * r1, center.dy + math.sin(angle) * r1),
        Offset(center.dx + math.cos(angle) * r2, center.dy + math.sin(angle) * r2),
        Paint()
          ..color = cardinal ? primaryColor : isHour ? textColor : textColor.withValues(alpha: 0.35)
          ..strokeWidth = cardinal ? 3.8 : isHour ? 2.2 : 1.0
          ..strokeCap = StrokeCap.round,
      );
    }
    if (showHands) {
      _paintTaperedHands(canvas, center, radius, textColor, primaryColor);
    }
  }

  void _paintRomanHeritage(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(canvas, center, radius, bezelWidth: 4.5);
    canvas.drawCircle(
      center,
      radius * 0.48,
      Paint()
        ..color = borderColor.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    _paintMinuteTicks(canvas, center, radius, 0.86, 0.93);
    _paintNumerals(canvas, center, radius * 0.67, _romanNumerals, radius * 0.135);
    if (showHands) {
      _paintTaperedHands(canvas, center, radius, textColor, primaryColor);
    }
  }

  void _paintAviatorPilot(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(
      canvas,
      center,
      radius,
      fillOverride: const Color(0xFF0B1120),
      bezelOverride: const Color(0xFF94A3B8),
      bezelWidth: 4.5,
    );
    final Path triangle = Path()
      ..moveTo(center.dx, center.dy - radius * 0.90)
      ..lineTo(center.dx - radius * 0.085, center.dy - radius * 0.74)
      ..lineTo(center.dx + radius * 0.085, center.dy - radius * 0.74)
      ..close();
    canvas.drawPath(triangle, Paint()..color = const Color(0xFFFBBF24));

    const List<String> pilotLabels = [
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
    if (showHands) {
      _paintTaperedHands(
        canvas,
        center,
        radius,
        Colors.white,
        const Color(0xFF38BDF8),
        secondOverride: const Color(0xFFFBBF24),
      );
    }
  }

  void _paintDiverSubmariner(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(
      canvas,
      center,
      radius,
      fillOverride: const Color(0xFF042F2E),
      bezelOverride: const Color(0xFF14B8A6),
      bezelWidth: 7.5,
    );
    for (int i = 0; i < 60; i++) {
      final double a = (i / 60.0) * 2.0 * math.pi - math.pi / 2.0;
      if (i % 5 == 0) {
        final int hourIdx = i ~/ 5;
        final Offset pos = Offset(
          center.dx + math.cos(a) * radius * 0.73,
          center.dy + math.sin(a) * radius * 0.73,
        );
        if (hourIdx == 0) {
          final Path p = Path()
            ..moveTo(pos.dx, pos.dy + radius * 0.08)
            ..lineTo(pos.dx - radius * 0.07, pos.dy - radius * 0.06)
            ..lineTo(pos.dx + radius * 0.07, pos.dy - radius * 0.06)
            ..close();
          canvas.drawPath(p, Paint()..color = const Color(0xFF5EEAD4));
        } else if (hourIdx % 3 == 0) {
          canvas.drawRect(
            Rect.fromCenter(center: pos, width: radius * 0.12, height: radius * 0.06),
            Paint()..color = Colors.white,
          );
        } else {
          canvas.drawCircle(pos, radius * 0.048, Paint()..color = Colors.white);
        }
      }
    }
    if (showHands) {
      _paintTaperedHands(
        canvas,
        center,
        radius,
        Colors.white,
        const Color(0xFF5EEAD4),
        secondOverride: const Color(0xFFF97316),
      );
    }
  }

  void _paintSkeletonGear(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(canvas, center, radius, bezelWidth: 4.0);
    final Paint gearPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    _drawGearWheel(canvas, Offset(center.dx - radius * 0.25, center.dy - radius * 0.22), radius * 0.26, 14, gearPaint);
    _drawGearWheel(canvas, Offset(center.dx + radius * 0.26, center.dy + radius * 0.22), radius * 0.22, 12, gearPaint);
    _drawGearWheel(canvas, Offset(center.dx - radius * 0.20, center.dy + radius * 0.28), radius * 0.16, 10, gearPaint);
    _paintMinuteTicks(canvas, center, radius, 0.84, 0.92);
    if (showHands) {
      _paintTaperedHands(canvas, center, radius, textColor, primaryColor);
    }
  }

  void _drawGearWheel(Canvas canvas, Offset c, double r, int teeth, Paint paint) {
    canvas.drawCircle(c, r * 0.74, paint);
    canvas.drawCircle(c, r * 0.30, paint);
    for (int i = 0; i < 4; i++) {
      final double a = (i / 4.0) * math.pi;
      canvas.drawLine(
        Offset(c.dx + math.cos(a) * r * 0.30, c.dy + math.sin(a) * r * 0.30),
        Offset(c.dx - math.cos(a) * r * 0.30, c.dy - math.sin(a) * r * 0.30),
        paint,
      );
    }
    for (int i = 0; i < teeth; i++) {
      final double a = (i / teeth) * 2.0 * math.pi;
      canvas.drawLine(
        Offset(c.dx + math.cos(a) * r * 0.74, c.dy + math.sin(a) * r * 0.74),
        Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r),
        paint,
      );
    }
  }

  void _paintCelestialMoon(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(
      canvas,
      center,
      radius,
      fillOverride: const Color(0xFF090D16),
      bezelOverride: const Color(0xFFFBBF24),
      bezelWidth: 3.8,
    );
    canvas.drawCircle(
      center,
      radius * 0.62,
      Paint()
        ..color = const Color(0xFFFBBF24).withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    for (int i = 0; i < 12; i++) {
      final double a = (i / 12.0) * 2.0 * math.pi - math.pi / 2.0;
      canvas.drawCircle(
        Offset(center.dx + math.cos(a) * radius * 0.78, center.dy + math.sin(a) * radius * 0.78),
        i % 3 == 0 ? 4.8 : 2.6,
        Paint()..color = const Color(0xFFFDE68A),
      );
    }
    if (showHands) {
      _paintTaperedHands(
        canvas,
        center,
        radius,
        const Color(0xFFFDE68A),
        Colors.white,
        secondOverride: const Color(0xFF60A5FA),
      );
    }
  }

  void _paintRacingTachymeter(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(canvas, center, radius, bezelWidth: 5.5);
    final double subR = radius * 0.20;
    for (final Offset sc in [
      Offset(center.dx - radius * 0.37, center.dy),
      Offset(center.dx + radius * 0.37, center.dy),
      Offset(center.dx, center.dy + radius * 0.37),
    ]) {
      canvas.drawCircle(
        sc,
        subR,
        Paint()
          ..color = borderColor.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      for (int t = 0; t < 12; t++) {
        final double a = (t / 12.0) * 2.0 * math.pi;
        canvas.drawLine(
          Offset(sc.dx + math.cos(a) * subR * 0.75, sc.dy + math.sin(a) * subR * 0.75),
          Offset(sc.dx + math.cos(a) * subR, sc.dy + math.sin(a) * subR),
          Paint()
            ..color = primaryColor
            ..strokeWidth = 1.2,
        );
      }
    }
    _paintMinuteTicks(canvas, center, radius, 0.84, 0.93);
    if (showHands) {
      _paintTaperedHands(
        canvas,
        center,
        radius,
        textColor,
        primaryColor,
        secondOverride: const Color(0xFFEF4444),
      );
    }
  }

  void _paintArtDecoSunburst(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(canvas, center, radius, bezelWidth: 4.0);
    final Paint rayPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.18)
      ..strokeWidth = 1.5;
    for (int i = 0; i < 36; i++) {
      final double a = (i / 36.0) * 2.0 * math.pi;
      canvas.drawLine(
        center,
        Offset(center.dx + math.cos(a) * radius * 0.88, center.dy + math.sin(a) * radius * 0.88),
        rayPaint,
      );
    }
    _paintNumerals(
      canvas,
      center,
      radius * 0.70,
      const ['12', '', '', '3', '', '', '6', '', '', '9', '', ''],
      radius * 0.18,
    );
    if (showHands) {
      _paintTaperedHands(canvas, center, radius, textColor, primaryColor);
    }
  }

  void _paintNordicRegulator(Canvas canvas, Offset center, double radius) {
    _paintBaseDial(canvas, center, radius, bezelWidth: 3.5);
    _paintMinuteTicks(canvas, center, radius, 0.86, 0.93);

    final Offset hourCenter = Offset(center.dx, center.dy - radius * 0.36);
    final double hourSubR = radius * 0.26;
    canvas.drawCircle(
      hourCenter,
      hourSubR,
      Paint()
        ..color = primaryColor.withValues(alpha: 0.12)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      hourCenter,
      hourSubR,
      Paint()
        ..color = primaryColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    if (showHands) {
      _paintSingleHand(
        canvas: canvas,
        center: hourCenter,
        angle: snapshot.hourHandAngle,
        length: hourSubR * 0.78,
        tailLength: hourSubR * 0.15,
        width: 4.8,
        color: textColor,
      );

      _paintSingleHand(
        canvas: canvas,
        center: center,
        angle: snapshot.minuteHandAngle,
        length: radius * 0.82,
        tailLength: radius * 0.18,
        width: 5.2,
        color: primaryColor,
      );
      if (snapshot.showSeconds) {
        _paintSingleHand(
          canvas: canvas,
          center: center,
          angle: snapshot.secondHandAngle,
          length: radius * 0.86,
          tailLength: radius * 0.22,
          width: 2.0,
          color: accentColor,
        );
      }
      canvas.drawCircle(center, 7.0, Paint()..color = primaryColor);
      canvas.drawCircle(center, 2.8, Paint()..color = dialBackgroundColor);
    }
  }

  void _paintDateAperture(
    Canvas canvas,
    Offset center,
    double radius,
    Color ink,
  ) {
    final Rect dateBox = Rect.fromCenter(
      center: Offset(center.dx + radius * 0.42, center.dy),
      width: radius * 0.22,
      height: radius * 0.15,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(dateBox, const Radius.circular(4)),
      Paint()..color = ink.withValues(alpha: 0.10),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(dateBox, const Radius.circular(4)),
      Paint()
        ..color = primaryColor.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: snapshot.timestamp.day.toString().padLeft(2, '0'),
        style: TextStyle(
          color: ink,
          fontSize: radius * 0.095,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(dateBox.center.dx - tp.width / 2, dateBox.center.dy - tp.height / 2),
    );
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

  void _paintTaperedHands(
    Canvas canvas,
    Offset center,
    double radius,
    Color hourColor,
    Color minuteColor, {
    Color? secondOverride,
  }) {
    _drawDauphineHand(
      canvas: canvas,
      center: center,
      angle: snapshot.hourHandAngle,
      length: radius * 0.54,
      tailLength: radius * 0.13,
      baseWidth: radius * 0.068,
      color: hourColor,
    );
    _drawDauphineHand(
      canvas: canvas,
      center: center,
      angle: snapshot.minuteHandAngle,
      length: radius * 0.77,
      tailLength: radius * 0.16,
      baseWidth: radius * 0.048,
      color: minuteColor,
    );
    if (snapshot.showSeconds) {
      _paintSingleHand(
        canvas: canvas,
        center: center,
        angle: snapshot.secondHandAngle,
        length: radius * 0.86,
        tailLength: radius * 0.22,
        width: 2.0,
        color: secondOverride ?? accentColor,
      );
    }
    canvas.drawCircle(center, 7.5, Paint()..color = minuteColor);
    canvas.drawCircle(center, 3.0, Paint()..color = dialBackgroundColor);
  }

  void _drawDauphineHand({
    required Canvas canvas,
    required Offset center,
    required double angle,
    required double length,
    required double tailLength,
    required double baseWidth,
    required Color color,
  }) {
    final double cosA = math.cos(angle);
    final double sinA = math.sin(angle);
    final double perpX = -sinA * (baseWidth / 2.0);
    final double perpY = cosA * (baseWidth / 2.0);

    final Path handPath = Path()
      ..moveTo(
        center.dx - cosA * tailLength - perpX * 0.55,
        center.dy - sinA * tailLength - perpY * 0.55,
      )
      ..lineTo(center.dx - perpX, center.dy - perpY)
      ..lineTo(center.dx + cosA * length, center.dy + sinA * length)
      ..lineTo(center.dx + perpX, center.dy + perpY)
      ..lineTo(
        center.dx - cosA * tailLength + perpX * 0.55,
        center.dy - sinA * tailLength + perpY * 0.55,
      )
      ..close();

    canvas.drawPath(
      handPath.shift(const Offset(1.5, 2.5)),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );
    canvas.drawPath(handPath, Paint()..color = color);
  }

  void _paintSingleHand({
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
    canvas.drawLine(
      Offset(center.dx - cosA * tailLength, center.dy - sinA * tailLength),
      Offset(center.dx + cosA * length, center.dy + sinA * length),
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
        oldDelegate.dialBackgroundColor != dialBackgroundColor ||
        oldDelegate.customAccentOverride != customAccentOverride ||
        oldDelegate.customDialOverride != customDialOverride ||
        oldDelegate.showHands != showHands;
  }
}