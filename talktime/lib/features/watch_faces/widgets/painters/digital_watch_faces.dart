import 'package:flutter/material.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_customization.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';
import 'package:talktime/features/watch_faces/widgets/painters/smartwatch_digital_faces.dart';
import 'package:talktime/features/watch_faces/widgets/painters/studio_collection_digital_faces.dart';

class DigitalWatchFaceRenderer extends StatelessWidget {
  const DigitalWatchFaceRenderer({
    super.key,
    required this.snapshot,
    required this.style,
    this.isFullScreen = false,
    this.backdropOnly = false,
    this.customization = const WatchFaceCustomization(
      favoriteIds: {},
      typographyStyle: ClockTypographyStyle.modern,
    ),
  });

  final ClockSnapshot snapshot;
  final WatchFaceRenderStyle style;
  final bool isFullScreen;
  final bool backdropOnly;
  final WatchFaceCustomization customization;

  @override
  Widget build(BuildContext context) {
    if (SmartwatchDigitalFaces.supports(style)) {
      return SmartwatchDigitalFaces.build(
        snapshot: snapshot,
        style: style,
        isFullScreen: isFullScreen,
        customization: customization,
        backdropOnly: backdropOnly,
      );
    }

    if (StudioCollectionDigitalFaces.supports(style)) {
      return StudioCollectionDigitalFaces.build(
        snapshot: snapshot,
        style: style,
        isFullScreen: isFullScreen,
        customization: customization,
        backdropOnly: backdropOnly,
      );
    }

    switch (style) {
      case WatchFaceRenderStyle.retroFlip:
        return _RetroFlipFace(
          snapshot: snapshot,
          isFullScreen: isFullScreen,
          backdropOnly: backdropOnly,
        );
      case WatchFaceRenderStyle.sevenSegmentLed:
        return _SevenSegmentLedFace(
          snapshot: snapshot,
          isFullScreen: isFullScreen,
          accentOverride: customization.customAccentColor,
          backdropOnly: backdropOnly,
        );
      case WatchFaceRenderStyle.cyberNeon:
        return _CyberNeonFace(
          snapshot: snapshot,
          isFullScreen: isFullScreen,
          accentOverride: customization.customAccentColor,
          backdropOnly: backdropOnly,
        );
      case WatchFaceRenderStyle.stackedEditorial:
        return _StackedEditorialFace(
          snapshot: snapshot,
          isFullScreen: isFullScreen,
          customization: customization,
          backdropOnly: backdropOnly,
        );
      case WatchFaceRenderStyle.matrixDot:
        return _MatrixDotFace(
          snapshot: snapshot,
          isFullScreen: isFullScreen,
          accentOverride: customization.customAccentColor,
          backdropOnly: backdropOnly,
        );
      case WatchFaceRenderStyle.binaryBcd:
        return _BinaryBcdFace(
          snapshot: snapshot,
          isFullScreen: isFullScreen,
          accentOverride: customization.customAccentColor,
          backdropOnly: backdropOnly,
        );
      case WatchFaceRenderStyle.swissTypographic:
        return _SwissTypographicFace(
          snapshot: snapshot,
          isFullScreen: isFullScreen,
          customization: customization,
          backdropOnly: backdropOnly,
        );
      case WatchFaceRenderStyle.auroraGlass:
        return _AuroraGlassFace(
          snapshot: snapshot,
          isFullScreen: isFullScreen,
          customization: customization,
          backdropOnly: backdropOnly,
        );
      case WatchFaceRenderStyle.imperialGold:
        return _ImperialGoldFace(
          snapshot: snapshot,
          isFullScreen: isFullScreen,
          customization: customization,
          backdropOnly: backdropOnly,
        );
      case WatchFaceRenderStyle.digitalChronometer:
      default:
        return _PrecisionChronometerFace(
          snapshot: snapshot,
          isFullScreen: isFullScreen,
          customization: customization,
          backdropOnly: backdropOnly,
        );
    }
  }
}

class _PrecisionChronometerFace extends StatelessWidget {
  const _PrecisionChronometerFace({
    required this.snapshot,
    required this.isFullScreen,
    required this.customization,
    this.backdropOnly = false,
  });

  final ClockSnapshot snapshot;
  final bool isFullScreen;
  final WatchFaceCustomization customization;
  final bool backdropOnly;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme cs = theme.colorScheme;
    final Color accent = customization.customAccentColor ?? cs.primary;

