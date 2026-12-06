import 'package:flutter/material.dart';

enum ClockTypographyStyle {
  modern('Modern Geometric'),
  serif('Classic Serif'),
  monospace('Monospace Tech'),
  display('Bold Display');

  const ClockTypographyStyle(this.label);
  final String label;

  static ClockTypographyStyle fromStorage(String value) {
    for (final ClockTypographyStyle style in ClockTypographyStyle.values) {
      if (style.name == value || style.label == value) {
        return style;
      }
    }
    return ClockTypographyStyle.modern;
  }

  TextStyle applyTo(TextStyle base) {
    switch (this) {
      case ClockTypographyStyle.modern:
        return base;
      case ClockTypographyStyle.serif:
        return base.copyWith(fontFamily: 'Georgia');
      case ClockTypographyStyle.monospace:
        return base.copyWith(fontFamily: 'monospace');
      case ClockTypographyStyle.display:
        return base.copyWith(
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        );
    }
  }
}

class WatchFaceCustomization {
  const WatchFaceCustomization({
    required this.favoriteIds,
    this.customAccentColorValue,
    this.customDialColorValue,
    required this.typographyStyle,
  });

  final Set<String> favoriteIds;
  final int? customAccentColorValue;
  final int? customDialColorValue;
  final ClockTypographyStyle typographyStyle;

  Color? get customAccentColor => customAccentColorValue != null
      ? Color(customAccentColorValue!)
      : null;

  Color? get customDialColor =>
      customDialColorValue != null ? Color(customDialColorValue!) : null;

  bool isFavorite(String faceId) => favoriteIds.contains(faceId);

  WatchFaceCustomization copyWith({
    Set<String>? favoriteIds,
    int? customAccentColorValue,
    bool clearAccentColor = false,
    int? customDialColorValue,
    bool clearDialColor = false,
    ClockTypographyStyle? typographyStyle,
  }) {
    return WatchFaceCustomization(
      favoriteIds: favoriteIds ?? this.favoriteIds,
      customAccentColorValue: clearAccentColor
          ? null
          : (customAccentColorValue ?? this.customAccentColorValue),
      customDialColorValue: clearDialColor
          ? null
          : (customDialColorValue ?? this.customDialColorValue),
      typographyStyle: typographyStyle ?? this.typographyStyle,
    );
  }

  static const List<Color> accentSwatches = [
    Color(0xFF38BDF8), // Electric Cyan
    Color(0xFFD4AF37), // Imperial Gold
    Color(0xFFEF4444), // Racing Crimson
    Color(0xFF10B981), // Luminous Emerald
    Color(0xFFE879F9), // Synthwave Magenta
    Color(0xFFF97316), // Sunset Amber
  ];

  static const List<Color> dialSwatches = [
    Color(0xFF090D16), // Obsidian Midnight
    Color(0xFF0F172A), // Deep Slate Navy
    Color(0xFF042F2E), // Abyssal Teal
    Color(0xFF1C1917), // Warm Charcoal
    Color(0xFF1E1B4B), // Royal Indigo
    Color(0xFFF5EFE6), // Ivory Cream
  ];
}