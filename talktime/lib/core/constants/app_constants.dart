class AppConstants {
  const AppConstants._();

  static const String appName = 'TalkTime';
  static const String appVersion = '1.0.0';

  // Navigation Route Paths
  static const String homeRoute = '/';
  static const String onboardingRoute = '/onboarding';
  static const String featuresHubRoute = '/features';
  static const String watchFacesRoute = '/watch-faces';
  static const String widgetsRoute = '/widgets';
  static const String schedulerRoute = '/scheduler';
  static const String announcementHistoryRoute = '/announcement-history';
  static const String voiceSettingsRoute = '/voice-settings';
  static const String voiceControlRoute = '/voice-control';
  static const String remindersRoute = '/reminders';
  static const String utilitiesRoute = '/utilities';
  static const String settingsRoute = '/settings';

  // Supported Preset Announcement Intervals (in minutes)
  static const List<int> presetIntervalsMinutes = [1, 5, 10, 15, 20, 30, 60];

  // Touch Target Minimum (dp)
  static const double minTouchTarget = 52.0;
}