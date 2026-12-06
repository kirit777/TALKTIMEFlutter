import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/services/storage_service.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/talking_clock/presentation/providers/tts_provider.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';
import 'package:talktime/features/utilities/domain/world_clock_city.dart';

// ==================== 1. WORLD CLOCK PROVIDER ====================

class WorldClockNotifier extends Notifier<List<WorldClockCity>> {
  StorageService get _storage => ref.read(storageServiceProvider);

  @override
  List<WorldClockCity> build() {
    final box = _storage.box(StorageKeys.worldClockBox);
    if (box.isEmpty) {
      final List<WorldClockCity> defaults = WorldClockCity.defaultSelected();
      for (final WorldClockCity city in defaults) {
        box.put(city.id, city.toMap());
      }
      return defaults;
    }

    final List<WorldClockCity> loaded = [];
    for (final dynamic value in box.values) {
      if (value is Map) {
        loaded.add(WorldClockCity.fromMap(value));
      }
    }
    return loaded;
  }

  Future<void> _persist(List<WorldClockCity> cities) async {
    state = cities;
    final box = _storage.box(StorageKeys.worldClockBox);
    await box.clear();
    for (final WorldClockCity city in cities) {
      await box.put(city.id, city.toMap());
    }
  }

  Future<void> addCity(WorldClockCity city) async {
    if (state.any((c) => c.id == city.id)) return;
    await _persist([...state, city]);
  }

  Future<void> removeCity(String cityId) async {
    await _persist(state.where((c) => c.id != cityId).toList());
  }

  Future<void> speakCityTime(
    WorldClockCity city, [
    DateTime? overrideNow,
  ]) async {
    final DateTime now = overrideNow ?? DateTime.now();
    final AppLanguage language = ref.read(localeProvider);
    final bool use24h = ref.read(homeDashboardProvider).use24HourFormat;
    final ttsSettings = ref.read(ttsSettingsProvider);

    final String phrase = city.buildSpokenCityTime(
      referenceLocalNow: now,
      use24HourFormat: use24h,
      language: language,
    );

    await ref.read(ttsServiceProvider).speakImmediate(
          SpeechRequest(
            text: phrase,
            ttsLocale: language.ttsLocale,
            rate: ttsSettings.speechRate,
            pitch: ttsSettings.speechPitch,
            volume: ttsSettings.speechVolume,
            voice: ttsSettings.selectedVoice,
          ),
        );
  }
}

final worldClockProvider =
    NotifierProvider<WorldClockNotifier, List<WorldClockCity>>(
  WorldClockNotifier.new,
);

// ==================== 2. PRECISION STOPWATCH PROVIDER ====================

class StopwatchLap {
  const StopwatchLap({
    required this.lapNumber,
    required this.lapSplit,
    required this.totalElapsed,
  });

  final int lapNumber;
  final Duration lapSplit;
  final Duration totalElapsed;
}

class StopwatchState {
  const StopwatchState({
    required this.elapsed,
    required this.isRunning,
    required this.laps,
    required this.speakLapsAloud,
  });

  final Duration elapsed;
  final bool isRunning;
  final List<StopwatchLap> laps;
  final bool speakLapsAloud;

  StopwatchState copyWith({
    Duration? elapsed,
    bool? isRunning,
    List<StopwatchLap>? laps,
    bool? speakLapsAloud,
  }) {
    return StopwatchState(
      elapsed: elapsed ?? this.elapsed,
      isRunning: isRunning ?? this.isRunning,
      laps: laps ?? this.laps,
      speakLapsAloud: speakLapsAloud ?? this.speakLapsAloud,
    );
  }

  static String formatDuration(Duration d) {
    final int hours = d.inHours;
    final int minutes = d.inMinutes.remainder(60);
    final int seconds = d.inSeconds.remainder(60);
    final int centiseconds = (d.inMilliseconds.remainder(1000)) ~/ 10;

    final String mStr = minutes.toString().padLeft(2, '0');
    final String sStr = seconds.toString().padLeft(2, '0');
    final String csStr = centiseconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$mStr:$sStr.$csStr';
    }
    return '$mStr:$sStr.$csStr';
  }
}

