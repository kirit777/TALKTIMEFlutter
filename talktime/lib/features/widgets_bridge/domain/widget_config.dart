class WidgetConfigState {
  const WidgetConfigState({
    required this.showDate,
    required this.tapSpeaksImmediately,
    required this.darkSurface,
    required this.transparentBackground,
    required this.isPinSupported,
    required this.lastSyncedAt,
  });

  final bool showDate;
  final bool tapSpeaksImmediately;
  final bool darkSurface;
  final bool transparentBackground;
  final bool isPinSupported;
  final DateTime? lastSyncedAt;

  WidgetConfigState copyWith({
    bool? showDate,
    bool? tapSpeaksImmediately,
    bool? darkSurface,
    bool? transparentBackground,
    bool? isPinSupported,
    DateTime? lastSyncedAt,
  }) {
    return WidgetConfigState(
      showDate: showDate ?? this.showDate,
      tapSpeaksImmediately:
          tapSpeaksImmediately ?? this.tapSpeaksImmediately,
      darkSurface: darkSurface ?? this.darkSurface,
      transparentBackground:
          transparentBackground ?? this.transparentBackground,
      isPinSupported: isPinSupported ?? this.isPinSupported,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }
}

class WidgetSyncPayload {
  const WidgetSyncPayload({
    required this.watchFaceId,
    required this.watchFaceName,
    required this.isAnalog,
    required this.accentColorHex,
    required this.dialColorHex,
    required this.use24HourFormat,
    required this.showDate,
    required this.darkSurface,
    required this.transparentBackground,
    required this.talkingClockEnabled,
    required this.nextAnnouncementText,
    required this.dateFormattedText,
    required this.tapSpeaksImmediately,
    required this.speakButtonLabel,
    required this.languageCode,
    required this.ttsLocale,
  });

  final String watchFaceId;
  final String watchFaceName;
  final bool isAnalog;
  final String accentColorHex;
  final String dialColorHex;
  final bool use24HourFormat;
  final bool showDate;
  final bool darkSurface;
  final bool transparentBackground;
  final bool talkingClockEnabled;
  final String nextAnnouncementText;
  final String dateFormattedText;
  final bool tapSpeaksImmediately;
  final String speakButtonLabel;
  final String languageCode;
  final String ttsLocale;

  Map<String, Object> toStorageMap() {
    return {
      'active_watch_face_id': watchFaceId,
      'active_watch_face_name': watchFaceName,
      'is_analog_face': isAnalog,
      'accent_color_hex': accentColorHex,
      'dial_color_hex': dialColorHex,
      'use_24_hour': use24HourFormat,
      'show_date': showDate,
      'dark_surface': darkSurface,
      'transparent_background': transparentBackground,
      'talking_clock_enabled': talkingClockEnabled,
      'next_announcement_text': nextAnnouncementText,
      'date_formatted_text': dateFormattedText,
      'tap_speaks_immediately': tapSpeaksImmediately,
      'speak_button_label': speakButtonLabel,
      'language_code': languageCode,
      'tts_locale': ttsLocale,
    };
  }
}