import 'package:intl/intl.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/features/talking_clock/domain/tts_settings.dart';

class AppLocalizations {
  const AppLocalizations(this.language);

  final AppLanguage language;

  String text(String key) {
    final Map<String, String> langMap =
        _translations[language.code] ?? _translations['en']!;
    return langMap[key] ?? _translations['en']![key] ?? key;
  }

  String intervalLabel(int minutes) {
    if (minutes == 60) {
      return text('every_hour');
    }
    return text('every_n_min').replaceAll('{n}', '$minutes');
  }

  String nextAnnouncementLabel(String formattedTime) {
    return text('next_announcement_at').replaceAll('{time}', formattedTime);
  }

  String buildSpokenTimeAnnouncement({
    required DateTime timestamp,
    required bool use24HourFormat,
    required bool includeDate,
    AnnouncementFormat format = AnnouncementFormat.greetingAndTime,
    bool includeAmPm = true,
  }) {
    final int hour24 = timestamp.hour;
    final int hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final String minPadded = timestamp.minute.toString().padLeft(2, '0');
    final String time24 = '${hour24.toString().padLeft(2, '0')}:$minPadded';
    final bool isMorning = hour24 < 12;
    final bool isAfternoon = hour24 >= 12 && hour24 < 17;

    switch (language) {
      case AppLanguage.english:
        final String greeting = isMorning
            ? 'Good morning.'
            : isAfternoon
                ? 'Good afternoon.'
                : 'Good evening.';
        final String timePart = use24HourFormat
            ? time24
            : includeAmPm
                ? DateFormat('h:mm a').format(timestamp)
                : DateFormat('h:mm').format(timestamp);
        final String datePart = DateFormat('EEEE, MMMM d').format(timestamp);

        if (format == AnnouncementFormat.concise) {
          return 'It is $timePart.';
        }
        if (format == AnnouncementFormat.detailed) {
          return includeDate
              ? '$greeting It is $timePart on $datePart.'
              : '$greeting It is $timePart.';
        }
        return includeDate
            ? '$greeting The time is $timePart. Today is $datePart.'
            : '$greeting The time is $timePart.';

      case AppLanguage.mandarin:
        final String period = includeAmPm && !use24HourFormat
            ? (isMorning
                ? '上午'
                : isAfternoon
                    ? '下午'
                    : '晚上')
            : '';
        final String hStr = use24HourFormat ? '$hour24点' : '$period$hour12点';
        final String mStr = timestamp.minute == 0 ? '整' : '${timestamp.minute}分';
        if (format == AnnouncementFormat.concise) {
          return '$hStr$mStr。';
        }
        final String dStr = includeDate
            ? ' 今天是${timestamp.month}月${timestamp.day}日。'
            : '';
        return '现在时间是$hStr$mStr。$dStr';

      case AppLanguage.hindi:
        final String period = includeAmPm && !use24HourFormat
            ? (isMorning
                ? 'सुबह के '
                : isAfternoon
                    ? 'दोपहर के '
                    : 'शाम के ')
            : '';
        final String t = use24HourFormat
            ? '$hour24 बजकर ${timestamp.minute} मिनट'
            : '$period$hour12 बजकर ${timestamp.minute} मिनट';
        if (format == AnnouncementFormat.concise) {
          return 'समय है $t।';
        }
        final String d = includeDate
            ? ' आज ${timestamp.day}/${timestamp.month}/${timestamp.year} है।'
            : '';
        return 'नमस्ते। अभी समय है $t।$d';

      case AppLanguage.spanish:
        final String greeting = isMorning
            ? 'Buenos días.'
            : isAfternoon
                ? 'Buenas tardes.'
                : 'Buenas noches.';
        final String t = use24HourFormat
            ? time24
            : includeAmPm
                ? DateFormat('h:mm a').format(timestamp)
                : DateFormat('h:mm').format(timestamp);
        if (format == AnnouncementFormat.concise) {
          return 'Son las $t.';
        }
        final String d = includeDate
            ? ' Hoy es ${timestamp.day}/${timestamp.month}/${timestamp.year}.'
            : '';
        return '$greeting Son las $t.$d';

      case AppLanguage.arabic:
        final String greeting = isMorning ? 'صباح الخير.' : 'مساء الخير.';
        final String period = includeAmPm && !use24HourFormat
            ? (isMorning ? ' صباحاً' : ' مساءً')
            : '';
        final String t = use24HourFormat ? time24 : '$hour12:$minPadded$period';
        if (format == AnnouncementFormat.concise) {
          return 'الساعة $t.';
        }
        final String d = includeDate
            ? ' اليوم هو ${timestamp.day}/${timestamp.month}/${timestamp.year}.'
            : '';
        return '$greeting الساعة الآن $t.$d';

      case AppLanguage.french:
        final String greeting = isMorning ? 'Bonjour.' : 'Bonsoir.';
        final String suffix = includeAmPm && !use24HourFormat
            ? (isMorning ? ' du matin' : ' du soir')
            : '';
        final String t = use24HourFormat
            ? '${hour24}h$minPadded'
            : '${hour12}h$minPadded$suffix';
        if (format == AnnouncementFormat.concise) {
          return 'Il est $t.';
        }
        final String d = includeDate
            ? ' Nous sommes le ${timestamp.day}/${timestamp.month}/${timestamp.year}.'
            : '';
        return '$greeting Il est $t.$d';

      case AppLanguage.bengali:
        final String period = includeAmPm && !use24HourFormat
            ? (isMorning
                ? 'সকাল '
                : isAfternoon
                    ? 'দুপুর '
                    : 'সন্ধ্যা ')
            : '';
        final String t = use24HourFormat
            ? '$hour24 টা ${timestamp.minute} মিনিট'
            : '$period$hour12 টা ${timestamp.minute} মিনিট';
        if (format == AnnouncementFormat.concise) {
          return 'সময় $t।';
        }
        final String d = includeDate
            ? ' আজ ${timestamp.day}/${timestamp.month}/${timestamp.year}।'
            : '';
        return 'নমস্কার। এখন সময় $t।$d';

      case AppLanguage.portuguese:
        final String greeting = isMorning
            ? 'Bom dia.'
            : isAfternoon
                ? 'Boa tarde.'
                : 'Boa noite.';
        final String t = use24HourFormat
            ? time24
            : includeAmPm
                ? DateFormat('h:mm a').format(timestamp)
                : DateFormat('h:mm').format(timestamp);
        if (format == AnnouncementFormat.concise) {
          return 'São $t.';
        }
        final String d = includeDate
            ? ' Hoje é ${timestamp.day}/${timestamp.month}/${timestamp.year}.'
            : '';
        return '$greeting Agora são $t.$d';

      case AppLanguage.russian:
        final String greeting = isMorning
            ? 'Доброе утро.'
            : isAfternoon
                ? 'Добрый день.'
                : 'Добрый вечер.';
        final String suffix = includeAmPm && !use24HourFormat
            ? (isMorning ? ' утра' : ' вечера')
            : '';
        final String t = use24HourFormat ? time24 : '$hour12:$minPadded$suffix';
        if (format == AnnouncementFormat.concise) {
          return 'Сейчас $t.';
        }
        final String d = includeDate
            ? ' Сегодня ${timestamp.day}.${timestamp.month}.${timestamp.year}.'
            : '';
        return '$greeting Сейчас $t.$d';

      case AppLanguage.urdu:
        final String period = includeAmPm && !use24HourFormat
            ? (isMorning
                ? 'صبح کے '
                : isAfternoon
                    ? 'دوپہر کے '
                    : 'شام کے ')
            : '';
        final String t = use24HourFormat
            ? '$hour24 بج کر ${timestamp.minute} منٹ'
            : '$period$hour12 بج کر ${timestamp.minute} منٹ';
        if (format == AnnouncementFormat.concise) {
          return 'وقت $t ہے۔';
        }
        final String d = includeDate
            ? ' آج ${timestamp.day}/${timestamp.month}/${timestamp.year} ہے۔'
            : '';
        return 'السلام علیکم۔ اس وقت $t ہوئے ہیں۔$d';

      case AppLanguage.indonesian:
        final String greeting = isMorning
            ? 'Selamat pagi.'
            : isAfternoon
                ? 'Selamat siang.'
                : 'Selamat malam.';
        final String suffix = includeAmPm && !use24HourFormat
            ? (isMorning ? ' pagi' : ' malam')
            : '';
        final String t = use24HourFormat ? time24 : '$hour12:$minPadded$suffix';
        if (format == AnnouncementFormat.concise) {
          return 'Pukul $t.';
        }
        final String d = includeDate
            ? ' Hari ini tanggal ${timestamp.day}/${timestamp.month}/${timestamp.year}.'
            : '';
        return '$greeting Sekarang pukul $t.$d';

      case AppLanguage.german:
        final String greeting = isMorning
            ? 'Guten Morgen.'
            : isAfternoon
                ? 'Guten Tag.'
                : 'Guten Abend.';
        final String suffix = includeAmPm && !use24HourFormat
            ? (isMorning ? ' morgens' : ' abends')
            : '';
        final String t = use24HourFormat
            ? '$hour24 Uhr $minPadded'
            : '$hour12 Uhr $minPadded$suffix';
        if (format == AnnouncementFormat.concise) {
          return 'Es ist $t.';
        }
        final String d = includeDate
            ? ' Heute ist der ${timestamp.day}.${timestamp.month}.${timestamp.year}.'
            : '';
        return '$greeting Es ist $t.$d';

      case AppLanguage.japanese:
        final String period =
            includeAmPm && !use24HourFormat ? (isMorning ? '午前' : '午後') : '';
        final String t = use24HourFormat
            ? '$hour24時${timestamp.minute}分'
            : '$period$hour12時${timestamp.minute}分';
        if (format == AnnouncementFormat.concise) {
          return '$tです。';
        }
        final String d = includeDate
            ? ' 今日は${timestamp.month}月${timestamp.day}日です。'
            : '';
        return '現在の時刻は$tです。$d';

      case AppLanguage.gujarati:
        final String period = includeAmPm && !use24HourFormat
            ? (isMorning
                ? 'સવારના '
                : isAfternoon
                    ? 'બપોરના '
                    : 'સાંજના ')
            : '';
        final String t = use24HourFormat
            ? '$hour24 વાગ્યે ${timestamp.minute} મિનિટ'
            : '$period$hour12 વાગ્યે ${timestamp.minute} મિનિટ';
        if (format == AnnouncementFormat.concise) {
          return 'સમય $t છે.';
        }
        final String d = includeDate
            ? ' આજે તારીખ ${timestamp.day}/${timestamp.month}/${timestamp.year} છે.'
            : '';
        return 'નમસ્તે. અત્યારે સમય $t થયો છે.$d';
    }
  }

