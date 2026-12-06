import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:talktime/features/talking_clock/domain/tts_settings.dart';

class SpeechRequest {
  const SpeechRequest({
    required this.text,
    required this.ttsLocale,
    required this.rate,
    required this.pitch,
    required this.volume,
    this.voice,
    this.playChimeFirst = false,
    this.dedupeKey,
  });

  final String text;
  final String ttsLocale;
  final double rate;
  final double pitch;
  final double volume;
  final TtsVoiceOption? voice;
  final bool playChimeFirst;
  final String? dedupeKey;
}

abstract class TtsService {
  bool get isSpeaking;
  int get queuedCount;
  void Function(bool isSpeaking, int queuedCount)? onQueueStateChanged;

  Future<List<TtsVoiceOption>> getInstalledVoices();
  Future<void> speakImmediate(SpeechRequest request);
  Future<void> enqueue(SpeechRequest request);
  Future<void> stopAll();
}

/// Production TTS engine with strict anti-overlap queuing and native acoustic chime.
class PlatformTtsService implements TtsService {
  PlatformTtsService() : _tts = FlutterTts();

  static const MethodChannel _chimeChannel = MethodChannel(
    'com.talktime.talktime/background_clock',
  );

  final FlutterTts _tts;
  final Queue<SpeechRequest> _queue = Queue<SpeechRequest>();
  bool _isProcessing = false;
  bool _handlerBound = false;
  Completer<void>? _utteranceCompleter;

  @override
  bool get isSpeaking => _isProcessing;

  @override
  int get queuedCount => _queue.length;

  @override
  void Function(bool isSpeaking, int queuedCount)? onQueueStateChanged;

  void _notifyState() {
    onQueueStateChanged?.call(_isProcessing, _queue.length);
  }

  Future<void> _ensureHandlers() async {
    if (_handlerBound) return;
    _handlerBound = true;
    try {
      await _tts.awaitSpeakCompletion(true);
      _tts.setCompletionHandler(() {
        _utteranceCompleter?.complete();
        _utteranceCompleter = null;
      });
      _tts.setCancelHandler(() {
        _utteranceCompleter?.complete();
        _utteranceCompleter = null;
      });
      _tts.setErrorHandler((_) {
        _utteranceCompleter?.complete();
        _utteranceCompleter = null;
      });
    } on MissingPluginException {
      // Safe no-op in headless widget test runs.
    } on PlatformException {
      // Handled safely on platforms with delayed engine init.
    }
  }

  @override
  Future<List<TtsVoiceOption>> getInstalledVoices() async {
    try {
      final dynamic rawVoices = await _tts.getVoices;
      if (rawVoices is! List) return const [];
      final List<TtsVoiceOption> parsed = [];
      for (final dynamic item in rawVoices) {
        if (item is Map) {
          final String name = (item['name'] ?? '').toString().trim();
          final String locale = (item['locale'] ?? '').toString().trim();
          if (name.isNotEmpty && locale.isNotEmpty) {
            parsed.add(TtsVoiceOption(name: name, locale: locale));
          }
        }
      }
      parsed.sort((a, b) => a.displayLabel.compareTo(b.displayLabel));
      return parsed;
    } on MissingPluginException {
      return const [];
    } on PlatformException {
      return const [];
    }
  }

  @override
  Future<void> speakImmediate(SpeechRequest request) async {
    _queue.clear();
    _utteranceCompleter?.complete();
    _utteranceCompleter = null;
    try {
      await _tts.stop();
    } on MissingPluginException {
      // Safe no-op in tests.
    } on PlatformException {
      // Ignore transient stop error.
    }
    _queue.add(request);
    _notifyState();
    await _drainQueue();
  }

  @override
  Future<void> enqueue(SpeechRequest request) async {
    if (request.dedupeKey != null &&
        _queue.any((item) => item.dedupeKey == request.dedupeKey)) {
      return;
    }
    _queue.add(request);
    _notifyState();
    if (!_isProcessing) {
      await _drainQueue();
    }
  }

  Future<void> _drainQueue() async {
    if (_isProcessing) return;
    _isProcessing = true;
    _notifyState();
    await _ensureHandlers();

    try {
      while (_queue.isNotEmpty) {
        final SpeechRequest current = _queue.removeFirst();
        _notifyState();

        if (current.playChimeFirst) {
          await _playNativeChime();
        }

        await _speakSingle(current);
      }
    } finally {
      _isProcessing = false;
      _notifyState();
    }
  }

  Future<void> _playNativeChime() async {
    try {
      await _chimeChannel.invokeMethod<void>('playChime');
      await Future<void>.delayed(const Duration(milliseconds: 350));
    } on MissingPluginException {
      // Safe no-op in tests.
    } on PlatformException {
      // Ignore if platform audio is muted.
    }
  }

  Future<void> _speakSingle(SpeechRequest request) async {
    try {
      await _tts.setLanguage(request.ttsLocale);
      await _tts.setSpeechRate(request.rate.clamp(0.1, 1.0));
      await _tts.setPitch(request.pitch.clamp(0.5, 2.0));
      await _tts.setVolume(request.volume.clamp(0.0, 1.0));

      if (request.voice != null) {
        await _tts.setVoice({
          'name': request.voice!.name,
          'locale': request.voice!.locale,
        });
      }

      final Completer<void> completer = Completer<void>();
      _utteranceCompleter = completer;

      final dynamic result = await _tts.speak(request.text);
      if (result == 1 && !completer.isCompleted) {
        await completer.future.timeout(
          const Duration(seconds: 12),
          onTimeout: () {},
        );
      }
    } on MissingPluginException {
      // Safe no-op in widget test environment.
    } on PlatformException catch (e) {
      debugPrint('PlatformTtsService error: ${e.message}');
    } finally {
      _utteranceCompleter = null;
    }
  }

  @override
  Future<void> stopAll() async {
    _queue.clear();
    _utteranceCompleter?.complete();
    _utteranceCompleter = null;
    _isProcessing = false;
    _notifyState();
    try {
      await _tts.stop();
    } on MissingPluginException {
      // Safe no-op in tests.
    } on PlatformException {
      // Ignore platform stop error.
    }
  }
}

final ttsServiceProvider = Provider<TtsService>((ref) {
  final PlatformTtsService service = PlatformTtsService();
  ref.onDispose(service.stopAll);
  return service;
});