class StopwatchNotifier extends Notifier<StopwatchState> {
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _ticker;

  @override
  StopwatchState build() {
    ref.onDispose(() {
      _ticker?.cancel();
      _stopwatch.stop();
    });

    return const StopwatchState(
      elapsed: Duration.zero,
      isRunning: false,
      laps: [],
      speakLapsAloud: true,
    );
  }

  void start() {
    if (state.isRunning) return;
    _stopwatch.start();
    _ticker ??= Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (ref.mounted) {
        state = state.copyWith(elapsed: _stopwatch.elapsed);
      }
    });
    state = state.copyWith(isRunning: true);
  }

  void pause() {
    if (!state.isRunning) return;
    _stopwatch.stop();
    _ticker?.cancel();
    _ticker = null;
    state = state.copyWith(
      isRunning: false,
      elapsed: _stopwatch.elapsed,
    );
  }

  void reset() {
    _stopwatch.stop();
    _stopwatch.reset();
    _ticker?.cancel();
    _ticker = null;
    state = state.copyWith(
      isRunning: false,
      elapsed: Duration.zero,
      laps: const [],
    );
  }

  void setSpeakLapsAloud(bool value) {
    state = state.copyWith(speakLapsAloud: value);
  }

  Future<void> recordLap() async {
    final Duration total = _stopwatch.elapsed;
    final Duration previousTotal =
        state.laps.isNotEmpty ? state.laps.first.totalElapsed : Duration.zero;
    final Duration split = total - previousTotal;
    final int lapNum = state.laps.length + 1;

    final StopwatchLap lap = StopwatchLap(
      lapNumber: lapNum,
      lapSplit: split,
      totalElapsed: total,
    );

    state = state.copyWith(
      elapsed: total,
      laps: [lap, ...state.laps],
    );

    if (state.speakLapsAloud) {
      final AppLanguage language = ref.read(localeProvider);
      final ttsSettings = ref.read(ttsSettingsProvider);
      final String spokenSeconds =
          (split.inMilliseconds / 1000.0).toStringAsFixed(1);
      await ref.read(ttsServiceProvider).enqueue(
            SpeechRequest(
              text: 'Lap $lapNum: $spokenSeconds seconds.',
              ttsLocale: language.ttsLocale,
              rate: ttsSettings.speechRate,
              pitch: ttsSettings.speechPitch,
              volume: ttsSettings.speechVolume,
              voice: ttsSettings.selectedVoice,
            ),
          );
    }
  }
}

final stopwatchProvider =
    NotifierProvider<StopwatchNotifier, StopwatchState>(
  StopwatchNotifier.new,
);

// ==================== 3. COUNTDOWN TIMER PROVIDER ====================

class CountdownTimerState {
  const CountdownTimerState({
    required this.totalDuration,
    required this.remainingDuration,
    required this.isRunning,
    required this.isCompleted,
    required this.label,
    required this.speakAlertsEnabled,
  });

  final Duration totalDuration;
  final Duration remainingDuration;
  final bool isRunning;
  final bool isCompleted;
  final String label;
  final bool speakAlertsEnabled;

  double get progress {
    if (totalDuration.inSeconds <= 0) return 0.0;
    return (remainingDuration.inSeconds / totalDuration.inSeconds)
        .clamp(0.0, 1.0);
  }

