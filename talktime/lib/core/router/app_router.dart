import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:talktime/core/constants/app_constants.dart';
import 'package:talktime/features/features_hub/presentation/screens/features_hub_screen.dart';
import 'package:talktime/features/home/presentation/screens/home_screen.dart';
import 'package:talktime/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:talktime/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:talktime/features/reminders/presentation/screens/reminders_screen.dart';
import 'package:talktime/features/scheduler/presentation/screens/announcement_history_screen.dart';
import 'package:talktime/features/scheduler/presentation/screens/scheduler_screen.dart';
import 'package:talktime/features/settings/presentation/screens/settings_screen.dart';
import 'package:talktime/features/talking_clock/presentation/screens/voice_settings_screen.dart';
import 'package:talktime/features/utilities/presentation/screens/utilities_screen.dart';
import 'package:talktime/features/voice_control/presentation/screens/voice_control_screen.dart';
import 'package:talktime/features/watch_faces/presentation/screens/watch_faces_screen.dart';
import 'package:talktime/features/widgets_bridge/presentation/screens/widgets_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final bool hasSeenOnboarding = ref.read(onboardingProvider);

  return GoRouter(
    initialLocation: hasSeenOnboarding
        ? AppConstants.homeRoute
        : AppConstants.onboardingRoute,
    routes: [
      GoRoute(
        path: AppConstants.homeRoute,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppConstants.onboardingRoute,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppConstants.featuresHubRoute,
        name: 'featuresHub',
        builder: (context, state) => const FeaturesHubScreen(),
      ),
      GoRoute(
        path: AppConstants.watchFacesRoute,
        name: 'watchFaces',
        builder: (context, state) => const WatchFacesScreen(),
      ),
      GoRoute(
        path: AppConstants.widgetsRoute,
        name: 'widgets',
        builder: (context, state) => const WidgetsScreen(),
      ),
      GoRoute(
        path: AppConstants.schedulerRoute,
        name: 'scheduler',
        builder: (context, state) => const SchedulerScreen(),
      ),
      GoRoute(
        path: AppConstants.announcementHistoryRoute,
        name: 'announcementHistory',
        builder: (context, state) => const AnnouncementHistoryScreen(),
      ),
      GoRoute(
        path: AppConstants.voiceSettingsRoute,
        name: 'voiceSettings',
        builder: (context, state) => const VoiceSettingsScreen(),
      ),
      GoRoute(
        path: AppConstants.voiceControlRoute,
        name: 'voiceControl',
        builder: (context, state) => const VoiceControlScreen(),
      ),
      GoRoute(
        path: AppConstants.remindersRoute,
        name: 'reminders',
        builder: (context, state) => const RemindersScreen(),
      ),
      GoRoute(
        path: AppConstants.utilitiesRoute,
        name: 'utilities',
        builder: (context, state) => const UtilitiesScreen(),
      ),
      GoRoute(
        path: AppConstants.settingsRoute,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});