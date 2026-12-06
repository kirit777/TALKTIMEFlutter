import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';

abstract class SpeechRecognitionService {
  bool get isListening;
  Future<bool> startListening({
    required String localeId,
    required void Function(String recognizedWords, bool isFinal) onResult,
    required void Function(String status) onStatus,
  });
  Future<void> stopListening();
}

class PlatformSpeechRecognitionService implements SpeechRecognitionService {
  PlatformSpeechRecognitionService() : _speech = SpeechToText();

  final SpeechToText _speech;
  bool _initialized = false;

  @override
  bool get isListening => _speech.isListening;

  @override
  Future<bool> startListening({
    required String localeId,
    required void Function(String recognizedWords, bool isFinal) onResult,
    required void Function(String status) onStatus,
  }) async {
    try {
      final PermissionStatus micStatus = await Permission.microphone.request();
      if (!micStatus.isGranted) {
        return false;
      }

      if (!_initialized) {
        _initialized = await _speech.initialize(
          onStatus: onStatus,
          onError: (_) => onStatus('notListening'),
        );
      }
      if (!_initialized) {
        return false;
      }

      await _speech.listen(
        listenOptions: SpeechListenOptions(
          localeId: localeId,
          listenFor: const Duration(seconds: 12),
          pauseFor: const Duration(seconds: 3),
        ),
        onResult: (result) {
          onResult(result.recognizedWords, result.finalResult);
        },
      );
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> stopListening() async {
    try {
      await _speech.stop();
    } on MissingPluginException {
      // Safe no-op in tests.
    } on PlatformException {
      // Ignore transient stop error.
    }
  }
}

final speechRecognitionServiceProvider =
    Provider<SpeechRecognitionService>((ref) {
  final PlatformSpeechRecognitionService service =
      PlatformSpeechRecognitionService();
  ref.onDispose(service.stopListening);
  return service;
});