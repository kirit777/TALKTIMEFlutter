import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// iOS-inspired Liquid Glass icon control featuring frosted backdrop blur,
/// refractive specular border highlights, and translucent depth.
class LiquidGlassIconButton extends StatelessWidget {
  const LiquidGlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 52.0,
    this.iconSize = 24.0,
    this.isDarkBackground = false,
    this.enableHaptics = true,
    this.isPill = false,
    this.pillWidth = 76.0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final double size;
  final double iconSize;
  final bool isDarkBackground;
  final bool enableHaptics;
  final bool isPill;
  final double pillWidth;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = isDarkBackground || theme.brightness == Brightness.dark;
    final BorderRadius borderRadius = BorderRadius.circular(size / 2);

    final Color tintTop = isDark
        ? Colors.white.withValues(alpha: 0.22)
        : Colors.white.withValues(alpha: 0.72);
    final Color tintBottom = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.36);
    final Color specularBorder = isDark
        ? Colors.white.withValues(alpha: 0.36)
        : Colors.white.withValues(alpha: 0.85);
    final Color iconColor =
        isDark ? Colors.white : theme.colorScheme.onSurface;

    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: borderRadius,
            onTap: () {
              if (enableHaptics) {
                HapticFeedback.selectionClick();
              }
              onPressed();
            },
            child: ClipRRect(
              borderRadius: borderRadius,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
                child: Container(
                  width: isPill ? pillWidth : size,
                  height: size,
                  decoration: BoxDecoration(
                    borderRadius: borderRadius,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [tintTop, tintBottom],
                    ),
                    border: Border.all(
                      color: specularBorder,
                      width: 1.3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      size: iconSize,
                      color: iconColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}