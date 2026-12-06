import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:talktime/core/services/storage_service.dart';
import 'package:talktime/features/talking_clock/domain/tts_settings.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';

class InMemoryBox extends Fake implements Box<dynamic> {
  final Map<dynamic, dynamic> _entries = {};

  @override
  bool get isEmpty => _entries.isEmpty;

  @override
  bool get isNotEmpty => _entries.isNotEmpty;

  @override
  int get length => _entries.length;

  @override
  Iterable<dynamic> get values => _entries.values;

  @override
  Iterable<dynamic> get keys => _entries.keys;

  @override
  dynamic get(dynamic key, {dynamic defaultValue}) =>
      _entries.containsKey(key) ? _entries[key] : defaultValue;

  @override
  Future<void> put(dynamic key, dynamic value) async {
    _entries[key] = value;
  }

  @override
  Future<void> delete(dynamic key) async {
    _entries.remove(key);
  }

  @override
  Future<int> clear() async {
    final int count = _entries.length;
    _entries.clear();
    return count;
  }

  @override
  Map<dynamic, dynamic> toMap() => Map<dynamic, dynamic>.from(_entries);
}

class TestStorageService implements StorageService {
  final Map<String, dynamic> _prefs = {};
  final Map<String, InMemoryBox> _boxes = {};

  @override
  bool getBool(String key, {bool defaultValue = false}) =>
      (_prefs[key] as bool?) ?? defaultValue;

  @override
  Future<bool> setBool(String key, bool value) async {
    _prefs[key] = value;
    return true;
  }

  @override
  int getInt(String key, {int defaultValue = 0}) =>
      (_prefs[key] as int?) ?? defaultValue;

  @override
  Future<bool> setInt(String key, int value) async {
    _prefs[key] = value;
    return true;
  }

  @override
  double getDouble(String key, {double defaultValue = 0.0}) =>
      (_prefs[key] as double?) ?? defaultValue;

  @override
  Future<bool> setDouble(String key, double value) async {
    _prefs[key] = value;
    return true;
  }

  @override
  String getString(String key, {String defaultValue = ''}) =>
      (_prefs[key] as String?) ?? defaultValue;

  @override
  Future<bool> setString(String key, String value) async {
    _prefs[key] = value;
    return true;
  }

  @override
  Box<dynamic> box(String boxName) {
    return _boxes.putIfAbsent(boxName, InMemoryBox.new);
  }

  @override
  Map<String, dynamic> exportAllPreferences() =>
      Map<String, dynamic>.from(_prefs);

  @override
  Future<void> importAllPreferences(Map<String, dynamic> data) async {
    _prefs.addAll(data);
  }
}

class RecordingTtsService implements TtsService {
  final List<SpeechRequest> immediateRequests = [];
  final List<SpeechRequest> queuedRequests = [];
  bool _speaking = false;

  @override
  bool get isSpeaking => _speaking;

  @override
  int get queuedCount => queuedRequests.length;

  @override
  void Function(bool isSpeaking, int queuedCount)? onQueueStateChanged;

  List<String> get spokenPhrases => [
        ...immediateRequests.map((r) => r.text),
        ...queuedRequests.map((r) => r.text),
      ];

  List<String> get spokenLocales => [
        ...immediateRequests.map((r) => r.ttsLocale),
        ...queuedRequests.map((r) => r.ttsLocale),
      ];

  @override
  Future<List<TtsVoiceOption>> getInstalledVoices() async => const [
        TtsVoiceOption(name: 'en-us-x-sfg-local', locale: 'en-US'),
        TtsVoiceOption(name: 'gu-in-x-guf-local', locale: 'gu-IN'),
      ];

  @override
  Future<void> speakImmediate(SpeechRequest request) async {
    _speaking = true;
    onQueueStateChanged?.call(true, queuedRequests.length);
    immediateRequests.add(request);
    _speaking = false;
    onQueueStateChanged?.call(false, queuedRequests.length);
  }

  @override
  Future<void> enqueue(SpeechRequest request) async {
    if (request.dedupeKey != null &&
        queuedRequests.any((r) => r.dedupeKey == request.dedupeKey)) {
      return;
    }
    queuedRequests.add(request);
  }

  @override
  Future<void> stopAll() async {
    queuedRequests.clear();
    _speaking = false;
    onQueueStateChanged?.call(false, 0);
  }
}