import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:talktime/core/constants/app_constants.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/router/app_router.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/reminders/domain/date_reminder.dart';
import 'package:talktime/features/reminders/presentation/providers/reminders_provider.dart';
import 'package:talktime/features/scheduler/presentation/providers/scheduler_provider.dart';
import 'package:talktime/features/scheduler/services/announcement_scheduler_service.dart';
import 'package:talktime/features/talking_clock/presentation/providers/tts_provider.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';
import 'package:talktime/features/utilities/presentation/providers/utilities_provider.dart';
import 'package:talktime/features/voice_control/domain/voice_command.dart';
import 'package:talktime/features/voice_control/services/speech_recognition_service.dart';
import 'package:talktime/features/voice_control/services/voice_command_parser.dart';

final voiceCommandParserProvider = Provider<VoiceCommandParser>((ref) {
  return const VoiceCommandParser();
});

class VoiceControlState {
  const VoiceControlState({
    required this.isListening,
    required this.liveTranscript,
    required this.lastExecutedResponse,
    required this.permissionDenied,
  });

  final bool isListening;
  final String liveTranscript;
  final String? lastExecutedResponse;
  final bool permissionDenied;

  VoiceControlState copyWith({
    bool? isListening,
    String? liveTranscript,
    String? lastExecutedResponse,
    bool? permissionDenied,
  }) {
    return VoiceControlState(
      isListening: isListening ?? this.isListening,
      liveTranscript: liveTranscript ?? this.liveTranscript,
      lastExecutedResponse: lastExecutedResponse ?? this.lastExecutedResponse,
      permissionDenied: permissionDenied ?? this.permissionDenied,
    );
  }
}

class VoiceControlNotifier extends Notifier<VoiceControlState> {
  SpeechRecognitionService get _speech =>
      ref.read(speechRecognitionServiceProvider);
  VoiceCommandParser get _parser => ref.read(voiceCommandParserProvider);

  @override
  VoiceControlState build() {
    return const VoiceControlState(
      isListening: false,
      liveTranscript: '',
      lastExecutedResponse: null,
      permissionDenied: false,
    );
  }

  Future<void> toggleListening() async {
    if (state.isListening) {
      await stopListening();
    } else {
      await startListening();
    }
  }

  Future<void> startListening() async {
    // 1. Prevent audio-session collision by halting active TTS before mic capture
    await ref.read(ttsServiceProvider).stopAll();

    final AppLanguage language = ref.read(localeProvider);
    state = state.copyWith(
      isListening: true,
      liveTranscript: '',
      permissionDenied: false,
    );

    final bool started = await _speech.startListening(
      localeId: language.ttsLocale,
      onResult: (String words, bool isFinal) {
        if (!ref.mounted) return;
        state = state.copyWith(liveTranscript: words);
        if (isFinal && words.trim().isNotEmpty) {
          executeTranscript(words);
        }
      },
      onStatus: (String status) {
        if (!ref.mounted) return;
        if (status == 'notListening' || status == 'done') {
          state = state.copyWith(isListening: false);
        }
      },
    );

    if (!started && ref.mounted) {
      state = state.copyWith(
        isListening: false,
        permissionDenied: true,
      );
    }
  }

  Future<void> stopListening() async {
    await _speech.stopListening();
    if (ref.mounted) {
      state = state.copyWith(isListening: false);
    }
  }

