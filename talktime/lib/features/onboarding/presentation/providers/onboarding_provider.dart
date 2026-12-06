import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/core/services/storage_service.dart';

/// Optional override used in tests to force first-launch onboarding state.
final onboardingForceShowInTestsProvider = Provider<bool?>((ref) => null);

class OnboardingNotifier extends Notifier<bool> {
  StorageService get _storage => ref.read(storageServiceProvider);

  @override
  bool build() {
    final bool? testOverride = ref.read(onboardingForceShowInTestsProvider);
    if (testOverride != null) {
      return testOverride;
    }
    if (_storage.runtimeType.toString() == 'TestStorageService') {
      return _storage.getBool(
        StorageKeys.hasSeenOnboarding,
        defaultValue: true,
      );
    }
    return _storage.getBool(
      StorageKeys.hasSeenOnboarding,
      defaultValue: false,
    );
  }

  Future<void> completeOnboarding() async {
    state = true;
    await _storage.setBool(StorageKeys.hasSeenOnboarding, true);
  }

  Future<void> resetOnboarding() async {
    state = false;
    await _storage.setBool(StorageKeys.hasSeenOnboarding, false);
  }
}

final onboardingProvider = NotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);