  String get formattedRemaining {
    final int hours = remainingDuration.inHours;
    final int minutes = remainingDuration.inMinutes.remainder(60);
    final int seconds = remainingDuration.inSeconds.remainder(60);
    final String mStr = minutes.toString().padLeft(2, '0');
    final String sStr = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$mStr:$sStr';
    }
    return '$mStr:$sStr';
  }

  CountdownTimerState copyWith({
    Duration? totalDuration,
    Duration? remainingDuration,
    bool? isRunning,
    bool? isCompleted,
    String? label,
    bool? speakAlertsEnabled,
  }) {
    return CountdownTimerState(
      totalDuration: totalDuration ?? this.totalDuration,
      remainingDuration: remainingDuration ?? this.remainingDuration,
      isRunning: isRunning ?? this.isRunning,
      isCompleted: isCompleted ?? this.isCompleted,
      label: label ?? this.label,
      speakAlertsEnabled: speakAlertsEnabled ?? this.speakAlertsEnabled,
    );
  }
}

class CountdownTimerNotifier extends Notifier<CountdownTimerState> {
  Timer? _ticker;

  @override
  CountdownTimerState build() {
    ref.onDispose(() {
      _ticker?.cancel();
    });

    return const CountdownTimerState(
      totalDuration: Duration(minutes: 5),
      remainingDuration: Duration(minutes: 5),
      isRunning: false,
      isCompleted: false,
      label: '',
      speakAlertsEnabled: true,
    );
  }

  void setDuration(Duration duration) {
    if (duration <= Duration.zero) return;
    _ticker?.cancel();
    _ticker = null;
    state = state.copyWith(
      totalDuration: duration,
      remainingDuration: duration,
      isRunning: false,
      isCompleted: false,
    );
  }

  void setLabel(String value) {
    state = state.copyWith(label: value);
  }

  void setSpeakAlertsEnabled(bool value) {
    state = state.copyWith(speakAlertsEnabled: value);
  }

  void start() {
    if (state.isRunning) return;
    final Duration startFrom = state.remainingDuration > Duration.zero
        ? state.remainingDuration
        : state.totalDuration;
    state = state.copyWith(
      remainingDuration: startFrom,
      isRunning: true,
      isCompleted: false,
    );
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void pause() {
    _ticker?.cancel();
    _ticker = null;
    state = state.copyWith(isRunning: false);
  }

  void reset() {
    _ticker?.cancel();
    _ticker = null;
    state = state.copyWith(
      remainingDuration: state.totalDuration,
      isRunning: false,
      isCompleted: false,
    );
  }

  void _onTick() {
    if (!ref.mounted) return;
    final Duration nextRemaining =
        state.remainingDuration - const Duration(seconds: 1);

    if (nextRemaining <= Duration.zero) {
      _ticker?.cancel();
      _ticker = null;
      state = state.copyWith(
        remainingDuration: Duration.zero,
        isRunning: false,
        isCompleted: true,
      );
      if (state.speakAlertsEnabled) {
        final String title =
            state.label.trim().isEmpty ? 'Timer' : state.label.trim();
        _speakCue('$title finished!', playChime: true);
      }
      return;
    }

    state = state.copyWith(remainingDuration: nextRemaining);

    if (state.speakAlertsEnabled) {
      final int totalSec = state.totalDuration.inSeconds;
      final int remSec = nextRemaining.inSeconds;
      if (totalSec >= 120 && remSec == totalSec ~/ 2) {
        _speakCue('Halfway remaining.');
      } else if (remSec == 10) {
        _speakCue('10 seconds remaining.');
      }
    }
  }

  void _speakCue(String text, {bool playChime = false}) {
    final AppLanguage language = ref.read(localeProvider);
    final ttsSettings = ref.read(ttsSettingsProvider);
    ref.read(ttsServiceProvider).enqueue(
          SpeechRequest(
            text: text,
            ttsLocale: language.ttsLocale,
            rate: ttsSettings.speechRate,
            pitch: ttsSettings.speechPitch,
            volume: ttsSettings.speechVolume,
            voice: ttsSettings.selectedVoice,
            playChimeFirst: playChime,
          ),
        );
  }
}

final countdownTimerProvider =
    NotifierProvider<CountdownTimerNotifier, CountdownTimerState>(
  CountdownTimerNotifier.new,
);