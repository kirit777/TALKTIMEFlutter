enum WatchFaceCategory {
  analog,
  digital,
}

enum WatchFaceRenderStyle {
  // Original 10 Analog Watch Faces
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

  // 10 New Smartwatch Luxury & Artistic Analog Faces
  obsidianGoldChrono,
  crimsonTelemetrySport,
  sakuraMidnightBlossom,
  steampunkTourbillon,
  cobaltSunburstMinimal,
  lunarEclipseStarfield,
  sunsetPeakSilhouette,
  ivoryHeritageClassic,
  prismNeonHalo,
  carbonFiberRacing,

  // Original 10 Digital Watch Faces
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

  // 10 New Futuristic Smartwatch Digital Faces
  cyberCircuitHud,
  velocitySportSlash,
  nebulaWaveFlow,
  pixelAlpineNight,
  synthwaveNeonSkyline,
  tacticalTelemetryGrid,
  orbitalEarthHorizon,
  mechaArmorCore,
  sovereignGoldRibbon,
  halftoneDotMatrix,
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
    // ==================== 20 ANALOG WATCH FACES ====================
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
    // 10 New Smartwatch Analog Faces
    WatchFaceDescriptor(
      id: 'obsidian_gold_chrono',
      name: 'Obsidian Gold Chrono',
      category: WatchFaceCategory.analog,
      description: 'Matte black dial, gold Roman numerals & triple gold sub-dials',
      renderStyle: WatchFaceRenderStyle.obsidianGoldChrono,
    ),
    WatchFaceDescriptor(
      id: 'crimson_telemetry_sport',
      name: 'Crimson Telemetry Sport',
      category: WatchFaceCategory.analog,
      description: 'Red outer track, crisp numerals & dual sport sub-dials',
      renderStyle: WatchFaceRenderStyle.crimsonTelemetrySport,
    ),
    WatchFaceDescriptor(
      id: 'sakura_midnight_blossom',
      name: 'Sakura Midnight Blossom',
      category: WatchFaceCategory.analog,
      description: 'Pitch-black dial with gold indices & pink cherry blossoms',
      renderStyle: WatchFaceRenderStyle.sakuraMidnightBlossom,
    ),
    WatchFaceDescriptor(
      id: 'steampunk_tourbillon',
      name: 'Steampunk Tourbillon',
      category: WatchFaceCategory.analog,
      description: 'Interlocking bronze-gold gearworks inside a Roman bezel',
      renderStyle: WatchFaceRenderStyle.steampunkTourbillon,
    ),
    WatchFaceDescriptor(
      id: 'cobalt_sunburst_minimal',
      name: 'Cobalt Sunburst Minimal',
      category: WatchFaceCategory.analog,
      description: 'Deep royal-blue sunburst dial with luminous cyan batons',
      renderStyle: WatchFaceRenderStyle.cobaltSunburstMinimal,
    ),
    WatchFaceDescriptor(
      id: 'lunar_eclipse_starfield',
      name: 'Lunar Eclipse Starfield',
      category: WatchFaceCategory.analog,
      description: 'Starry night sky, Roman chapter ring & full cratered moon',
      renderStyle: WatchFaceRenderStyle.lunarEclipseStarfield,
    ),
    WatchFaceDescriptor(
      id: 'sunset_peak_silhouette',
      name: 'Sunset Peak Silhouette',
      category: WatchFaceCategory.analog,
      description: 'Amber dusk sky behind alpine mountain ridges & pine silhouettes',
      renderStyle: WatchFaceRenderStyle.sunsetPeakSilhouette,
    ),
    WatchFaceDescriptor(
      id: 'ivory_heritage_classic',
      name: 'Ivory Heritage Classic',
      category: WatchFaceCategory.analog,
      description: 'Warm cream matte dial with high-legibility dress numerals',
      renderStyle: WatchFaceRenderStyle.ivoryHeritageClassic,
    ),
    WatchFaceDescriptor(
      id: 'prism_neon_halo',
      name: 'Prism Neon Halo',
      category: WatchFaceCategory.analog,
      description: 'Obsidian dial framed by a luminous violet-to-cyan neon ring',
      renderStyle: WatchFaceRenderStyle.prismNeonHalo,
    ),
    WatchFaceDescriptor(
      id: 'carbon_fiber_racing',
      name: 'Carbon Fiber Racing',
      category: WatchFaceCategory.analog,
      description: 'Woven carbon-fiber dial, crimson ring & bold metallic numerals',
      renderStyle: WatchFaceRenderStyle.carbonFiberRacing,
    ),

