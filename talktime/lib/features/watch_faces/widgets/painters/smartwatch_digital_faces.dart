import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_customization.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';

class SmartwatchDigitalFaces {
  const SmartwatchDigitalFaces._();

  static String _shortDay(String weekday) {
    final String trimmed = weekday.trim();
    if (trimmed.length <= 3) return trimmed.toUpperCase();
    return trimmed.substring(0, 3).toUpperCase();
  }

  static bool supports(WatchFaceRenderStyle style) {
    switch (style) {
      case WatchFaceRenderStyle.cyberCircuitHud:
      case WatchFaceRenderStyle.velocitySportSlash:
      case WatchFaceRenderStyle.nebulaWaveFlow:
      case WatchFaceRenderStyle.pixelAlpineNight:
      case WatchFaceRenderStyle.synthwaveNeonSkyline:
      case WatchFaceRenderStyle.tacticalTelemetryGrid:
      case WatchFaceRenderStyle.orbitalEarthHorizon:
      case WatchFaceRenderStyle.mechaArmorCore:
      case WatchFaceRenderStyle.sovereignGoldRibbon:
      case WatchFaceRenderStyle.halftoneDotMatrix:
        return true;
      default:
        return false;
    }
  }

  static Widget build({
    required ClockSnapshot snapshot,
    required WatchFaceRenderStyle style,
    required bool isFullScreen,
    required WatchFaceCustomization customization,
    bool backdropOnly = false,
  }) {
    final double size = isFullScreen ? 300.0 : 210.0;
    final Color? customAccent = customization.customAccentColor;
    final Color? customDial = customization.customDialColor;
    final ClockTypographyStyle typo = customization.typographyStyle;

    switch (style) {
      case WatchFaceRenderStyle.cyberCircuitHud:
        return _CircularHudShell(
          size: size,
          accentColor: customAccent ?? const Color(0xFF00E5FF),
          backgroundColor: customDial ?? const Color(0xFF040911),
          backdropPainter: _CircuitTracePainter(
            color: customAccent ?? const Color(0xFF00E5FF),
          ),
          child: backdropOnly
              ? const SizedBox.shrink()
              : _StandardHudLayout(
                  snapshot: snapshot,
                  accent: customAccent ?? const Color(0xFF00E5FF),
                  digitColor: customAccent ?? const Color(0xFF00E5FF),
                  typo: typo,
                  size: size,
                ),
        );

      case WatchFaceRenderStyle.velocitySportSlash:
        return _VelocitySportFace(
          snapshot: snapshot,
          size: size,
          accent: customAccent ?? const Color(0xFFEF4444),
          dialBg: customDial ?? const Color(0xFF0A0A0D),
          typo: typo,
          backdropOnly: backdropOnly,
        );

      case WatchFaceRenderStyle.nebulaWaveFlow:
        return _CircularHudShell(
          size: size,
          accentColor: customAccent ?? const Color(0xFF818CF8),
          backgroundColor: customDial ?? const Color(0xFF060514),
          backdropPainter: _NebulaWavePainter(
            accent: customAccent ?? const Color(0xFF6366F1),
          ),
          child: backdropOnly
              ? const SizedBox.shrink()
              : _NebulaStackedLayout(
                  snapshot: snapshot,
                  accent: customAccent ?? const Color(0xFF818CF8),
                  typo: typo,
                  size: size,
                ),
        );

      case WatchFaceRenderStyle.pixelAlpineNight:
        return _CircularHudShell(
          size: size,
          accentColor: customAccent ?? const Color(0xFF38BDF8),
          backgroundColor: customDial ?? const Color(0xFF071324),
          backdropPainter: _AlpineNightPainter(),
          child: backdropOnly
              ? const SizedBox.shrink()
              : _PixelAlpineLayout(
                  snapshot: snapshot,
                  accent: customAccent ?? const Color(0xFF38BDF8),
                  size: size,
                ),
        );

      case WatchFaceRenderStyle.synthwaveNeonSkyline:
        return _CircularHudShell(
          size: size,
          accentColor: customAccent ?? const Color(0xFFE879F9),
          backgroundColor: customDial ?? const Color(0xFF0D041C),
          backdropPainter: _SynthwaveSkylinePainter(),
          child: backdropOnly
              ? const SizedBox.shrink()
              : _SynthwaveLayout(
                  snapshot: snapshot,
                  accent: customAccent ?? const Color(0xFFE879F9),
                  typo: typo,
                  size: size,
                ),
        );

      case WatchFaceRenderStyle.tacticalTelemetryGrid:
        return _TacticalGridFace(
          snapshot: snapshot,
          size: size,
          accent: customAccent ?? const Color(0xFF22D3EE),
          dialBg: customDial ?? const Color(0xFF070B10),
          typo: typo,
          backdropOnly: backdropOnly,
        );

      case WatchFaceRenderStyle.orbitalEarthHorizon:
        return _CircularHudShell(
          size: size,
          accentColor: customAccent ?? const Color(0xFF38BDF8),
          backgroundColor: customDial ?? const Color(0xFF02040A),
          backdropPainter: _EarthHorizonPainter(
            glowColor: customAccent ?? const Color(0xFF0284C7),
          ),
          child: backdropOnly
              ? const SizedBox.shrink()
              : _OrbitalLayout(
                  snapshot: snapshot,
                  accent: customAccent ?? const Color(0xFF38BDF8),
                  typo: typo,
                  size: size,
                ),
        );

      case WatchFaceRenderStyle.mechaArmorCore:
        return _CircularHudShell(
          size: size,
          accentColor: customAccent ?? const Color(0xFF06B6D4),
          backgroundColor: customDial ?? const Color(0xFF050B0E),
          backdropPainter: _MechaArmorPainter(
            accent: customAccent ?? const Color(0xFF06B6D4),
          ),
          child: backdropOnly
              ? const SizedBox.shrink()
              : _StandardHudLayout(
                  snapshot: snapshot,
                  accent: customAccent ?? const Color(0xFF22D3EE),
                  digitColor: customAccent ?? const Color(0xFF22D3EE),
                  typo: typo,
                  size: size,
                  italic: true,
                ),
        );

      case WatchFaceRenderStyle.sovereignGoldRibbon:
        return _CircularHudShell(
          size: size,
          accentColor: customAccent ?? const Color(0xFFD4AF37),
          backgroundColor: customDial ?? const Color(0xFF0A0805),
          backdropPainter: _GoldRibbonPainter(
            gold: customAccent ?? const Color(0xFFD4AF37),
          ),
          child: backdropOnly
              ? const SizedBox.shrink()
              : _StandardHudLayout(
                  snapshot: snapshot,
                  accent: customAccent ?? const Color(0xFFD4AF37),
                  digitColor: customAccent ?? const Color(0xFFF3E5AB),
                  typo: ClockTypographyStyle.serif,
                  size: size,
                ),
        );

      case WatchFaceRenderStyle.halftoneDotMatrix:
      default:
        return _HalftoneDotFace(
          snapshot: snapshot,
          size: size,
          accent: customAccent ?? Colors.white,
          dialBg: customDial ?? const Color(0xFF050507),
          backdropOnly: backdropOnly,
        );
    }
  }
}

