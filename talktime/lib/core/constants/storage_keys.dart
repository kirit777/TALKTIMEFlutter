class StorageKeys {
  const StorageKeys._();

  // SharedPreferences Keys - First-Time Onboarding
  static const String hasSeenOnboarding = 'pref_has_seen_onboarding';

  // SharedPreferences Keys - Appearance & Language
  static const String themeMode = 'pref_theme_mode';
  static const String languageCode = 'pref_language_code';
  static const String hapticFeedbackEnabled = 'pref_haptic_feedback_enabled';

  // SharedPreferences Keys - Clock & Schedule
  static const String activeWatchFaceId = 'pref_active_watch_face_id';
  static const String use24HourFormat = 'pref_use_24_hour_format';
  static const String showSeconds = 'pref_show_seconds';
  static const String showDate = 'pref_show_date';
  static const String talkingClockEnabled = 'pref_talking_clock_enabled';
  static const String announcementIntervalMinutes =
      'pref_announcement_interval_minutes';

  // SharedPreferences Keys - Watch Face Customization & Favorites
  static const String favoriteWatchFaceIds = 'pref_favorite_watch_face_ids';
  static const String customClockAccentColor = 'pref_custom_clock_accent_color';
  static const String customClockDialColor = 'pref_custom_clock_dial_color';
  static const String clockTypographyStyle = 'pref_clock_typography_style';

  // SharedPreferences Keys - Home Screen Widgets
  static const String widgetShowDate = 'pref_widget_show_date';
  static const String widgetTapSpeaksImmediately =
      'pref_widget_tap_speaks_immediately';
  static const String widgetDarkTheme = 'pref_widget_dark_theme';
  static const String widgetTransparentBackground =
      'pref_widget_transparent_background';

  // SharedPreferences Keys - Optional Voice Control
  static const String voiceControlHomeShortcut =
      'pref_voice_control_home_shortcut';

  // SharedPreferences Keys - Backup & Restore
  static const String lastLocalBackupJson = 'pref_last_local_backup_json';
  static const String lastLocalBackupTimestamp =
      'pref_last_local_backup_timestamp';

  // SharedPreferences Keys - Active Speaking Hours Window
  static const String speakingWindowEnabled = 'pref_speaking_window_enabled';
  static const String speakingWindowStartMinutes =
      'pref_speaking_window_start_minutes';
  static const String speakingWindowEndMinutes =
      'pref_speaking_window_end_minutes';

  // SharedPreferences Keys - Quiet Hours & Daily Briefing
  static const String quietHoursEnabled = 'pref_quiet_hours_enabled';
  static const String quietHoursStartMinutes = 'pref_quiet_hours_start_minutes';
  static const String quietHoursEndMinutes = 'pref_quiet_hours_end_minutes';
  static const String dailyBriefingEnabled = 'pref_daily_briefing_enabled';
  static const String dailyBriefingMinutes = 'pref_daily_briefing_minutes';
  static const String dailyCustomMessage = 'pref_daily_custom_message';
  static const String schedulesSeeded = 'pref_schedules_seeded';

  // SharedPreferences Keys - Voice & TTS Engine
  static const String speechRate = 'pref_tts_speech_rate';
  static const String speechPitch = 'pref_tts_speech_pitch';
  static const String speechVolume = 'pref_tts_speech_volume';
  static const String selectedVoiceName = 'pref_tts_voice_name';
  static const String selectedVoiceLocale = 'pref_tts_voice_locale';
  static const String announcementFormat = 'pref_tts_announcement_format';
  static const String hourlyChimeEnabled = 'pref_tts_hourly_chime_enabled';
  static const String includeAmPm = 'pref_tts_include_am_pm';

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