    // ==================== 20 DIGITAL WATCH FACES ====================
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
      description: 'Glowing neon telemetry frame with second progress bar',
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
      description: 'Luminous gradient horizon card with crisp digits',
      renderStyle: WatchFaceRenderStyle.auroraGlass,
    ),
    WatchFaceDescriptor(
      id: 'imperial_gold',
      name: 'Imperial Gold',
      category: WatchFaceCategory.digital,
      description: 'Champagne-gold double border with horological numerals',
      renderStyle: WatchFaceRenderStyle.imperialGold,
    ),
    // 10 New Futuristic Smartwatch Digital Faces
    WatchFaceDescriptor(
      id: 'cyber_circuit_hud',
      name: 'Cyber Circuit HUD',
      category: WatchFaceCategory.digital,
      description: 'Electric cyan circuit board traces with glowing readout',
      renderStyle: WatchFaceRenderStyle.cyberCircuitHud,
    ),
    WatchFaceDescriptor(
      id: 'velocity_sport_slash',
      name: 'Velocity Sport Slash',
      category: WatchFaceCategory.digital,
      description: 'Slanted white & crimson stacked numerals with racing stripes',
      renderStyle: WatchFaceRenderStyle.velocitySportSlash,
    ),
    WatchFaceDescriptor(
      id: 'nebula_wave_flow',
      name: 'Nebula Wave Flow',
      category: WatchFaceCategory.digital,
      description: 'Luminous violet-blue silk wave curves with ultra-clean digits',
      renderStyle: WatchFaceRenderStyle.nebulaWaveFlow,
    ),
    WatchFaceDescriptor(
      id: 'pixel_alpine_night',
      name: 'Pixel Alpine Night',
      category: WatchFaceCategory.digital,
      description: 'Retro pixel block numerals above snowy night mountain peaks',
      renderStyle: WatchFaceRenderStyle.pixelAlpineNight,
    ),
    WatchFaceDescriptor(
      id: 'synthwave_neon_skyline',
      name: 'Synthwave Neon Skyline',
      category: WatchFaceCategory.digital,
      description: 'Magenta-to-cyan neon numerals over a glowing night skyline',
      renderStyle: WatchFaceRenderStyle.synthwaveNeonSkyline,
    ),
    WatchFaceDescriptor(
      id: 'tactical_telemetry_grid',
      name: 'Tactical Telemetry Grid',
      category: WatchFaceCategory.digital,
      description: 'Segmented cyan HUD modules with date, seconds & timezone',
      renderStyle: WatchFaceRenderStyle.tacticalTelemetryGrid,
    ),
    WatchFaceDescriptor(
      id: 'orbital_earth_horizon',
      name: 'Orbital Earth Horizon',
      category: WatchFaceCategory.digital,
      description: 'Deep space starfield above a glowing blue Earth horizon arc',
      renderStyle: WatchFaceRenderStyle.orbitalEarthHorizon,
    ),
    WatchFaceDescriptor(
      id: 'mecha_armor_core',
      name: 'Mecha Armor Core',
      category: WatchFaceCategory.digital,
      description: 'Geometric sci-fi armor plates framing slanted cyan digits',
      renderStyle: WatchFaceRenderStyle.mechaArmorCore,
    ),
    WatchFaceDescriptor(
      id: 'sovereign_gold_ribbon',
      name: 'Sovereign Gold Ribbon',
      category: WatchFaceCategory.digital,
      description: 'Sweeping golden light ribbons with luxury serif numerals',
      renderStyle: WatchFaceRenderStyle.sovereignGoldRibbon,
    ),
    WatchFaceDescriptor(
      id: 'halftone_dot_matrix',
      name: 'Halftone Dot Matrix',
      category: WatchFaceCategory.digital,
      description: 'Circular halftone dot-grid stacked hours and minutes',
      renderStyle: WatchFaceRenderStyle.halftoneDotMatrix,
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