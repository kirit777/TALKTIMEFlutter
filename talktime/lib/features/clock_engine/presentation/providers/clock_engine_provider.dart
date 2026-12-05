import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/features/clock_engine/services/clock_service.dart';

final clockServiceProvider = Provider<ClockService>((ref) {
  return const SystemClockService();
});

class ClockTickerNotifier extends Notifier<DateTime> {
  Timer? _periodicTimer;
  Timer? _alignmentTimer;

  ClockService get _clockService => ref.read(clockServiceProvider);

  @override
  DateTime build() {
    _cancelTimers();
    final DateTime initial = _clockService.now();

    // Align ticks to the top of the next second for low-jitter updates.
    final int msUntilNextSecond = 1000 - initial.millisecond;
    _alignmentTimer = Timer(Duration(milliseconds: msUntilNextSecond), () {
      if (!ref.mounted) return;
      state = _clockService.now();
      _periodicTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (ref.mounted) {
          state = _clockService.now();
        }
      });
    });

    ref.onDispose(_cancelTimers);
    return initial;
  }

  void _cancelTimers() {
    _alignmentTimer?.cancel();
    _alignmentTimer = null;
    _periodicTimer?.cancel();
    _periodicTimer = null;
  }
}

final clockTickerProvider = NotifierProvider<ClockTickerNotifier, DateTime>(
  ClockTickerNotifier.new,
);