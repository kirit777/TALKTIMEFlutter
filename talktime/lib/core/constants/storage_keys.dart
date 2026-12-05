class StorageKeys {
  const StorageKeys._();

  // SharedPreferences Keys - Appearance & Language
  static const String themeMode = 'pref_theme_mode';
  static const String languageCode = 'pref_language_code';
  static const String hapticFeedbackEnabled = 'pref_haptic_feedback_enabled';

  // SharedPreferences Keys - Clock & Speech
  static const String activeWatchFaceId = 'pref_active_watch_face_id';
  static const String use24HourFormat = 'pref_use_24_hour_format';
  static const String showSeconds = 'pref_show_seconds';
  static const String showDate = 'pref_show_date';
  static const String talkingClockEnabled = 'pref_talking_clock_enabled';
  static const String announcementIntervalMinutes =
      'pref_announcement_interval_minutes';

  // SharedPreferences Keys - Active Speaking Hours Window (e.g., 8:00 AM - 9:00 PM)
  static const String speakingWindowEnabled = 'pref_speaking_window_enabled';
  static const String speakingWindowStartMinutes =
      'pref_speaking_window_start_minutes';
  static const String speakingWindowEndMinutes =
      'pref_speaking_window_end_minutes';

  // SharedPreferences Keys - Clock Background Wallpaper
  static const String wallpaperEnabled = 'pref_wallpaper_enabled';
  static const String wallpaperUrl = 'pref_wallpaper_url';
  static const String wallpaperScrimOpacity = 'pref_wallpaper_scrim_opacity';

  // Hive Box Names
  static const String settingsBox = 'talktime_settings_box';
  static const String schedulesBox = 'talktime_schedules_box';
  static const String remindersBox = 'talktime_reminders_box';
  static const String historyBox = 'talktime_history_box';
  static const String worldClockBox = 'talktime_world_clock_box';
}