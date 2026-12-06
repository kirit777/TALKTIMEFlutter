import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';

class SmartwatchAnalogPainter {
  const SmartwatchAnalogPainter._();

  static const List<String> _romans = [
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

  static bool supports(WatchFaceRenderStyle style) {
    switch (style) {
      case WatchFaceRenderStyle.obsidianGoldChrono:
      case WatchFaceRenderStyle.crimsonTelemetrySport:
      case WatchFaceRenderStyle.sakuraMidnightBlossom:
      case WatchFaceRenderStyle.steampunkTourbillon:
      case WatchFaceRenderStyle.cobaltSunburstMinimal:
      case WatchFaceRenderStyle.lunarEclipseStarfield:
      case WatchFaceRenderStyle.sunsetPeakSilhouette:
      case WatchFaceRenderStyle.ivoryHeritageClassic:
      case WatchFaceRenderStyle.prismNeonHalo:
      case WatchFaceRenderStyle.carbonFiberRacing:
        return true;
      default:
        return false;
    }
  }

  static void paint({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required ClockSnapshot snapshot,
    required WatchFaceRenderStyle style,
    Color? customAccent,
    Color? customDial,
  }) {
    switch (style) {
      case WatchFaceRenderStyle.obsidianGoldChrono:
        _paintObsidianGoldChrono(canvas, center, radius, snapshot, customAccent, customDial);
        break;
      case WatchFaceRenderStyle.crimsonTelemetrySport:
        _paintCrimsonTelemetrySport(canvas, center, radius, snapshot, customAccent, customDial);
        break;
      case WatchFaceRenderStyle.sakuraMidnightBlossom:
        _paintSakuraMidnightBlossom(canvas, center, radius, snapshot, customAccent, customDial);
        break;
      case WatchFaceRenderStyle.steampunkTourbillon:
        _paintSteampunkTourbillon(canvas, center, radius, snapshot, customAccent, customDial);
        break;
      case WatchFaceRenderStyle.cobaltSunburstMinimal:
        _paintCobaltSunburstMinimal(canvas, center, radius, snapshot, customAccent, customDial);
        break;
      case WatchFaceRenderStyle.lunarEclipseStarfield:
        _paintLunarEclipseStarfield(canvas, center, radius, snapshot, customAccent, customDial);
        break;
      case WatchFaceRenderStyle.sunsetPeakSilhouette:
        _paintSunsetPeakSilhouette(canvas, center, radius, snapshot, customAccent, customDial);
        break;
      case WatchFaceRenderStyle.ivoryHeritageClassic:
        _paintIvoryHeritageClassic(canvas, center, radius, snapshot, customAccent, customDial);
        break;
      case WatchFaceRenderStyle.prismNeonHalo:
        _paintPrismNeonHalo(canvas, center, radius, snapshot, customAccent, customDial);
        break;
      case WatchFaceRenderStyle.carbonFiberRacing:
        _paintCarbonFiberRacing(canvas, center, radius, snapshot, customAccent, customDial);
        break;
      default:
        break;
    }
  }

  static void _drawDialBase(
    Canvas canvas,
    Offset center,
    double radius, {
    required Color fill,
    required Color bezel,
    double bezelWidth = 3.5,
  }) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.32)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(center, radius, Paint()..color = fill);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = bezel
        ..style = PaintingStyle.stroke
        ..strokeWidth = bezelWidth,
    );
  }

  // 11. Obsidian Gold Chrono
  static void _paintObsidianGoldChrono(
    Canvas canvas,
    Offset center,
    double radius,
    ClockSnapshot snapshot,
    Color? customAccent,
    Color? customDial,
  ) {
    final Color gold = customAccent ?? const Color(0xFFD4AF37);
    final Color fill = customDial ?? const Color(0xFF0A0A0C);
    _drawDialBase(canvas, center, radius, fill: fill, bezel: gold, bezelWidth: 4.0);

    // 3 gold-rimmed chronograph sub-dials
    final double subR = radius * 0.19;
    final List<Offset> subs = [
      Offset(center.dx - radius * 0.36, center.dy),
      Offset(center.dx + radius * 0.36, center.dy),
      Offset(center.dx, center.dy + radius * 0.36),
    ];
    for (final Offset sc in subs) {
      canvas.drawCircle(
        sc,
        subR,
        Paint()
          ..color = gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      canvas.drawLine(
        sc,
        Offset(sc.dx, sc.dy - subR * 0.72),
        Paint()
          ..color = gold
          ..strokeWidth = 1.5,
      );
    }

    _drawRadialLabels(
      canvas: canvas,
      center: center,
      numeralRadius: radius * 0.72,
      labels: _romans,
      fontSize: radius * 0.13,
      color: gold,
    );
    _drawHands(
      canvas: canvas,
      center: center,
      radius: radius,
      snapshot: snapshot,
      hourColor: const Color(0xFFFDE68A),
      minuteColor: gold,
      secondColor: Colors.white,
      centerCap: gold,
    );
  }

  // 12. Crimson Telemetry Sport
  static void _paintCrimsonTelemetrySport(
    Canvas canvas,
    Offset center,
    double radius,
    ClockSnapshot snapshot,
    Color? customAccent,
    Color? customDial,
  ) {
    final Color crimson = customAccent ?? const Color(0xFFDC2626);
    final Color fill = customDial ?? const Color(0xFF111317);
    _drawDialBase(canvas, center, radius, fill: fill, bezel: crimson, bezelWidth: 6.0);

    final double subR = radius * 0.18;
    for (final Offset sc in [
      Offset(center.dx - radius * 0.34, center.dy + radius * 0.08),
      Offset(center.dx + radius * 0.34, center.dy + radius * 0.08),
    ]) {
      canvas.drawCircle(
        sc,
        subR,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }

    _drawRadialLabels(
      canvas: canvas,
      center: center,
      numeralRadius: radius * 0.70,
      labels: List.generate(12, (i) => i == 0 ? '12' : '$i'),
      fontSize: radius * 0.14,
      color: Colors.white,
    );
    _drawHands(
      canvas: canvas,
      center: center,
      radius: radius,
      snapshot: snapshot,
      hourColor: Colors.white,
      minuteColor: Colors.white,
      secondColor: crimson,
      centerCap: crimson,
    );
  }

  // 13. Sakura Midnight Blossom
  static void _paintSakuraMidnightBlossom(
    Canvas canvas,
    Offset center,
    double radius,
    ClockSnapshot snapshot,
    Color? customAccent,
    Color? customDial,
  ) {
    final Color gold = customAccent ?? const Color(0xFFEAB308);
    final Color fill = customDial ?? const Color(0xFF09070C);
    _drawDialBase(canvas, center, radius, fill: fill, bezel: gold, bezelWidth: 3.2);

    // Painted cherry blossom flowers around top-right and bottom-left
    final List<Offset> blossoms = [
      Offset(center.dx + radius * 0.25, center.dy - radius * 0.45),
      Offset(center.dx + radius * 0.48, center.dy - radius * 0.15),
      Offset(center.dx - radius * 0.28, center.dy + radius * 0.22),
      Offset(center.dx - radius * 0.42, center.dy + radius * 0.46),
    ];
    for (final Offset b in blossoms) {
      _drawSakuraFlower(canvas, b, radius * 0.13);
    }

    // Gold baton hour markers
    for (int i = 0; i < 12; i++) {
      final double a = (i / 12.0) * 2.0 * math.pi - math.pi / 2.0;
      canvas.drawLine(
        Offset(center.dx + math.cos(a) * radius * 0.76, center.dy + math.sin(a) * radius * 0.76),
        Offset(center.dx + math.cos(a) * radius * 0.90, center.dy + math.sin(a) * radius * 0.90),
        Paint()
          ..color = gold
          ..strokeWidth = i % 3 == 0 ? 3.2 : 1.8
          ..strokeCap = StrokeCap.round,
      );
    }

    _drawHands(
      canvas: canvas,
      center: center,
      radius: radius,
      snapshot: snapshot,
      hourColor: const Color(0xFFFDE68A),
      minuteColor: gold,
      secondColor: const Color(0xFFF472B6),
      centerCap: gold,
    );
  }

  static void _drawSakuraFlower(Canvas canvas, Offset c, double petalR) {
    final Paint petalPaint = Paint()..color = const Color(0xFFF472B6).withValues(alpha: 0.85);
    for (int p = 0; p < 5; p++) {
      final double a = (p / 5.0) * 2.0 * math.pi;
      final Offset pc = Offset(
        c.dx + math.cos(a) * petalR * 0.55,
        c.dy + math.sin(a) * petalR * 0.55,
      );
      canvas.drawCircle(pc, petalR * 0.48, petalPaint);
    }
    canvas.drawCircle(c, petalR * 0.24, Paint()..color = const Color(0xFFBE185D));
  }

  // 14. Steampunk Tourbillon
  static void _paintSteampunkTourbillon(
    Canvas canvas,
    Offset center,
    double radius,
    ClockSnapshot snapshot,
    Color? customAccent,
    Color? customDial,
  ) {
    final Color bronze = customAccent ?? const Color(0xFFD97706);
    final Color fill = customDial ?? const Color(0xFF0C0A09);
    _drawDialBase(canvas, center, radius, fill: fill, bezel: bronze, bezelWidth: 4.5);

    // Outer dark Roman chapter ring
    canvas.drawCircle(
      center,
      radius * 0.62,
      Paint()
        ..color = bronze
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Interlocking mechanical gears in center skeleton aperture
    final Paint gearStroke = Paint()
      ..color = const Color(0xFFFBBF24).withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    _drawCog(canvas, Offset(center.dx - radius * 0.18, center.dy - radius * 0.14), radius * 0.24, 14, gearStroke);
    _drawCog(canvas, Offset(center.dx + radius * 0.20, center.dy + radius * 0.18), radius * 0.20, 12, gearStroke);
    _drawCog(canvas, Offset(center.dx - radius * 0.16, center.dy + radius * 0.24), radius * 0.15, 10, gearStroke);

    _drawRadialLabels(
      canvas: canvas,
      center: center,
      numeralRadius: radius * 0.78,
      labels: _romans,
      fontSize: radius * 0.125,
      color: const Color(0xFFFDE68A),
    );
    _drawHands(
      canvas: canvas,
      center: center,
      radius: radius,
      snapshot: snapshot,
      hourColor: const Color(0xFFFBBF24),
      minuteColor: Colors.white,
      secondColor: const Color(0xFFEF4444),
      centerCap: bronze,
    );
  }

  static void _drawCog(Canvas canvas, Offset c, double r, int teeth, Paint paint) {
    canvas.drawCircle(c, r * 0.74, paint);
    canvas.drawCircle(c, r * 0.28, paint);
    for (int i = 0; i < teeth; i++) {
      final double a = (i / teeth) * 2.0 * math.pi;
      canvas.drawLine(
        Offset(c.dx + math.cos(a) * r * 0.74, c.dy + math.sin(a) * r * 0.74),
        Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r),
        paint,
      );
    }
  }

  // 15. Cobalt Sunburst Minimal
  static void _paintCobaltSunburstMinimal(
    Canvas canvas,
    Offset center,
    double radius,
    ClockSnapshot snapshot,
    Color? customAccent,
    Color? customDial,
  ) {
    final Color cyan = customAccent ?? const Color(0xFF38BDF8);
    final Color baseBlue = customDial ?? const Color(0xFF0A2558);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(baseBlue, Colors.blueAccent, 0.35) ?? baseBlue,
            baseBlue,
            const Color(0xFF040B1A),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );

    for (int i = 0; i < 12; i++) {
      final double a = (i / 12.0) * 2.0 * math.pi - math.pi / 2.0;
      final bool cardinal = i % 3 == 0;
      canvas.drawLine(
        Offset(center.dx + math.cos(a) * radius * (cardinal ? 0.70 : 0.76), center.dy + math.sin(a) * radius * (cardinal ? 0.70 : 0.76)),
        Offset(center.dx + math.cos(a) * radius * 0.90, center.dy + math.sin(a) * radius * 0.90),
        Paint()
          ..color = cyan
          ..strokeWidth = cardinal ? 4.2 : 2.6
          ..strokeCap = StrokeCap.round,
      );
    }

    _drawHands(
      canvas: canvas,
      center: center,
      radius: radius,
      snapshot: snapshot,
      hourColor: Colors.white,
      minuteColor: Colors.white,
      secondColor: cyan,
      centerCap: cyan,
    );
  }

  // 16. Lunar Eclipse Starfield
  static void _paintLunarEclipseStarfield(
    Canvas canvas,
    Offset center,
    double radius,
    ClockSnapshot snapshot,
    Color? customAccent,
    Color? customDial,
  ) {
    final Color silver = customAccent ?? const Color(0xFFE2E8F0);
    final Color night = customDial ?? const Color(0xFF070B19);
    _drawDialBase(canvas, center, radius, fill: night, bezel: const Color(0xFF475569), bezelWidth: 3.5);

    // Stars
    final Paint starPaint = Paint()..color = Colors.white.withValues(alpha: 0.75);
    const List<Offset> starOffsets = [
      Offset(-0.4, -0.3),
      Offset(0.35, -0.35),
      Offset(-0.2, -0.5),
      Offset(0.45, 0.1),
      Offset(-0.45, 0.15),
    ];
    for (final Offset s in starOffsets) {
      canvas.drawCircle(
        Offset(center.dx + s.dx * radius, center.dy + s.dy * radius),
        1.8,
        starPaint,
      );
    }

    // Full Moon at 6 o'clock position
    final Offset moonCenter = Offset(center.dx, center.dy + radius * 0.34);
    final double moonR = radius * 0.22;
    canvas.drawCircle(moonCenter, moonR, Paint()..color = const Color(0xFFCBD5E1));
    canvas.drawCircle(
      Offset(moonCenter.dx - moonR * 0.3, moonCenter.dy - moonR * 0.2),
      moonR * 0.24,
      Paint()..color = const Color(0xFF94A3B8),
    );
    canvas.drawCircle(
      Offset(moonCenter.dx + moonR * 0.25, moonCenter.dy + moonR * 0.25),
      moonR * 0.18,
      Paint()..color = const Color(0xFF94A3B8),
    );

    _drawRadialLabels(
      canvas: canvas,
      center: center,
      numeralRadius: radius * 0.76,
      labels: _romans,
      fontSize: radius * 0.125,
      color: silver,
    );
    _drawHands(
      canvas: canvas,
      center: center,
      radius: radius,
      snapshot: snapshot,
      hourColor: const Color(0xFFFDE68A),
      minuteColor: Colors.white,
      secondColor: silver,
      centerCap: const Color(0xFFFDE68A),
    );
  }

  // 17. Sunset Peak Silhouette
  static void _paintSunsetPeakSilhouette(
    Canvas canvas,
    Offset center,
    double radius,
    ClockSnapshot snapshot,
    Color? customAccent,
    Color? customDial,
  ) {
    final Color gold = customAccent ?? const Color(0xFFFBBF24);
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: radius)));

    // Warm sunset gradient sky
    canvas.drawRect(
      Rect.fromCircle(center: center, radius: radius),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            customDial ?? const Color(0xFF31102F),
            const Color(0xFF9A3412),
            const Color(0xFFF59E0B),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    // Sun disc
    canvas.drawCircle(
      Offset(center.dx, center.dy - radius * 0.08),
      radius * 0.22,
      Paint()..color = const Color(0xFFFEF08A),
    );

    // Mountain silhouette polygon
    final Path mountains = Path()
      ..moveTo(center.dx - radius, center.dy + radius)
      ..lineTo(center.dx - radius, center.dy + radius * 0.25)
      ..lineTo(center.dx - radius * 0.45, center.dy - radius * 0.18)
      ..lineTo(center.dx - radius * 0.10, center.dy + radius * 0.12)
      ..lineTo(center.dx + radius * 0.35, center.dy - radius * 0.26)
      ..lineTo(center.dx + radius, center.dy + radius * 0.20)
      ..lineTo(center.dx + radius, center.dy + radius)
      ..close();
    canvas.drawPath(mountains, Paint()..color = const Color(0xFF090D16));
    canvas.restore();

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );

    _drawRadialLabels(
      canvas: canvas,
      center: center,
      numeralRadius: radius * 0.72,
      labels: const ['12', '', '', '3', '', '', '6', '', '', '9', '', ''],
      fontSize: radius * 0.17,
      color: Colors.white,
    );
    _drawHands(
      canvas: canvas,
      center: center,
      radius: radius,
      snapshot: snapshot,
      hourColor: gold,
      minuteColor: Colors.white,
      secondColor: const Color(0xFFF97316),
      centerCap: gold,
    );
  }

  // 18. Ivory Heritage Classic
  static void _paintIvoryHeritageClassic(
    Canvas canvas,
    Offset center,
    double radius,
    ClockSnapshot snapshot,
    Color? customAccent,
    Color? customDial,
  ) {
    final Color cream = customDial ?? const Color(0xFFF3EBDD);
    final Color ink = const Color(0xFF18181B);
    final Color accent = customAccent ?? const Color(0xFFB45309);
    _drawDialBase(canvas, center, radius, fill: cream, bezel: const Color(0xFF27272A), bezelWidth: 4.0);

    _drawRadialLabels(
      canvas: canvas,
      center: center,
      numeralRadius: radius * 0.72,
      labels: List.generate(12, (i) => i == 0 ? '12' : '$i'),
      fontSize: radius * 0.15,
      color: ink,
    );
    _drawHands(
      canvas: canvas,
      center: center,
      radius: radius,
      snapshot: snapshot,
      hourColor: ink,
      minuteColor: ink,
      secondColor: accent,
      centerCap: ink,
    );
  }

  // 19. Prism Neon Halo
  static void _paintPrismNeonHalo(
    Canvas canvas,
    Offset center,
    double radius,
    ClockSnapshot snapshot,
    Color? customAccent,
    Color? customDial,
  ) {
    final Color fill = customDial ?? const Color(0xFF06060A);
    canvas.drawCircle(center, radius, Paint()..color = fill);

    // Sweeping magenta-to-cyan neon ring
    canvas.drawCircle(
      center,
      radius - 4,
      Paint()
        ..shader = SweepGradient(
          colors: [
            customAccent ?? const Color(0xFF22D3EE),
            const Color(0xFF3B82F6),
            const Color(0xFFD946EF),
            customAccent ?? const Color(0xFF22D3EE),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.0,
    );

    _drawRadialLabels(
      canvas: canvas,
      center: center,
      numeralRadius: radius * 0.70,
      labels: const ['12', '', '', '3', '', '', '6', '', '', '9', '', ''],
      fontSize: radius * 0.18,
      color: Colors.white,
    );
    _drawHands(
      canvas: canvas,
      center: center,
      radius: radius,
      snapshot: snapshot,
      hourColor: Colors.white,
      minuteColor: Colors.white,
      secondColor: customAccent ?? const Color(0xFFEC4899),
      centerCap: Colors.white,
    );
  }

  // 20. Carbon Fiber Racing
  static void _paintCarbonFiberRacing(
    Canvas canvas,
    Offset center,
    double radius,
    ClockSnapshot snapshot,
    Color? customAccent,
    Color? customDial,
  ) {
    final Color redRing = customAccent ?? const Color(0xFFEF4444);
    final Color carbonBase = customDial ?? const Color(0xFF171717);
    _drawDialBase(canvas, center, radius, fill: carbonBase, bezel: const Color(0xFF52525B), bezelWidth: 5.5);

    // Carbon weave cross-hatch lines clipped inside dial
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: radius - 6)));
    final Paint weavePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 2.0;
    for (double d = -radius * 2; d < radius * 2; d += 10) {
      canvas.drawLine(
        Offset(center.dx + d, center.dy - radius),
        Offset(center.dx + d + radius, center.dy + radius),
        weavePaint,
      );
    }
    canvas.restore();

    // Inner crimson racing ring
    canvas.drawCircle(
      center,
      radius * 0.84,
      Paint()
        ..color = redRing
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8,
    );

    _drawRadialLabels(
      canvas: canvas,
      center: center,
      numeralRadius: radius * 0.68,
      labels: const ['12', '', '', '3', '', '', '6', '', '', '9', '', ''],
      fontSize: radius * 0.19,
      color: Colors.white,
    );
    _drawHands(
      canvas: canvas,
      center: center,
      radius: radius,
      snapshot: snapshot,
      hourColor: Colors.white,
      minuteColor: Colors.white,
      secondColor: redRing,
      centerCap: redRing,
    );
  }

  static void _drawRadialLabels({
    required Canvas canvas,
    required Offset center,
    required double numeralRadius,
    required List<String> labels,
    required double fontSize,
    required Color color,
  }) {
    for (int i = 0; i < labels.length && i < 12; i++) {
      final String label = labels[i];
      if (label.isEmpty) continue;
      final double a = (i / 12.0) * 2.0 * math.pi - math.pi / 2.0;
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          center.dx + math.cos(a) * numeralRadius - tp.width / 2.0,
          center.dy + math.sin(a) * numeralRadius - tp.height / 2.0,
        ),
      );
    }
  }

  static void _drawHands({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required ClockSnapshot snapshot,
    required Color hourColor,
    required Color minuteColor,
    required Color secondColor,
    required Color centerCap,
  }) {
    _drawSingleHand(
      canvas: canvas,
      center: center,
      angle: snapshot.hourHandAngle,
      length: radius * 0.52,
      tail: radius * 0.12,
      width: 6.4,
      color: hourColor,
    );
    _drawSingleHand(
      canvas: canvas,
      center: center,
      angle: snapshot.minuteHandAngle,
      length: radius * 0.76,
      tail: radius * 0.15,
      width: 4.2,
      color: minuteColor,
    );
    if (snapshot.showSeconds) {
      _drawSingleHand(
        canvas: canvas,
        center: center,
        angle: snapshot.secondHandAngle,
        length: radius * 0.85,
        tail: radius * 0.22,
        width: 2.0,
        color: secondColor,
      );
    }
    canvas.drawCircle(center, 7.0, Paint()..color = centerCap);
    canvas.drawCircle(center, 2.8, Paint()..color = Colors.black);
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