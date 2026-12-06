enum AnnouncementFormat {
  greetingAndTime('greeting_and_time'),
  concise('concise'),
  detailed('detailed');

  const AnnouncementFormat(this.storageValue);
  final String storageValue;

  static AnnouncementFormat fromStorage(String value) {
    for (final AnnouncementFormat format in AnnouncementFormat.values) {
      if (format.storageValue == value || format.name == value) {
        return format;
      }
    }
    return AnnouncementFormat.greetingAndTime;
  }
}

class TtsVoiceOption {
  const TtsVoiceOption({
    required this.name,
    required this.locale,
  });

  final String name;
  final String locale;

  String get displayLabel => '$name ($locale)';

  @override
  bool operator ==(Object other) {
    return other is TtsVoiceOption &&
        other.name == name &&
        other.locale == locale;
  }

  @override
  int get hashCode => Object.hash(name, locale);
}

class TtsSettingsState {
  const TtsSettingsState({
    required this.speechRate,
    required this.speechPitch,
    required this.speechVolume,
    required this.announcementFormat,
    required this.hourlyChimeEnabled,
    required this.includeAmPm,
    required this.selectedVoice,
    required this.availableVoices,
    required this.isSpeaking,
    required this.queuedCount,
  });

  final double speechRate;
  final double speechPitch;
  final double speechVolume;
  final AnnouncementFormat announcementFormat;
  final bool hourlyChimeEnabled;
  final bool includeAmPm;
  final TtsVoiceOption? selectedVoice;
  final List<TtsVoiceOption> availableVoices;
  final bool isSpeaking;
  final int queuedCount;

  TtsSettingsState copyWith({
    double? speechRate,
    double? speechPitch,
    double? speechVolume,
    AnnouncementFormat? announcementFormat,
    bool? hourlyChimeEnabled,
    bool? includeAmPm,
    TtsVoiceOption? selectedVoice,
    bool clearSelectedVoice = false,
    List<TtsVoiceOption>? availableVoices,
    bool? isSpeaking,
    int? queuedCount,
  }) {
    return TtsSettingsState(
      speechRate: speechRate ?? this.speechRate,
      speechPitch: speechPitch ?? this.speechPitch,
      speechVolume: speechVolume ?? this.speechVolume,
      announcementFormat: announcementFormat ?? this.announcementFormat,
      hourlyChimeEnabled: hourlyChimeEnabled ?? this.hourlyChimeEnabled,
      includeAmPm: includeAmPm ?? this.includeAmPm,
      selectedVoice:
          clearSelectedVoice ? null : (selectedVoice ?? this.selectedVoice),
      availableVoices: availableVoices ?? this.availableVoices,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      queuedCount: queuedCount ?? this.queuedCount,
    );
  }
}