class _CircularHudShell extends StatelessWidget {
  const _CircularHudShell({
    required this.size,
    required this.accentColor,
    required this.backgroundColor,
    required this.backdropPainter,
    required this.child,
  });

  final double size;
  final Color accentColor;
  final Color backgroundColor;
  final CustomPainter backdropPainter;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor,
        border: Border.all(color: accentColor, width: 3.0),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.22),
            blurRadius: 18,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: backdropPainter),
          Padding(
            padding: EdgeInsets.all(size * 0.11),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _StandardHudLayout extends StatelessWidget {
  const _StandardHudLayout({
    required this.snapshot,
    required this.accent,
    required this.digitColor,
    required this.typo,
    required this.size,
    this.italic = false,
  });

  final ClockSnapshot snapshot;
  final Color accent;
  final Color digitColor;
  final ClockTypographyStyle typo;
  final double size;
  final bool italic;

  @override
  Widget build(BuildContext context) {
    final TextStyle digitStyle = typo.applyTo(
      TextStyle(
        fontSize: size * 0.23,
        fontWeight: FontWeight.w800,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        color: digitColor,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            snapshot.weekdayText.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: size * 0.055,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(snapshot.digitalMainText, style: digitStyle),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.schedule_rounded, color: accent, size: size * 0.06),
              const SizedBox(width: 4),
              Text(
                snapshot.showSeconds
                    ? '${snapshot.secondsText.replaceAll(':', '')}s • ${snapshot.periodLabel}'
                    : snapshot.periodLabel,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: size * 0.055,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VelocitySportFace extends StatelessWidget {
  const _VelocitySportFace({
    required this.snapshot,
    required this.size,
    required this.accent,
    required this.dialBg,
    required this.typo,
    this.backdropOnly = false,
  });

  final ClockSnapshot snapshot;
  final double size;
  final Color accent;
  final Color dialBg;
  final ClockTypographyStyle typo;
  final bool backdropOnly;

  @override
  Widget build(BuildContext context) {
    final List<String> parts = snapshot.digitalMainText.split(':');
    final String hours = parts.first.padLeft(2, '0');
    final String mins = parts.length > 1 ? parts[1] : '00';

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: dialBg,
        border: Border.all(color: accent, width: 3.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _VelocitySlashPainter(accent: accent)),
          if (!backdropOnly)
            Padding(
              padding: EdgeInsets.all(size * 0.12),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      SmartwatchDigitalFaces._shortDay(snapshot.weekdayText),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: size * 0.06,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      hours,
                      style: typo.applyTo(
                        TextStyle(
                          fontSize: size * 0.25,
                          height: 0.92,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          color: Colors.white,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    Text(
                      mins,
                      style: typo.applyTo(
                        TextStyle(
                          fontSize: size * 0.25,
                          height: 0.92,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          color: accent,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _VelocitySlashPainter extends CustomPainter {
  const _VelocitySlashPainter({required this.accent});
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stripePaint = Paint()..color = accent.withValues(alpha: 0.55);
    final Path p1 = Path()
      ..moveTo(size.width * 0.65, size.height * 0.10)
      ..lineTo(size.width * 0.80, size.height * 0.10)
      ..lineTo(size.width * 0.54, size.height * 0.90)
      ..lineTo(size.width * 0.39, size.height * 0.90)
      ..close();
    canvas.drawPath(p1, stripePaint);
  }

  @override
  bool shouldRepaint(covariant _VelocitySlashPainter oldDelegate) =>
      oldDelegate.accent != accent;
}

class _NebulaStackedLayout extends StatelessWidget {
  const _NebulaStackedLayout({
    required this.snapshot,
    required this.accent,
    required this.typo,
    required this.size,
  });

  final ClockSnapshot snapshot;
  final Color accent;
  final ClockTypographyStyle typo;
  final double size;

  @override
  Widget build(BuildContext context) {
    final List<String> parts = snapshot.digitalMainText.split(':');
    final String hours = parts.first.padLeft(2, '0');
    final String mins = parts.length > 1 ? parts[1] : '00';

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            snapshot.weekdayText,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: size * 0.052,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hours,
            style: typo.applyTo(
              TextStyle(
                fontSize: size * 0.24,
                height: 0.95,
                fontWeight: FontWeight.w300,
                color: Colors.white,
              ),
            ),
          ),
          Text(
            mins,
            style: typo.applyTo(
              TextStyle(
                fontSize: size * 0.24,
                height: 0.95,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            snapshot.periodLabel,
            style: TextStyle(
              color: accent,
              fontSize: size * 0.055,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _PixelAlpineLayout extends StatelessWidget {
  const _PixelAlpineLayout({
    required this.snapshot,
    required this.accent,
    required this.size,
  });

  final ClockSnapshot snapshot;
  final Color accent;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SizedBox(height: size * 0.04),
        Text(
          SmartwatchDigitalFaces._shortDay(snapshot.weekdayText),
          style: TextStyle(
            color: accent,
            fontSize: size * 0.06,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
        SizedBox(height: size * 0.04),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            snapshot.digitalMainText,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: size * 0.22,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 2.0,
            ),
          ),
        ),
      ],
    );
  }
}

class _SynthwaveLayout extends StatelessWidget {
  const _SynthwaveLayout({
    required this.snapshot,
    required this.accent,
    required this.typo,
    required this.size,
  });

  final ClockSnapshot snapshot;
  final Color accent;
  final ClockTypographyStyle typo;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SizedBox(height: size * 0.05),
        Text(
          snapshot.weekdayText.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.052,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: size * 0.05),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [accent, const Color(0xFF22D3EE)],
            ).createShader(bounds),
            child: Text(
              snapshot.digitalMainText,
              style: typo.applyTo(
                TextStyle(
                  fontSize: size * 0.23,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TacticalGridFace extends StatelessWidget {
  const _TacticalGridFace({
    required this.snapshot,
    required this.size,
    required this.accent,
    required this.dialBg,
    required this.typo,
    this.backdropOnly = false,
  });

  final ClockSnapshot snapshot;
  final double size;
  final Color accent;
  final Color dialBg;
  final ClockTypographyStyle typo;
  final bool backdropOnly;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.12),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: dialBg,
        border: Border.all(color: accent, width: 3.0),
      ),
      child: backdropOnly
          ? Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: accent.withValues(alpha: 0.35),
                  width: 1.5,
                ),
              ),
            )
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _HudBox(
                        text: SmartwatchDigitalFaces._shortDay(
                          snapshot.weekdayText,
                        ),
                        accent: accent,
                        fontSize: size * 0.055,
                      ),
                      const SizedBox(width: 8),
                      _HudBox(
                        text: snapshot.periodLabel,
                        accent: accent,
                        fontSize: size * 0.055,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.digitalMainText,
                    style: typo.applyTo(
                      TextStyle(
                        fontSize: size * 0.22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _HudBox(
                    text: snapshot.timeZoneSummary,
                    accent: accent,
                    fontSize: size * 0.045,
                  ),
                ],
              ),
            ),
    );
  }
}

class _HudBox extends StatelessWidget {
  const _HudBox({
    required this.text,
    required this.accent,
    required this.fontSize,
  });

  final String text;
  final Color accent;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accent.withValues(alpha: 0.6)),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: accent,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _OrbitalLayout extends StatelessWidget {
  const _OrbitalLayout({
    required this.snapshot,
    required this.accent,
    required this.typo,
    required this.size,
  });

  final ClockSnapshot snapshot;
  final Color accent;
  final ClockTypographyStyle typo;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            snapshot.digitalMainText,
            style: typo.applyTo(
              TextStyle(
                fontSize: size * 0.22,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        Text(
          snapshot.weekdayText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: accent,
            fontSize: size * 0.055,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: size * 0.14),
      ],
    );
  }
}

class _HalftoneDotFace extends StatelessWidget {
  const _HalftoneDotFace({
    required this.snapshot,
    required this.size,
    required this.accent,
    required this.dialBg,
    this.backdropOnly = false,
  });

  final ClockSnapshot snapshot;
  final double size;
  final Color accent;
  final Color dialBg;
  final bool backdropOnly;

  @override
  Widget build(BuildContext context) {
    final List<String> parts = snapshot.digitalMainText.split(':');
    final String hours = parts.first.padLeft(2, '0');
    final String mins = parts.length > 1 ? parts[1] : '00';

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.14),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: dialBg,
        border: Border.all(color: const Color(0xFF52525B), width: 3.0),
      ),
      child: backdropOnly
          ? Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: accent.withValues(alpha: 0.25),
                  width: 1.5,
                ),
              ),
            )
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomPaint(
                        size: Size(size * 0.34, size * 0.24),
                        painter:
                            _HalftoneDigitsPainter(digits: hours, color: accent),
                      ),
                      SizedBox(height: size * 0.04),
                      CustomPaint(
                        size: Size(size * 0.34, size * 0.24),
                        painter:
                            _HalftoneDigitsPainter(digits: mins, color: accent),
                      ),
                    ],
                  ),
                  SizedBox(width: size * 0.05),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        SmartwatchDigitalFaces._shortDay(snapshot.weekdayText),
                        style: TextStyle(
                          color: accent,
                          fontSize: size * 0.055,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        snapshot.periodLabel,
                        style: TextStyle(
                          color: accent.withValues(alpha: 0.75),
                          fontSize: size * 0.05,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

class _HalftoneDigitsPainter extends CustomPainter {
  const _HalftoneDigitsPainter({required this.digits, required this.color});
  final String digits;
  final Color color;

  static const Map<String, List<String>> _patterns = {
    '0': ['01110', '10001', '10001', '10001', '10001', '10001', '01110'],
    '1': ['00100', '01100', '00100', '00100', '00100', '00100', '01110'],
    '2': ['01110', '10001', '00001', '00110', '01000', '10000', '11111'],
    '3': ['11110', '00001', '00001', '01110', '00001', '00001', '11110'],
    '4': ['00010', '00110', '01010', '10010', '11111', '00010', '00010'],
    '5': ['11111', '10000', '11110', '00001', '00001', '10001', '01110'],
    '6': ['00110', '01000', '10000', '11110', '10001', '10001', '01110'],
    '7': ['11111', '00001', '00010', '00100', '01000', '01000', '01000'],
    '8': ['01110', '10001', '10001', '01110', '10001', '10001', '01110'],
    '9': ['01110', '10001', '10001', '01111', '00001', '00010', '01100'],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final double charW = size.width / digits.length;
    final Paint dotPaint = Paint()..color = color;
    for (int d = 0; d < digits.length; d++) {
      final List<String> rows = _patterns[digits[d]] ?? _patterns['0']!;
      for (int r = 0; r < 7; r++) {
        for (int c = 0; c < 5; c++) {
          if (rows[r][c] == '1') {
            final double cx = d * charW + 3 + c * ((charW - 6) / 4.0);
            final double cy = 3 + r * ((size.height - 6) / 6.0);
            canvas.drawCircle(Offset(cx, cy), 2.3, dotPaint);
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HalftoneDigitsPainter oldDelegate) =>
      oldDelegate.digits != digits || oldDelegate.color != color;
}

class _CircuitTracePainter extends CustomPainter {
  const _CircuitTracePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width / 2, size.height / 2),
        radius: size.width * 0.44,
      ),
      -math.pi * 0.85,
      math.pi * 0.7,
      false,
      p,
    );
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width / 2, size.height / 2),
        radius: size.width * 0.44,
      ),
      math.pi * 0.15,
      math.pi * 0.7,
      false,
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _CircuitTracePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _NebulaWavePainter extends CustomPainter {
  const _NebulaWavePainter({required this.accent});
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final Path wave = Path()
      ..moveTo(0, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.38,
        size.width * 0.68,
        size.height * 0.58,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.68,
        size.width,
        size.height * 0.45,
      );
    canvas.drawPath(
      wave,
      Paint()
        ..color = accent.withValues(alpha: 0.52)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
  }

  @override
  bool shouldRepaint(covariant _NebulaWavePainter oldDelegate) =>
      oldDelegate.accent != accent;
}

class _AlpineNightPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      Offset(size.width * 0.76, size.height * 0.56),
      size.width * 0.06,
      Paint()..color = const Color(0xFFFDE68A),
    );
    final Path peaks = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.72)
      ..lineTo(size.width * 0.25, size.height * 0.54)
      ..lineTo(size.width * 0.48, size.height * 0.66)
      ..lineTo(size.width * 0.70, size.height * 0.52)
      ..lineTo(size.width, size.height * 0.72)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(peaks, Paint()..color = const Color(0xFF1E3A5F));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SynthwaveSkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint bldg = Paint()..color = const Color(0xFF4A1563);
    final List<double> heights = [0.22, 0.30, 0.18, 0.34, 0.25, 0.29, 0.20];
    final double w = size.width / heights.length;
    for (int i = 0; i < heights.length; i++) {
      final double h = size.height * heights[i];
      canvas.drawRect(
        Rect.fromLTWH(i * w + 2, size.height - h, w - 4, h),
        bldg,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _EarthHorizonPainter extends CustomPainter {
  const _EarthHorizonPainter({required this.glowColor});
  final Color glowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset planetCenter = Offset(size.width * 0.5, size.height * 1.42);
    final double planetR = size.width * 0.72;
    canvas.drawCircle(
      planetCenter,
      planetR,
      Paint()
        ..color = glowColor.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawCircle(
      planetCenter,
      planetR * 0.96,
      Paint()..color = const Color(0xFF0C4A6E),
    );
  }

  @override
  bool shouldRepaint(covariant _EarthHorizonPainter oldDelegate) =>
      oldDelegate.glowColor != glowColor;
}

class _MechaArmorPainter extends CustomPainter {
  const _MechaArmorPainter({required this.accent});
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint plate = Paint()
      ..color = accent.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: size.width * 0.72,
        height: size.height * 0.44,
      ),
      plate,
    );
  }

  @override
  bool shouldRepaint(covariant _MechaArmorPainter oldDelegate) =>
      oldDelegate.accent != accent;
}

class _GoldRibbonPainter extends CustomPainter {
  const _GoldRibbonPainter({required this.gold});
  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final Path ribbon = Path()
      ..moveTo(0, size.height * 0.68)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.54,
        size.width,
        size.height * 0.64,
      );
    canvas.drawPath(
      ribbon,
      Paint()
        ..color = gold.withValues(alpha: 0.52)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.0,
    );
  }

  @override
  bool shouldRepaint(covariant _GoldRibbonPainter oldDelegate) =>
      oldDelegate.gold != gold;
}