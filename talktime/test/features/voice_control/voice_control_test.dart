import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';
import 'package:talktime/features/voice_control/domain/voice_command.dart';
import 'package:talktime/features/voice_control/services/speech_recognition_service.dart';
import 'package:talktime/features/voice_control/services/voice_command_parser.dart';

import '../../helpers/test_storage_service.dart';

class _FakeSpeechRecognitionService implements SpeechRecognitionService {
  bool _listening = false;

  @override
  bool get isListening => _listening;

  @override
  Future<bool> startListening({
    required String localeId,
    required void Function(String recognizedWords, bool isFinal) onResult,
    required void Function(String status) onStatus,
  }) async {
    _listening = true;
    onResult('What time is it?', true);
    _listening = false;
    onStatus('done');
    return true;
  }

  @override
  Future<void> stopListening() async {
    _listening = false;
  }
}

void main() {
  group('VoiceCommandParser Intent & Duration Recognition', () {
    const VoiceCommandParser parser = VoiceCommandParser();

    test('Parses time queries, timer durations, watch face switching & toggles', () {
      expect(
        parser.parse('What time is it?').intent,
        VoiceCommandIntent.speakTime,
      );
      expect(
        parser.parse('When is the next announcement?').intent,
        VoiceCommandIntent.nextAnnouncement,
      );
      expect(
        parser.parse('Any upcoming birthdays?').intent,
        VoiceCommandIntent.nextReminder,
      );

      final ParsedVoiceCommand timerCmd =
          parser.parse('Start timer for 7 minutes');
      expect(timerCmd.intent, VoiceCommandIntent.startTimer);
      expect(timerCmd.timerDuration, const Duration(minutes: 7));

      expect(
        parser.parse('Switch watch face').intent,
        VoiceCommandIntent.switchWatchFace,
      );
      expect(
        parser.parse('Turn off talking clock').intent,
        VoiceCommandIntent.disableTalkingClock,
      );
    });
  });

  group('VoiceControlNotifier & VoiceControlScreen Flow', () {
    testWidgets(
      'Executes spoken and typed commands without audio-bus conflicts',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final TestStorageService storage = TestStorageService();
        final RecordingTtsService tts = RecordingTtsService();
        final _FakeSpeechRecognitionService fakeSpeech =
            _FakeSpeechRecognitionService();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              storageServiceProvider.overrideWithValue(storage),
              ttsServiceProvider.overrideWithValue(tts),
              speechRecognitionServiceProvider.overrideWithValue(fakeSpeech),
            ],
            child: const TalkTimeApp(),
          ),
        );
        await tester.pump();

        // Navigate to Features Hub -> Voice Control
        await tester.tap(find.byKey(const Key('open_features_hub_button')));
        await tester.pumpAndSettle();

        final Finder voiceControlCard =
            find.byKey(const Key('open_voice_control_card'));
        await tester.scrollUntilVisible(
          voiceControlCard,
          120.0,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(voiceControlCard);
        await tester.pumpAndSettle();

        await tester.tap(voiceControlCard);
        await tester.pumpAndSettle();

        expect(find.text('Voice Control (Optional)'), findsOneWidget);

        // Tap microphone button -> simulated recognition speaks current time
        await tester.tap(find.byKey(const Key('voice_listen_toggle_button')));
        await tester.pumpAndSettle();

        expect(tts.immediateRequests.last.text, contains('The time is'));

        // Type a timer command -> sets & starts 3-minute countdown timer and navigates to Utilities
        await tester.enterText(
          find.byKey(const Key('voice_text_command_input')),
          'Start timer for 3 minutes',
        );
        await tester.tap(find.byKey(const Key('voice_run_command_button')));
        await tester.pumpAndSettle();

        expect(
          tts.immediateRequests.last.text,
          'Starting timer for 3 minutes.',
        );
        expect(find.text('World Clock, Stopwatch & Timer'), findsOneWidget);
      },
    );
  });
}