  Future<void> executeTranscript(String transcript) async {
    await stopListening();
    final ParsedVoiceCommand command = _parser.parse(transcript);
    final HomeDashboardNotifier dashboardNotifier =
        ref.read(homeDashboardProvider.notifier);
    final HomeDashboardState dashboard = ref.read(homeDashboardProvider);
    final AppLanguage language = ref.read(localeProvider);

    switch (command.intent) {
      case VoiceCommandIntent.speakTime:
        await dashboardNotifier.speakCurrentTime();
        state = state.copyWith(
          liveTranscript: transcript,
          lastExecutedResponse:
              ref.read(homeDashboardProvider).lastSpokenPhrase ?? 'Spoke time.',
        );
        break;

      case VoiceCommandIntent.nextAnnouncement:
        final ScheduledAnnouncementMatch? next =
            ref.read(schedulerProvider.notifier).computeNextMatch(DateTime.now());
        final String reply;
        if (!dashboard.talkingClockEnabled || next == null) {
          reply = 'Automatic announcements are currently paused.';
        } else {
          final String t = dashboard.use24HourFormat
              ? DateFormat('HH:mm').format(next.fireTime)
              : DateFormat('h:mm a').format(next.fireTime);
          reply = 'Next announcement is at $t for ${next.schedule.name}.';
        }
        await _speakReply(reply);
        state = state.copyWith(
          liveTranscript: transcript,
          lastExecutedResponse: reply,
        );
        break;

      case VoiceCommandIntent.nextReminder:
        final List<DateReminder> reminders = ref.read(remindersProvider);
        final DateReminder? first = reminders
            .where((r) => r.enabled)
            .cast<DateReminder?>()
            .firstWhere((_) => true, orElse: () => null);
        if (first == null) {
          const String reply = 'You have no upcoming reminders scheduled.';
          await _speakReply(reply);
          state = state.copyWith(
            liveTranscript: transcript,
            lastExecutedResponse: reply,
          );
        } else {
          await ref.read(remindersProvider.notifier).speakReminder(first);
          final String wish = ref.read(reminderServiceProvider).buildSpokenWish(
                reminder: first,
                now: DateTime.now(),
                language: language,
              );
          state = state.copyWith(
            liveTranscript: transcript,
            lastExecutedResponse: wish,
          );
        }
        break;

      case VoiceCommandIntent.startTimer:
        final Duration duration =
            command.timerDuration ?? const Duration(minutes: 5);
        final CountdownTimerNotifier timerNotifier =
            ref.read(countdownTimerProvider.notifier);
        timerNotifier.setDuration(duration);
        timerNotifier.start();
        final String label = duration.inMinutes > 0
            ? '${duration.inMinutes} minute${duration.inMinutes == 1 ? '' : 's'}'
            : '${duration.inSeconds} seconds';
        final String reply = 'Starting timer for $label.';
        await _speakReply(reply);
        state = state.copyWith(
          liveTranscript: transcript,
          lastExecutedResponse: reply,
        );
        ref.read(appRouterProvider).push(AppConstants.utilitiesRoute);
        break;

      case VoiceCommandIntent.switchWatchFace:
        await dashboardNotifier.cycleNextWatchFace();
        final String newFaceName =
            ref.read(homeDashboardProvider).activeWatchFace.name;
        final String reply = 'Switched watch face to $newFaceName.';
        await _speakReply(reply);
        state = state.copyWith(
          liveTranscript: transcript,
          lastExecutedResponse: reply,
        );
        break;

      case VoiceCommandIntent.enableTalkingClock:
        await dashboardNotifier.toggleTalkingClock(true);
        const String onReply = 'Talking clock enabled.';
        await _speakReply(onReply);
        state = state.copyWith(
          liveTranscript: transcript,
          lastExecutedResponse: onReply,
        );
        break;

      case VoiceCommandIntent.disableTalkingClock:
        await dashboardNotifier.toggleTalkingClock(false);
        const String offReply = 'Talking clock paused.';
        await _speakReply(offReply);
        state = state.copyWith(
          liveTranscript: transcript,
          lastExecutedResponse: offReply,
        );
        break;

      case VoiceCommandIntent.openWatchFaces:
        state = state.copyWith(
          liveTranscript: transcript,
          lastExecutedResponse: 'Opening Watch Faces.',
        );
        ref.read(appRouterProvider).push(AppConstants.watchFacesRoute);
        break;

      case VoiceCommandIntent.openReminders:
        state = state.copyWith(
          liveTranscript: transcript,
          lastExecutedResponse: 'Opening Reminders.',
        );
        ref.read(appRouterProvider).push(AppConstants.remindersRoute);
        break;

      case VoiceCommandIntent.openUtilities:
        state = state.copyWith(
          liveTranscript: transcript,
          lastExecutedResponse: 'Opening World Clock & Timer.',
        );
        ref.read(appRouterProvider).push(AppConstants.utilitiesRoute);
        break;

      case VoiceCommandIntent.openSettings:
        state = state.copyWith(
          liveTranscript: transcript,
          lastExecutedResponse: 'Opening Settings.',
        );
        ref.read(appRouterProvider).push(AppConstants.settingsRoute);
        break;

      case VoiceCommandIntent.unknown:
        const String fallback =
            'Command not recognized. Try "What time is it?" or "Start timer for 5 minutes".';
        await _speakReply(fallback);
        state = state.copyWith(
          liveTranscript: transcript,
          lastExecutedResponse: fallback,
        );
        break;
    }
  }

  Future<void> _speakReply(String text) async {
    final AppLanguage language = ref.read(localeProvider);
    final ttsSettings = ref.read(ttsSettingsProvider);
    await ref.read(ttsServiceProvider).speakImmediate(
          SpeechRequest(
            text: text,
            ttsLocale: language.ttsLocale,
            rate: ttsSettings.speechRate,
            pitch: ttsSettings.speechPitch,
            volume: ttsSettings.speechVolume,
            voice: ttsSettings.selectedVoice,
          ),
        );
  }
}

final voiceControlProvider =
    NotifierProvider<VoiceControlNotifier, VoiceControlState>(
  VoiceControlNotifier.new,
);