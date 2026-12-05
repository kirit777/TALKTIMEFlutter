enum WatchFaceCategory {
  analog,
  digital,
}

enum WatchFaceRenderStyle {
  // 10 Unique Analog Watch Faces
  classicDress,
  bauhausModern,
  romanHeritage,
  aviatorPilot,
  diverSubmariner,
  skeletonGear,
  celestialMoon,
  racingTachymeter,
  artDecoSunburst,
  nordicRegulator,

  // 10 Unique Digital Watch Faces
  digitalChronometer,
  retroFlip,
  sevenSegmentLed,
  cyberNeon,
  stackedEditorial,
  matrixDot,
  binaryBcd,
  swissTypographic,
  auroraGlass,
  imperialGold,
}

class WatchFaceDescriptor {
  const WatchFaceDescriptor({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.renderStyle,
  });

  final String id;
  final String name;
  final WatchFaceCategory category;
  final String description;
  final WatchFaceRenderStyle renderStyle;

  bool get isAnalog => category == WatchFaceCategory.analog;

  static const List<WatchFaceDescriptor> allFaces = [
    // ==================== 10 ANALOG WATCH FACES ====================
    WatchFaceDescriptor(
      id: 'classic_dress',
      name: 'Classic Dress',
      category: WatchFaceCategory.analog,
      description: 'Railway minute track, crisp Arabic numerals & alpha hands',
      renderStyle: WatchFaceRenderStyle.classicDress,
    ),
    WatchFaceDescriptor(
      id: 'bauhaus_modern',
      name: 'Bauhaus Modern',
      category: WatchFaceCategory.analog,
      description: 'Minimalist baton indices with ultra-clean needle hands',
      renderStyle: WatchFaceRenderStyle.bauhausModern,
    ),
    WatchFaceDescriptor(
      id: 'roman_heritage',
      name: 'Roman Heritage',
      category: WatchFaceCategory.analog,
      description: 'Classical XII–XI Roman numerals & double chapter ring',
      renderStyle: WatchFaceRenderStyle.romanHeritage,
    ),
    WatchFaceDescriptor(
      id: 'aviator_pilot',
      name: 'Aviator Pilot',
      category: WatchFaceCategory.analog,
      description: '12 o’clock triangle, 05–60 minute numerals & sword hands',
      renderStyle: WatchFaceRenderStyle.aviatorPilot,
    ),
    WatchFaceDescriptor(
      id: 'diver_submariner',
      name: 'Submariner Diver',
      category: WatchFaceCategory.analog,
      description: 'Heavy diver bezel, luminous dot markers & arrow hands',
      renderStyle: WatchFaceRenderStyle.diverSubmariner,
    ),
    WatchFaceDescriptor(
      id: 'skeleton_gear',
      name: 'Skeleton Gearwork',
      category: WatchFaceCategory.analog,
      description: 'Exposed horological gear train & open-heart escapement',
      renderStyle: WatchFaceRenderStyle.skeletonGear,
    ),
    WatchFaceDescriptor(
      id: 'celestial_moon',
      name: 'Celestial Starlight',
      category: WatchFaceCategory.analog,
      description: 'Night-sky dial with constellation grid & star indices',
      renderStyle: WatchFaceRenderStyle.celestialMoon,
    ),
    WatchFaceDescriptor(
      id: 'racing_tachymeter',
      name: 'Racing Tachymeter',
      category: WatchFaceCategory.analog,
      description: 'Outer tachymeter bezel with triple chronograph sub-dials',
      renderStyle: WatchFaceRenderStyle.racingTachymeter,
    ),
    WatchFaceDescriptor(
      id: 'art_deco_sunburst',
      name: 'Art Deco Sunburst',
      category: WatchFaceCategory.analog,
      description: 'Radiating sunburst guilloché rays & stepped geometric dial',
      renderStyle: WatchFaceRenderStyle.artDecoSunburst,
    ),
    WatchFaceDescriptor(
      id: 'nordic_regulator',
      name: 'Nordic Regulator',
      category: WatchFaceCategory.analog,
      description: 'Separate upper hour sub-dial, sweep minute & lower seconds',
      renderStyle: WatchFaceRenderStyle.nordicRegulator,
    ),

    // ==================== 10 DIGITAL WATCH FACES ====================
    WatchFaceDescriptor(
      id: 'digital_chronometer',
      name: 'Precision Chronometer',
      category: WatchFaceCategory.digital,
      description: 'Bold tabular digits with live seconds & period badge',
      renderStyle: WatchFaceRenderStyle.digitalChronometer,
    ),
    WatchFaceDescriptor(
      id: 'retro_flip',
      name: 'Mechanical Split-Flap',
      category: WatchFaceCategory.digital,
      description: 'Hinged split-flap cards with center mechanical seam',
      renderStyle: WatchFaceRenderStyle.retroFlip,
    ),
    WatchFaceDescriptor(
      id: 'seven_segment_led',
      name: '7-Segment Studio LED',
      category: WatchFaceCategory.digital,
      description: 'True custom-drawn 7-segment luminous LED tubes',
      renderStyle: WatchFaceRenderStyle.sevenSegmentLed,
    ),
    WatchFaceDescriptor(
      id: 'cyber_neon',
      name: 'Cyber Neon HUD',
      category: WatchFaceCategory.digital,
      description: 'Glowing neon telemetry frame with corner brackets',
      renderStyle: WatchFaceRenderStyle.cyberNeon,
    ),
    WatchFaceDescriptor(
      id: 'stacked_editorial',
      name: 'Editorial Stacked',
      category: WatchFaceCategory.digital,
      description: 'Oversized vertical hours over minutes with accent bar',
      renderStyle: WatchFaceRenderStyle.stackedEditorial,
    ),
    WatchFaceDescriptor(
      id: 'matrix_dot',
      name: 'Dot-Matrix Terminal',
      category: WatchFaceCategory.digital,
      description: '5×7 micro-LED dot-matrix grid digits',
      renderStyle: WatchFaceRenderStyle.matrixDot,
    ),
    WatchFaceDescriptor(
      id: 'binary_bcd',
      name: 'BCD Binary Matrix',
      category: WatchFaceCategory.digital,
      description: 'True Binary-Coded Decimal bit columns + digital readout',
      renderStyle: WatchFaceRenderStyle.binaryBcd,
    ),
    WatchFaceDescriptor(
      id: 'swiss_typographic',
      name: 'Swiss Typographic',
      category: WatchFaceCategory.digital,
      description: 'Ultra-light hours paired with heavy bold minutes',
      renderStyle: WatchFaceRenderStyle.swissTypographic,
    ),
    WatchFaceDescriptor(
      id: 'aurora_glass',
      name: 'Aurora Horizon',
      category: WatchFaceCategory.digital,
      description: 'Luminous gradient horizon card with second progress bar',
      renderStyle: WatchFaceRenderStyle.auroraGlass,
    ),
    WatchFaceDescriptor(
      id: 'imperial_gold',
      name: 'Imperial Gold',
      category: WatchFaceCategory.digital,
      description: 'Champagne-gold double border with horological numerals',
      renderStyle: WatchFaceRenderStyle.imperialGold,
    ),
  ];

  static WatchFaceDescriptor get defaultFace => allFaces.first;

  static WatchFaceDescriptor fromStorageValue(String value) {
    for (final WatchFaceDescriptor face in allFaces) {
      if (face.id == value || face.name == value) {
        return face;
      }
    }
    return defaultFace;
  }
}