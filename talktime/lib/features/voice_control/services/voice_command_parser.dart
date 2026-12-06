import 'package:talktime/features/voice_control/domain/voice_command.dart';

class VoiceCommandParser {
  const VoiceCommandParser();

  static final RegExp _durationRegex = RegExp(
    r'(\d+)\s*(hour|hours|hr|hrs|minute|minutes|min|mins|second|seconds|sec|secs)',
    caseSensitive: false,
  );

  /// Parses natural spoken or typed phrases into structured app commands.
  ParsedVoiceCommand parse(String transcript) {
    final String cleaned = transcript.trim();
    final String lower = cleaned.toLowerCase();

    if (lower.isEmpty) {
      return ParsedVoiceCommand(
        rawTranscript: cleaned,
        intent: VoiceCommandIntent.unknown,
      );
    }

    // 1. Timer commands (e.g., "Start timer for 5 minutes", "Timer 30 seconds")
    if (lower.contains('timer') || lower.contains('countdown')) {
      final Duration extracted =
          _extractDuration(lower) ?? const Duration(minutes: 5);
      return ParsedVoiceCommand(
        rawTranscript: cleaned,
        intent: VoiceCommandIntent.startTimer,
        timerDuration: extracted,
      );
    }

    // 2. Enable / Disable Talking Clock
    if ((lower.contains('turn on') ||
            lower.contains('enable') ||
            lower.contains('start')) &&
        (lower.contains('talking clock') || lower.contains('announcements'))) {
      return ParsedVoiceCommand(
        rawTranscript: cleaned,
        intent: VoiceCommandIntent.enableTalkingClock,
      );
    }
    if ((lower.contains('turn off') ||
            lower.contains('disable') ||
            lower.contains('mute') ||
            lower.contains('stop')) &&
        (lower.contains('talking clock') ||
            lower.contains('announcements') ||
            lower.contains('speaking'))) {
      return ParsedVoiceCommand(
        rawTranscript: cleaned,
        intent: VoiceCommandIntent.disableTalkingClock,
      );
    }

    // 3. Switch Watch Face
    if ((lower.contains('switch') ||
            lower.contains('next') ||
            lower.contains('change')) &&
        (lower.contains('watch face') ||
            lower.contains('dial') ||
            lower.contains('face'))) {
      return ParsedVoiceCommand(
        rawTranscript: cleaned,
        intent: VoiceCommandIntent.switchWatchFace,
      );
    }

    // 4. Upcoming Birthday / Anniversary Reminder
    if (lower.contains('reminder') ||
        lower.contains('birthday') ||
        lower.contains('anniversary')) {
      if (lower.startsWith('open ') || lower.startsWith('show ')) {
        return ParsedVoiceCommand(
          rawTranscript: cleaned,
          intent: VoiceCommandIntent.openReminders,
        );
      }
      return ParsedVoiceCommand(
        rawTranscript: cleaned,
        intent: VoiceCommandIntent.nextReminder,
      );
    }

    // 5. Next Scheduled Announcement
    if (lower.contains('next announcement') ||
        lower.contains('next schedule') ||
        lower.contains('when will you speak')) {
      return ParsedVoiceCommand(
        rawTranscript: cleaned,
        intent: VoiceCommandIntent.nextAnnouncement,
      );
    }

    // 6. Screen Navigation Commands
    if (lower.contains('open watch') || lower.contains('show watch')) {
      return ParsedVoiceCommand(
        rawTranscript: cleaned,
        intent: VoiceCommandIntent.openWatchFaces,
      );
    }
    if (lower.contains('open world') ||
        lower.contains('world clock') ||
        lower.contains('stopwatch')) {
      return ParsedVoiceCommand(
        rawTranscript: cleaned,
        intent: VoiceCommandIntent.openUtilities,
      );
    }
    if (lower.contains('open setting') || lower.contains('language')) {
      return ParsedVoiceCommand(
        rawTranscript: cleaned,
        intent: VoiceCommandIntent.openSettings,
      );
    }

    // 7. Speak Current Time (English + Hindi/Gujarati transliterated phrases)
    if (lower.contains('time') ||
        lower.contains('clock') ||
        lower.contains('samay') ||
        lower.contains('baje') ||
        lower.contains('vagya')) {
      return ParsedVoiceCommand(
        rawTranscript: cleaned,
        intent: VoiceCommandIntent.speakTime,
      );
    }

    return ParsedVoiceCommand(
      rawTranscript: cleaned,
      intent: VoiceCommandIntent.unknown,
    );
  }

  Duration? _extractDuration(String lower) {
    final Iterable<RegExpMatch> matches = _durationRegex.allMatches(lower);
    if (matches.isEmpty) return null;

    int totalSeconds = 0;
    for (final RegExpMatch match in matches) {
      final int value = int.tryParse(match.group(1) ?? '') ?? 0;
      final String unit = (match.group(2) ?? '').toLowerCase();
      if (unit.startsWith('h')) {
        totalSeconds += value * 3600;
      } else if (unit.startsWith('m')) {
        totalSeconds += value * 60;
      } else if (unit.startsWith('s')) {
        totalSeconds += value;
      }
    }
    return totalSeconds > 0 ? Duration(seconds: totalSeconds) : null;
  }
}