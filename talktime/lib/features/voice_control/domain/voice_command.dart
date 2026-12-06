enum VoiceCommandIntent {
  speakTime,
  nextAnnouncement,
  nextReminder,
  startTimer,
  switchWatchFace,
  enableTalkingClock,
  disableTalkingClock,
  openWatchFaces,
  openReminders,
  openUtilities,
  openSettings,
  unknown,
}

class ParsedVoiceCommand {
  const ParsedVoiceCommand({
    required this.rawTranscript,
    required this.intent,
    this.timerDuration,
  });

  final String rawTranscript;
  final VoiceCommandIntent intent;
  final Duration? timerDuration;
}