    if (backdropOnly) {
      return Container(
        width: 260,
        height: 150,
        decoration: BoxDecoration(
          color: customization.customDialColor ?? cs.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: accent, width: 2.5),
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            snapshot.digitalMainText,
            style: customization.typographyStyle.applyTo(
              theme.textTheme.displayLarge!.copyWith(
                fontSize: isFullScreen ? 104 : 74,
                fontWeight: FontWeight.w800,
                letterSpacing: -2.0,
                color: cs.onSurface,
              ),
            ),
          ),
          if (snapshot.showSeconds)
            Text(
              snapshot.secondsText,
              style: theme.textTheme.displayMedium?.copyWith(
                fontSize: isFullScreen ? 48 : 36,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              snapshot.periodLabel,
              style: theme.textTheme.titleLarge?.copyWith(
                color: accent,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RetroFlipFace extends StatelessWidget {
  const _RetroFlipFace({
    required this.snapshot,
    required this.isFullScreen,
    this.backdropOnly = false,
  });
  final ClockSnapshot snapshot;
  final bool isFullScreen;
  final bool backdropOnly;

  @override
  Widget build(BuildContext context) {
    final List<String> parts = snapshot.digitalMainText.split(':');
    final String hours = parts.first.padLeft(2, '0');
    final String mins = parts.length > 1 ? parts[1] : '00';
    final String secs = snapshot.timestamp.second.toString().padLeft(2, '0');
    final double scale = isFullScreen ? 1.25 : 1.0;

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _FlipTile(
            value: backdropOnly ? '' : hours,
            badge: backdropOnly ? null : snapshot.periodLabel,
            scale: scale,
          ),
          const SizedBox(width: 12),
          _FlipTile(value: backdropOnly ? '' : mins, scale: scale),
          if (snapshot.showSeconds && !backdropOnly) ...[
            const SizedBox(width: 12),
            _FlipTile(value: secs, isCompact: true, scale: scale),
          ],
        ],
      ),
    );
  }
}

class _FlipTile extends StatelessWidget {
  const _FlipTile({
    required this.value,
    this.badge,
    this.isCompact = false,
    this.scale = 1.0,
  });

  final String value;
  final String? badge;
  final bool isCompact;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final double boxW = (isCompact ? 76 : 114) * scale;
    final double boxH = (isCompact ? 96 : 130) * scale;
    return Container(
      width: boxW,
      height: boxH,
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF52525B), width: 2),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (value.isNotEmpty)
            Text(
              value,
              style: TextStyle(
                fontSize: (isCompact ? 42 : 64) * scale,
                fontWeight: FontWeight.w800,
                color: const Color(0xFFFAFAFA),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          Container(
            height: 2.5,
            width: double.infinity,
            color: const Color(0xFF09090B),
          ),
          if (badge != null)
            Positioned(
              top: 8,
              left: 10,
              child: Text(
                badge!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFFBBF24),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SevenSegmentLedFace extends StatelessWidget {
  const _SevenSegmentLedFace({
    required this.snapshot,
    required this.isFullScreen,
    this.accentOverride,
    this.backdropOnly = false,
  });

  final ClockSnapshot snapshot;
  final bool isFullScreen;
  final Color? accentOverride;
  final bool backdropOnly;

  @override
  Widget build(BuildContext context) {
    final Color led = accentOverride ?? const Color(0xFF10B981);
    final String raw = snapshot.showSeconds
        ? '${snapshot.digitalMainText}${snapshot.secondsText}'
        : snapshot.digitalMainText;
    final double scale = isFullScreen ? 1.25 : 1.0;

    return Container(
      width: backdropOnly ? 260 : null,
      height: backdropOnly ? 140 : null,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFF060B09),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: led, width: 2.6),
      ),
      child: backdropOnly
          ? const SizedBox.shrink()
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomPaint(
                    size: Size(raw.length * 36.0 * scale, 72.0 * scale),
                    painter: _SevenSegmentPainter(
                      text: raw,
                      activeColor: led,
                      inactiveColor: led.withValues(alpha: 0.12),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    snapshot.periodLabel,
                    style: TextStyle(
                      color: led,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _SevenSegmentPainter extends CustomPainter {
  const _SevenSegmentPainter({
    required this.text,
    required this.activeColor,
    required this.inactiveColor,
  });

  final String text;
  final Color activeColor;
  final Color inactiveColor;

  static const Map<String, int> _masks = {
    '0': 0x3F,
    '1': 0x06,
    '2': 0x5B,
    '3': 0x4F,
    '4': 0x66,
    '5': 0x6D,
    '6': 0x7D,
    '7': 0x07,
    '8': 0x7F,
    '9': 0x6F,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final double cellW = size.width / text.length;
    final double h = size.height;
    final Paint onPaint = Paint()
      ..color = activeColor
      ..strokeWidth = 4.6
      ..strokeCap = StrokeCap.round;
    final Paint offPaint = Paint()
      ..color = inactiveColor
      ..strokeWidth = 4.6
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < text.length; i++) {
      final String ch = text[i];
      final double x0 = i * cellW + 6;
      final double x1 = (i + 1) * cellW - 6;
      final double midY = h / 2.0;

      if (ch == ':') {
        final double cx = (x0 + x1) / 2.0;
        canvas.drawCircle(Offset(cx, h * 0.34), 3.6, onPaint);
        canvas.drawCircle(Offset(cx, h * 0.66), 3.6, onPaint);
        continue;
      }

      final int mask = _masks[ch] ?? 0;
      void seg(int bit, Offset a, Offset b) {
        canvas.drawLine(a, b, (mask & (1 << bit)) != 0 ? onPaint : offPaint);
      }

      seg(0, Offset(x0, 6), Offset(x1, 6));
      seg(1, Offset(x1, 6), Offset(x1, midY));
      seg(2, Offset(x1, midY), Offset(x1, h - 6));
      seg(3, Offset(x0, h - 6), Offset(x1, h - 6));
      seg(4, Offset(x0, midY), Offset(x0, h - 6));
      seg(5, Offset(x0, 6), Offset(x0, midY));
      seg(6, Offset(x0, midY), Offset(x1, midY));
    }
  }

  @override
  bool shouldRepaint(covariant _SevenSegmentPainter oldDelegate) =>
      oldDelegate.text != text;
}

class _CyberNeonFace extends StatelessWidget {
  const _CyberNeonFace({
    required this.snapshot,
    required this.isFullScreen,
    this.accentOverride,
    this.backdropOnly = false,
  });

  final ClockSnapshot snapshot;
  final bool isFullScreen;
  final Color? accentOverride;
  final bool backdropOnly;

  @override
  Widget build(BuildContext context) {
    final Color cyan = accentOverride ?? const Color(0xFF22D3EE);
    return Container(
      width: backdropOnly ? 260 : null,
      height: backdropOnly ? 140 : null,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF090514),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cyan, width: 2.6),
      ),
      child: backdropOnly
          ? const SizedBox.shrink()
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        snapshot.digitalMainText,
                        style: TextStyle(
                          fontSize: isFullScreen ? 86 : 66,
                          fontWeight: FontWeight.w800,
                          color: cyan,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (snapshot.showSeconds)
                        Text(
                          snapshot.secondsText,
                          style: TextStyle(
                            fontSize: isFullScreen ? 42 : 34,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFE879F9),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      const SizedBox(width: 12),
                      Text(
                        snapshot.periodLabel,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: cyan,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: 240,
                    child: LinearProgressIndicator(
                      value: snapshot.timestamp.second / 60.0,
                      backgroundColor: const Color(0xFF1E1B4B),
                      color: cyan,
                      minHeight: 5,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _StackedEditorialFace extends StatelessWidget {
  const _StackedEditorialFace({
    required this.snapshot,
    required this.isFullScreen,
    required this.customization,
    this.backdropOnly = false,
  });

  final ClockSnapshot snapshot;
  final bool isFullScreen;
  final WatchFaceCustomization customization;
  final bool backdropOnly;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme cs = theme.colorScheme;
    final Color accent = customization.customAccentColor ?? cs.primary;
    final List<String> parts = snapshot.digitalMainText.split(':');
    final String hours = parts.first.padLeft(2, '0');
    final String mins = parts.length > 1 ? parts[1] : '00';
    final double fontSize = isFullScreen ? 96 : 64;

    if (backdropOnly) {
      return Container(
        width: 260,
        height: 150,
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accent, width: 2.5),
        ),
        child: Center(
          child: Container(width: 120, height: 3, color: cs.secondary),
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Column(
            children: [
              Text(
                hours,
                style: customization.typographyStyle.applyTo(
                  theme.textTheme.displayLarge!.copyWith(
                    fontSize: fontSize,
                    height: 0.94,
                    fontWeight: FontWeight.w900,
                    color: accent,
                  ),
                ),
              ),
              Container(
                width: 96,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 6),
                color: cs.secondary,
              ),
              Text(
                mins,
                style: customization.typographyStyle.applyTo(
                  theme.textTheme.displayLarge!.copyWith(
                    fontSize: fontSize,
                    height: 0.94,
                    fontWeight: FontWeight.w900,
                    color: cs.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 18),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                snapshot.periodLabel,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (snapshot.showSeconds)
                Text(
                  snapshot.secondsText,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MatrixDotFace extends StatelessWidget {
  const _MatrixDotFace({
    required this.snapshot,
    required this.isFullScreen,
    this.accentOverride,
    this.backdropOnly = false,
  });

  final ClockSnapshot snapshot;
  final bool isFullScreen;
  final Color? accentOverride;
  final bool backdropOnly;

  @override
  Widget build(BuildContext context) {
    final Color amber = accentOverride ?? const Color(0xFFF59E0B);
    final String raw = snapshot.showSeconds
        ? '${snapshot.digitalMainText}${snapshot.secondsText}'
        : snapshot.digitalMainText;
    final double scale = isFullScreen ? 1.25 : 1.0;

    return Container(
      width: backdropOnly ? 260 : null,
      height: backdropOnly ? 140 : null,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: amber, width: 2.5),
      ),
      child: backdropOnly
          ? const SizedBox.shrink()
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: CustomPaint(
                size: Size(raw.length * 32.0 * scale, 54.0 * scale),
                painter: _DotMatrixPainter(text: raw, color: amber),
              ),
            ),
    );
  }
}

class _DotMatrixPainter extends CustomPainter {
  const _DotMatrixPainter({required this.text, required this.color});
  final String text;
  final Color color;

  static const Map<String, List<String>> _glyphs = {
    '0': ['01110', '10001', '10011', '10101', '11001', '10001', '01110'],
    '1': ['00100', '01100', '00100', '00100', '00100', '00100', '01110'],
    '2': ['01110', '10001', '00001', '00110', '01000', '10000', '11111'],
    '3': ['11110', '00001', '00001', '01110', '00001', '00001', '11110'],
    '4': ['00010', '00110', '01010', '10010', '11111', '00010', '00010'],
    '5': ['11111', '10000', '11110', '00001', '00001', '10001', '01110'],
    '6': ['00110', '01000', '10000', '11110', '10001', '10001', '01110'],
    '7': ['11111', '00001', '00010', '00100', '01000', '01000', '01000'],
    '8': ['01110', '10001', '10001', '01110', '10001', '10001', '01110'],
    '9': ['01110', '10001', '10001', '01111', '00001', '00010', '01100'],
    ':': ['00000', '00100', '00100', '00000', '00100', '00100', '00000'],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final double charW = size.width / text.length;
    final Paint on = Paint()..color = color;
    final Paint off = Paint()..color = const Color(0xFF1F2937);

    for (int i = 0; i < text.length; i++) {
      final List<String> rows = _glyphs[text[i]] ?? _glyphs['0']!;
      for (int r = 0; r < 7; r++) {
        for (int c = 0; c < 5; c++) {
          final double cx = i * charW + 4 + c * ((charW - 8) / 4.0);
          final double cy = 4 + r * ((size.height - 8) / 6.0);
          canvas.drawCircle(
            Offset(cx, cy),
            2.8,
            rows[r][c] == '1' ? on : off,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotMatrixPainter oldDelegate) =>
      oldDelegate.text != text || oldDelegate.color != color;
}

class _BinaryBcdFace extends StatelessWidget {
  const _BinaryBcdFace({
    required this.snapshot,
    required this.isFullScreen,
    this.accentOverride,
    this.backdropOnly = false,
  });

  final ClockSnapshot snapshot;
  final bool isFullScreen;
  final Color? accentOverride;
  final bool backdropOnly;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme cs = theme.colorScheme;
    final Color activeDot = accentOverride ?? cs.primary;
    final DateTime t = snapshot.timestamp;
    final List<int> digits = [
      t.hour ~/ 10,
      t.hour % 10,
      t.minute ~/ 10,
      t.minute % 10,
      if (snapshot.showSeconds) ...[t.second ~/ 10, t.second % 10],
    ];
    final double dotSize = isFullScreen ? 24 : 18;

    if (backdropOnly) {
      return Container(
        width: 260,
        height: 150,
        decoration: BoxDecoration(
          color: const Color(0xFF0B1120),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: activeDot, width: 2.5),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: digits.map((digit) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: Column(
                children: [3, 2, 1, 0].map((bit) {
                  final bool isOn = ((digit >> bit) & 1) == 1;
                  return Container(
                    width: dotSize,
                    height: dotSize,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isOn ? activeDot : cs.surfaceContainerHighest,
                      border: Border.all(color: cs.outline),
                    ),
                  );
                }).toList(),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        Text(
          '${snapshot.digitalMainText}${snapshot.showSeconds ? snapshot.secondsText : ''} ${snapshot.periodLabel}',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _SwissTypographicFace extends StatelessWidget {
  const _SwissTypographicFace({
    required this.snapshot,
    required this.isFullScreen,
    required this.customization,
    this.backdropOnly = false,
  });

  final ClockSnapshot snapshot;
  final bool isFullScreen;
  final WatchFaceCustomization customization;
  final bool backdropOnly;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme cs = theme.colorScheme;
    final Color barColor =
        customization.customAccentColor ?? const Color(0xFFEF4444);
    final List<String> parts = snapshot.digitalMainText.split(':');
    final String hours = parts.first;
    final String mins = parts.length > 1 ? parts[1] : '00';
    final double fontSize = isFullScreen ? 96 : 70;

    if (backdropOnly) {
      return Container(
        width: 260,
        height: 145,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: barColor, width: 2.5),
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Container(width: 6, height: 80, color: barColor),
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 6,
            height: fontSize * 0.9,
            margin: const EdgeInsets.only(right: 16),
            color: barColor,
          ),
          Text(
            hours,
            style: theme.textTheme.displayLarge?.copyWith(
              fontSize: fontSize,
              fontWeight: FontWeight.w200,
              color: cs.onSurface,
            ),
          ),
          Text(
            ':',
            style: theme.textTheme.displayLarge?.copyWith(
              fontSize: fontSize * 0.9,
              fontWeight: FontWeight.w300,
              color: barColor,
            ),
          ),
          Text(
            mins,
            style: customization.typographyStyle.applyTo(
              theme.textTheme.displayLarge!.copyWith(
                fontSize: fontSize,
                fontWeight: FontWeight.w900,
                color: cs.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            snapshot.periodLabel,
            style: theme.textTheme.titleLarge?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _AuroraGlassFace extends StatelessWidget {
  const _AuroraGlassFace({
    required this.snapshot,
    required this.isFullScreen,
    required this.customization,
    this.backdropOnly = false,
  });

  final ClockSnapshot snapshot;
  final bool isFullScreen;
  final WatchFaceCustomization customization;
  final bool backdropOnly;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: backdropOnly ? 260 : null,
      height: backdropOnly ? 145 : null,
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            customization.customDialColor ?? const Color(0xFF1E3A8A),
            const Color(0xFF0F766E),
            const Color(0xFF4338CA),
          ],
        ),
      ),
      child: backdropOnly
          ? const SizedBox.shrink()
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  Text(
                    snapshot.digitalMainText,
                    style: customization.typographyStyle.applyTo(
                      TextStyle(
                        fontSize: isFullScreen ? 90 : 68,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  if (snapshot.showSeconds)
                    Text(
                      snapshot.secondsText,
                      style: TextStyle(
                        fontSize: isFullScreen ? 42 : 34,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFA7F3D0),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  const SizedBox(width: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      snapshot.periodLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _ImperialGoldFace extends StatelessWidget {
  const _ImperialGoldFace({
    required this.snapshot,
    required this.isFullScreen,
    required this.customization,
    this.backdropOnly = false,
  });

  final ClockSnapshot snapshot;
  final bool isFullScreen;
  final WatchFaceCustomization customization;
  final bool backdropOnly;

  @override
  Widget build(BuildContext context) {
    final Color gold =
        customization.customAccentColor ?? const Color(0xFFD4AF37);
    return Container(
      width: backdropOnly ? 260 : null,
      height: backdropOnly ? 145 : null,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: customization.customDialColor ?? const Color(0xFF14110B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold, width: 2.8),
      ),
      child: backdropOnly
          ? const SizedBox.shrink()
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  Text(
                    snapshot.digitalMainText,
                    style: customization.typographyStyle.applyTo(
                      TextStyle(
                        fontSize: isFullScreen ? 88 : 68,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: const Color(0xFFF3E5AB),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  if (snapshot.showSeconds)
                    Text(
                      snapshot.secondsText,
                      style: TextStyle(
                        fontSize: isFullScreen ? 40 : 34,
                        fontWeight: FontWeight.w600,
                        color: gold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  const SizedBox(width: 12),
                  Text(
                    snapshot.periodLabel,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: gold,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}