  static const Map<String, Map<String, String>> _translations = {
    'en': {
      'app_title': 'TalkTime',
      'speak_time_now': 'Speak Time Now',
      'speaking': 'Speaking...',
      'tap_to_speak': 'Tap anywhere on clock to speak time',
      'switch_theme': 'Switch Color Theme',
      'select_language': 'Select Language',
      'watch_faces': 'Watch Faces',
      'widgets_title': 'Home Screen Widgets',
      'widgets_subtitle': 'Small, Medium & Large native Android & iOS widgets',
      'widget_preview_small': 'Small Widget (2×1)',
      'widget_preview_medium': 'Medium Widget (4×2)',
      'widget_preview_large': 'Large Selected Watch Face Widget (4×4)',
      'widget_show_date': 'Show Date on Widget',
      'widget_tap_speaks': 'Speak Time Immediately on Widget Tap',
      'widget_tap_speaks_desc':
          'Opens TalkTime and announces the current time aloud automatically',
      'widget_dark_surface': 'Dark Widget Card Surface',
      'pin_android_widget': 'Add Widget to Home Screen',
      'sync_widgets_now': 'Sync Widgets Now',
      'widget_platform_note':
          'OS Platform Note: Android TextClock and iOS WidgetKit update displayed time automatically via system timelines without draining battery. Custom watch face dials sync whenever you update your face or theme.',
      'customize_face': 'Customize Style',
      'customize_studio': 'Watch Face Studio',
      'accent_color': 'Accent & Hands Color',
      'dial_color': 'Dial Background Tint',
      'clock_typography': 'Clock Typography',
      'reset_style': 'Reset Default Colors',
      'favorites': 'Favorites',
      'features': 'Features',
      'settings': 'Settings',
      'features_hub': 'Features & Tools',
      'talking_clock_active': 'Talking Clock Active',
      'talking_clock_off': 'Talking Clock Off',
      'announcements_paused': 'Automatic announcements paused',
      'next_announcement_at': 'Next announcement at {time}',
      'every_n_min': 'Every {n} min',
      'every_hour': 'Every 60 min (Hourly)',
      'custom_interval': 'Custom Interval (Minutes)',
      'custom_interval_hint': 'Enter minutes (1 – 720)',
      'apply': 'Apply',
      'cancel': 'Cancel',
      'save': 'Save',
      'delete': 'Delete',
      'quiet_hours': 'Quiet Hours',
      'quiet_hours_desc':
          'Silence all automatic announcements during sleep or focus hours',
      'day_night_profiles': 'Day & Night Schedule Profiles',
      'add_schedule': 'Add Schedule',
      'edit_schedule': 'Edit Schedule',
      'schedule_name': 'Profile Name',
      'weekdays_label': 'Active Days',
      'spoken_content': 'What Information Is Spoken',
      'include_greeting': 'Spoken Greeting (Good morning / evening)',
      'custom_note': 'Optional Custom Spoken Note',
      'preview_schedule': 'Preview',
      'restore_presets': 'Restore Day/Night Presets',
      'daily_briefing': 'Daily Morning Briefing',
      'daily_briefing_desc':
          'Speak date, weekday, and custom message once per day',
      'briefing_time': 'Briefing Time',
      'announcement_history': 'Announcement History',
      'announcement_history_desc': 'Recent spoken time and briefing log',
      'clear_history': 'Clear History',
      'no_history': 'No spoken announcements recorded yet.',
      'voice_studio_title': 'Voice & Speech Studio',
      'voice_studio_subtitle': 'Rate, pitch, volume, chime & announcement format',
      'preview_voice': 'Preview Voice Announcement',
      'speech_rate': 'Speech Rate',
      'speech_pitch': 'Voice Pitch',
      'speech_volume': 'Speech Volume',
      'announcement_format': 'Announcement Format',
      'format_greeting_time': 'Greeting + Time + Date',
      'format_concise': 'Concise Time Only',
      'format_detailed': 'Detailed Horological',
      'hourly_chime': 'Hourly Acoustic Chime',
      'hourly_chime_desc':
          'Play a gentle bell chime before top-of-the-hour announcements',
      'include_am_pm': 'Announce AM / PM',
      'installed_voices': 'Installed TTS Voices',
      'system_default_voice': 'System Default Voice',
      'background_service_title': 'Background Voice Engine',
      'background_service_desc':
          'Speaks time automatically even when the app is minimized or screen is locked.',
      'battery_opt_button': 'Allow Unrestricted Background Battery',
      'schedule_title': 'Announcement Schedule',
      'schedule_subtitle': 'Day/Night profiles, weekdays & quiet hours',
      'active_window_title': 'Active Speaking Hours',
      'active_window_desc':
          'Only speak automatic time announcements between your chosen start and end times.',
      'start_time': 'Start Time',
      'end_time': 'End Time',
      'background_photo': 'Background Photo',
      'background_photo_desc': 'Free internet wallpapers behind the clock face',
      'dim_overlay': 'Background Contrast Dim',
      'refresh_photos': 'Load New Photos',
      'done': 'Done',
      'reminders_title': 'Birthday & Date Reminders',
      'reminders_subtitle': 'Spoken birthday and anniversary alerts',
      'utilities_title': 'World Clock, Stopwatch & Timer',
      'utilities_subtitle': 'Multi-city time zones and countdown timers',
      'clock_prefs': 'Clock Display Preferences',
      'format_24h': '24-Hour Format',
      'show_seconds': 'Show Seconds',
      'show_date': 'Show Date & Weekday',
      'language_section': 'Language (App & Spoken Voice)',
      'theme_section': 'Color Theme',
      'system_theme': 'System Theme',
      'light_theme': 'Light Theme',
      'dark_theme': 'Dark Theme',
      'haptic_feedback': 'Haptic Confirmation',
      'all_faces': 'All (40)',
      'analog_faces': 'Analog (20)',
      'digital_faces': 'Digital (20)',
      'search_faces': 'Search 40 watch faces...',
    },
    'hi': {
      'app_title': 'TalkTime बोलती घड़ी',
      'speak_time_now': 'अभी समय बोलें',
      'speaking': 'बोल रहा है...',
      'select_language': 'भाषा चुनें',
      'language_section': 'भाषा (ऐप और बोलने की आवाज़)',
    },
    'gu': {
      'app_title': 'TalkTime બોલતી ઘડિયાળ',
      'speak_time_now': 'હમણાં સમય બોલો',
      'speaking': 'સમય બોલે છે...',
      'select_language': 'ભાષા પસંદ કરો',
      'language_section': 'ભાષા (એપ અને બોલવાનો અવાજ)',
    },
  };
}