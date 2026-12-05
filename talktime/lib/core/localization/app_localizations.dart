import 'package:intl/intl.dart';
import 'package:talktime/core/localization/app_language.dart';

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

  /// Generates natural spoken time announcements in all 14 supported languages.
  String buildSpokenTimeAnnouncement({
    required DateTime timestamp,
    required bool use24HourFormat,
    required bool includeDate,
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
        final String t = use24HourFormat
            ? time24
            : DateFormat('h:mm a').format(timestamp);
        final String d = includeDate
            ? ' Today is ${DateFormat('EEEE, MMMM d').format(timestamp)}.'
            : '';
        return '$greeting The time is $t.$d';

      case AppLanguage.mandarin:
        final String period = isMorning
            ? '上午'
            : isAfternoon
                ? '下午'
                : '晚上';
        final String hStr = use24HourFormat ? '$hour24点' : '$period$hour12点';
        final String mStr = timestamp.minute == 0 ? '整' : '${timestamp.minute}分';
        final String dStr = includeDate
            ? ' 今天是${timestamp.month}月${timestamp.day}日。'
            : '';
        return '现在时间是$hStr$mStr。$dStr';

      case AppLanguage.hindi:
        final String period = isMorning
            ? 'सुबह के'
            : isAfternoon
                ? 'दोपहर के'
                : 'शाम के';
        final String t = use24HourFormat
            ? '$hour24 बजकर ${timestamp.minute} मिनट'
            : '$period $hour12 बजकर ${timestamp.minute} मिनट';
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
            : DateFormat('h:mm a').format(timestamp);
        final String d = includeDate
            ? ' Hoy es ${timestamp.day}/${timestamp.month}/${timestamp.year}.'
            : '';
        return '$greeting Son las $t.$d';

      case AppLanguage.arabic:
        final String greeting = isMorning ? 'صباح الخير.' : 'مساء الخير.';
        final String period = isMorning ? 'صباحاً' : 'مساءً';
        final String t = use24HourFormat
            ? time24
            : '$hour12:$minPadded $period';
        final String d = includeDate
            ? ' اليوم هو ${timestamp.day}/${timestamp.month}/${timestamp.year}.'
            : '';
        return '$greeting الساعة الآن $t.$d';

      case AppLanguage.french:
        final String greeting = isMorning ? 'Bonjour.' : 'Bonsoir.';
        final String t = use24HourFormat
            ? '${hour24}h$minPadded'
            : '${hour12}h$minPadded ${isMorning ? 'du matin' : 'du soir'}';
        final String d = includeDate
            ? ' Nous sommes le ${timestamp.day}/${timestamp.month}/${timestamp.year}.'
            : '';
        return '$greeting Il est $t.$d';

      case AppLanguage.bengali:
        final String period = isMorning
            ? 'সকাল'
            : isAfternoon
                ? 'দুপুর'
                : 'সন্ধ্যা';
        final String t = use24HourFormat
            ? '$hour24 টা ${timestamp.minute} মিনিট'
            : '$period $hour12 টা ${timestamp.minute} মিনিট';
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
            : DateFormat('h:mm a').format(timestamp);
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
        final String t = use24HourFormat
            ? time24
            : '$hour12:$minPadded ${isMorning ? 'утра' : 'вечера'}';
        final String d = includeDate
            ? ' Сегодня ${timestamp.day}.${timestamp.month}.${timestamp.year}.'
            : '';
        return '$greeting Сейчас $t.$d';

      case AppLanguage.urdu:
        final String period = isMorning
            ? 'صبح کے'
            : isAfternoon
                ? 'دوپہر کے'
                : 'شام کے';
        final String t = use24HourFormat
            ? '$hour24 بج کر ${timestamp.minute} منٹ'
            : '$period $hour12 بج کر ${timestamp.minute} منٹ';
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
        final String t = use24HourFormat
            ? time24
            : '$hour12:$minPadded ${isMorning ? 'pagi' : 'malam'}';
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
        final String t = use24HourFormat
            ? '$hour24 Uhr $minPadded'
            : '$hour12 Uhr $minPadded ${isMorning ? 'morgens' : 'abends'}';
        final String d = includeDate
            ? ' Heute ist der ${timestamp.day}.${timestamp.month}.${timestamp.year}.'
            : '';
        return '$greeting Es ist $t.$d';

      case AppLanguage.japanese:
        final String period = isMorning ? '午前' : '午後';
        final String t = use24HourFormat
            ? '$hour24時${timestamp.minute}分'
            : '$period$hour12時${timestamp.minute}分';
        final String d = includeDate
            ? ' 今日は${timestamp.month}月${timestamp.day}日です。'
            : '';
        return '現在の時刻は$tです。$d';

      case AppLanguage.gujarati:
        final String period = isMorning
            ? 'સવારના'
            : isAfternoon
                ? 'બપોરના'
                : 'સાંજના';
        final String t = use24HourFormat
            ? '$hour24 વાગ્યે ${timestamp.minute} મિનિટ'
            : '$period $hour12 વાગ્યે ${timestamp.minute} મિનિટ';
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
      'tap_to_speak': 'Tap to Speak • Hold for Faces',
      'watch_faces': 'Watch Faces',
      'features': 'Features',
      'settings': 'Settings',
      'features_hub': 'Features & Tools',
      'talking_clock_active': 'Talking Clock Active',
      'talking_clock_off': 'Talking Clock Off',
      'announcements_paused': 'Automatic announcements paused',
      'next_announcement_at': 'Next announcement at {time}',
      'every_n_min': 'Every {n} min',
      'every_hour': 'Every 60 min (Hourly)',
      'background_service_title': 'Background Voice Engine',
      'background_service_desc':
          'Speaks time automatically even when the app is minimized or screen is locked.',
      'battery_opt_button': 'Allow Unrestricted Background Battery',
      'schedule_title': 'Announcement Schedule',
      'schedule_subtitle': 'Configure automatic spoken intervals',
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
      'all_faces': 'All (20)',
      'analog_faces': 'Analog (10)',
      'digital_faces': 'Digital (10)',
      'search_faces': 'Search 20 watch faces...',
    },
    'zh': {
      'app_title': 'TalkTime 报时钟',
      'speak_time_now': '立即报时',
      'speaking': '正在播报...',
      'tap_to_speak': '点击报时 • 长按切换表盘',
      'watch_faces': '表盘库',
      'features': '功能中心',
      'settings': '设置',
      'features_hub': '功能与工具',
      'talking_clock_active': '自动报时已开启',
      'talking_clock_off': '自动报时已关闭',
      'announcements_paused': '自动语音报时已暂停',
      'next_announcement_at': '下次报时：{time}',
      'every_n_min': '每 {n} 分钟',
      'every_hour': '每 60 分钟（整点）',
      'background_service_title': '后台语音报时引擎',
      'background_service_desc': '即使应用在后台或锁屏状态下也能自动语音报时。',
      'battery_opt_button': '允许后台无限制运行',
      'schedule_title': '报时计划',
      'schedule_subtitle': '设置自动语音报时间隔',
      'active_window_title': '自动报时时间段',
      'active_window_desc': '仅在设定的开始与结束时间之间进行自动语音报时。',
      'start_time': '开始时间',
      'end_time': '结束时间',
      'background_photo': '时钟背景壁纸',
      'background_photo_desc': '免费网络高清壁纸显示在时钟后方',
      'dim_overlay': '背景暗化对比度',
      'refresh_photos': '换一批壁纸',
      'done': '完成',
      'reminders_title': '生日与纪念日提醒',
      'reminders_subtitle': '重要日期语音提醒',
      'utilities_title': '世界时钟、秒表与计时器',
      'utilities_subtitle': '多城市时区与倒计时',
      'clock_prefs': '时钟显示设置',
      'format_24h': '24 小时制',
      'show_seconds': '显示秒数',
      'show_date': '显示日期与星期',
      'language_section': '语言（界面与语音播报）',
      'theme_section': '外观主题',
      'system_theme': '跟随系统',
      'light_theme': '浅色主题',
      'dark_theme': '深色主题',
      'haptic_feedback': '触觉震动反馈',
      'all_faces': '全部 (20)',
      'analog_faces': '指针表盘 (10)',
      'digital_faces': '数字表盘 (10)',
      'search_faces': '搜索 20 款表盘...',
    },
    'hi': {
      'app_title': 'TalkTime बोलती घड़ी',
      'speak_time_now': 'अभी समय बोलें',
      'speaking': 'बोल रहा है...',
      'tap_to_speak': 'समय सुनने के लिए टैप करें • फेस बदलने के लिए दबाए रखें',
      'watch_faces': 'वॉच फेस',
      'features': 'फ़ीचर्स',
      'settings': 'सेटिंग्स',
      'features_hub': 'सभी फ़ीचर्स और टूल्स',
      'talking_clock_active': 'बोलती घड़ी चालू है',
      'talking_clock_off': 'बोलती घड़ी बंद है',
      'announcements_paused': 'ऑटोमैटिक समय घोषणा रुकी हुई है',
      'next_announcement_at': 'अगली घोषणा {time} बजे',
      'every_n_min': 'हर {n} मिनट में',
      'every_hour': 'हर 60 मिनट (हर घंटे)',
      'background_service_title': 'बैकग्राउंड वॉइस इंजन',
      'background_service_desc': 'ऐप बंद या स्क्रीन लॉक होने पर भी समय बोलता है।',
      'battery_opt_button': 'बैकग्राउंड बैटरी अनुमति दें',
      'schedule_title': 'घोषणा शेड्यूल',
      'schedule_subtitle': 'ऑटोमैटिक समय अंतराल चुनें',
      'active_window_title': 'सक्रिय बोलने का समय (Time Range)',
      'active_window_desc':
          'केवल चुने हुए शुरुआती और अंतिम समय के बीच ही समय बोलेगा।',
      'start_time': 'शुरुआती समय',
      'end_time': 'अंतिम समय',
      'background_photo': 'बैकग्राउंड फोटो',
      'background_photo_desc': 'घड़ी के पीछे मुफ्त इंटरनेट वॉलपेपर लगाएं',
      'dim_overlay': 'बैकग्राउंड डार्कनेस',
      'refresh_photos': 'नई फोटो लाएं',
      'done': 'हो गया',
      'reminders_title': 'जन्मदिन और तारीख रिमाइंडर',
      'reminders_subtitle': 'बोलने वाले जन्मदिन अलर्ट',
      'utilities_title': 'वर्ल्ड क्लॉक, स्टॉपवॉच और टाइमर',
      'utilities_subtitle': 'विश्व समय और काउंटडाउन टाइमर',
      'clock_prefs': 'घड़ी डिस्प्ले सेटिंग्स',
      'format_24h': '24-घंटे का प्रारूप',
      'show_seconds': 'सेकंड दिखाएं',
      'show_date': 'तारीख और दिन दिखाएं',
      'language_section': 'भाषा (ऐप और बोलने की आवाज़)',
      'theme_section': 'रंग थीम',
      'system_theme': 'सिस्टम थीम',
      'light_theme': 'लाइट थीम',
      'dark_theme': 'डार्क थीम',
      'haptic_feedback': 'वाइब्रेशन फीडबैक',
      'all_faces': 'सभी (20)',
      'analog_faces': 'एनालॉग (10)',
      'digital_faces': 'डिजिटल (10)',
      'search_faces': '20 वॉच फेस खोजें...',
    },
    'es': {
      'app_title': 'TalkTime',
      'speak_time_now': 'Decir la hora ahora',
      'speaking': 'Hablando...',
      'tap_to_speak': 'Toca para hablar • Mantén para cambiar esfera',
      'watch_faces': 'Esferas',
      'features': 'Funciones',
      'settings': 'Ajustes',
      'features_hub': 'Funciones y Herramientas',
      'talking_clock_active': 'Reloj parlante activo',
      'talking_clock_off': 'Reloj parlante apagado',
      'announcements_paused': 'Anuncios automáticos en pausa',
      'next_announcement_at': 'Próximo anuncio a las {time}',
      'every_n_min': 'Cada {n} min',
      'every_hour': 'Cada 60 min (Cada hora)',
      'background_service_title': 'Motor de voz en segundo plano',
      'background_service_desc':
          'Anuncia la hora incluso con la app minimizada o la pantalla bloqueada.',
      'battery_opt_button': 'Permitir batería sin restricciones',
      'schedule_title': 'Programación de anuncios',
      'schedule_subtitle': 'Configura intervalos automáticos',
      'active_window_title': 'Horario activo de voz',
      'active_window_desc':
          'Anuncia la hora automáticamente solo entre la hora de inicio y fin.',
      'start_time': 'Hora de inicio',
      'end_time': 'Hora de fin',
      'background_photo': 'Foto de fondo',
      'background_photo_desc': 'Fondos gratuitos de internet detrás del reloj',
      'dim_overlay': 'Oscurecer fondo',
      'refresh_photos': 'Cargar nuevas fotos',
      'done': 'Listo',
      'reminders_title': 'Recordatorios y Cumpleaños',
      'reminders_subtitle': 'Alertas habladas de fechas importantes',
      'utilities_title': 'Reloj Mundial, Cronómetro y Temporizador',
      'utilities_subtitle': 'Zonas horarias y cuenta regresiva',
      'clock_prefs': 'Preferencias del Reloj',
      'format_24h': 'Formato de 24 horas',
      'show_seconds': 'Mostrar segundos',
      'show_date': 'Mostrar fecha y día',
      'language_section': 'Idioma (Interfaz y Voz)',
      'theme_section': 'Tema de color',
      'system_theme': 'Tema del sistema',
      'light_theme': 'Tema claro',
      'dark_theme': 'Tema oscuro',
      'haptic_feedback': 'Vibración háptica',
      'all_faces': 'Todas (20)',
      'analog_faces': 'Analógicas (10)',
      'digital_faces': 'Digitales (10)',
      'search_faces': 'Buscar 20 esferas...',
    },
    'ar': {
      'app_title': 'TalkTime الساعة الناطقة',
      'speak_time_now': 'انطق الوقت الآن',
      'speaking': 'جاري النطق...',
      'tap_to_speak': 'المس للنطق • اضغط مطولاً لتغيير الواجهة',
      'watch_faces': 'الواجهات',
      'features': 'الميزات',
      'settings': 'الإعدادات',
      'features_hub': 'الميزات والأدوات',
      'talking_clock_active': 'الساعة الناطقة مفعلة',
      'talking_clock_off': 'الساعة الناطقة متوقفة',
      'announcements_paused': 'التنبيهات التلقائية متوقفة',
      'next_announcement_at': 'الإعلان القادم الساعة {time}',
      'every_n_min': 'كل {n} دقيقة',
      'every_hour': 'كل 60 دقيقة (كل ساعة)',
      'background_service_title': 'محرك الصوت في الخلفية',
      'background_service_desc':
          'ينطق الوقت تلقائياً حتى عند إغلاق التطبيق أو قفل الشاشة.',
      'battery_opt_button': 'السماح بالعمل في الخلفية بلا قيود',
      'schedule_title': 'جدول الإعلانات',
      'schedule_subtitle': 'ضبط فترات النطق التلقائي',
      'active_window_title': 'ساعات النطق النشطة',
      'active_window_desc': 'نطق الوقت تلقائياً فقط بين وقت البدء والانتهاء.',
      'start_time': 'وقت البدء',
      'end_time': 'وقت الانتهاء',
      'background_photo': 'صورة الخلفية',
      'background_photo_desc': 'خلفيات مجانية من الإنترنت خلف الساعة',
      'dim_overlay': 'تعتيم الخلفية',
      'refresh_photos': 'تحميل صور جديدة',
      'done': 'تم',
      'reminders_title': 'تذكيرات أعياد الميلاد',
      'reminders_subtitle': 'تنبيهات صوتية للمناسبات',
      'utilities_title': 'الساعة العالمية وساعة الإيقاف والمؤقت',
      'utilities_subtitle': 'المناطق الزمنية والعد التنازلي',
      'clock_prefs': 'تفضيلات عرض الساعة',
      'format_24h': 'تنسيق 24 ساعة',
      'show_seconds': 'إظهار الثواني',
      'show_date': 'إظهار التاريخ واليوم',
      'language_section': 'اللغة (التطبيق والصوت الناطق)',
      'theme_section': 'مظهر التطبيق',
      'system_theme': 'مظهر النظام',
      'light_theme': 'مظهر فاتح',
      'dark_theme': 'مظهر داكن',
      'haptic_feedback': 'الاهتزاز اللمسي',
      'all_faces': 'الكل (20)',
      'analog_faces': 'عقارب (10)',
      'digital_faces': 'رقمية (10)',
      'search_faces': 'ابحث في 20 واجهة...',
    },
    'fr': {
      'app_title': 'TalkTime',
      'speak_time_now': 'Annoncer l’heure',
      'speaking': 'Annonce en cours...',
      'tap_to_speak': 'Touchez pour écouter • Maintenez pour les cadrans',
      'watch_faces': 'Cadrans',
      'features': 'Fonctions',
      'settings': 'Paramètres',
      'features_hub': 'Fonctions et Outils',
      'talking_clock_active': 'Horloge parlante active',
      'talking_clock_off': 'Horloge parlante désactivée',
      'announcements_paused': 'Annonces automatiques en pause',
      'next_announcement_at': 'Prochaine annonce à {time}',
      'every_n_min': 'Toutes les {n} min',
      'every_hour': 'Toutes les 60 min (Horaire)',
      'background_service_title': 'Moteur vocal en arrière-plan',
      'background_service_desc':
          'Annonce l’heure même lorsque l’application est réduite ou l’écran verrouillé.',
      'battery_opt_button': 'Autoriser la batterie sans restriction',
      'schedule_title': 'Planification des annonces',
      'schedule_subtitle': 'Configurer les intervalles automatiques',
      'active_window_title': 'Plage horaire active',
      'active_window_desc':
          'Annonce l’heure uniquement entre l’heure de début et de fin.',
      'start_time': 'Heure de début',
      'end_time': 'Heure de fin',
      'background_photo': 'Photo d’arrière-plan',
      'background_photo_desc': 'Fonds gratuits derrière le cadran',
      'dim_overlay': 'Assombrissement du fond',
      'refresh_photos': 'Nouvelles photos',
      'done': 'Terminé',
      'reminders_title': 'Rappels d’anniversaires',
      'reminders_subtitle': 'Alertes vocales de dates importantes',
      'utilities_title': 'Horloge mondiale, Chronomètre et Minuteur',
      'utilities_subtitle': 'Fuseaux horaires et compte à rebours',
      'clock_prefs': 'Préférences d’affichage',
      'format_24h': 'Format 24 heures',
      'show_seconds': 'Afficher les secondes',
      'show_date': 'Afficher la date et le jour',
      'language_section': 'Langue (Interface et Voix)',
      'theme_section': 'Thème',
      'system_theme': 'Thème du système',
      'light_theme': 'Thème clair',
      'dark_theme': 'Thème sombre',
      'haptic_feedback': 'Retour haptique',
      'all_faces': 'Tous (20)',
      'analog_faces': 'Analogiques (10)',
      'digital_faces': 'Numériques (10)',
      'search_faces': 'Rechercher parmi 20 cadrans...',
    },
    'bn': {
      'app_title': 'TalkTime কথা বলা ঘড়ি',
      'speak_time_now': 'এখন সময় বলুন',
      'speaking': 'সময় বলছে...',
      'tap_to_speak': 'ট্যাপ করে শুনুন • ধরে রেখে ফেস বদলান',
      'watch_faces': 'ওয়াচ ফেস',
      'features': 'ফিচারসমূহ',
      'settings': 'সেটিংস',
      'features_hub': 'সকল ফিচার ও টুলস',
      'talking_clock_active': 'টকিং ক্লক চালু আছে',
      'talking_clock_off': 'টকিং ক্লক বন্ধ আছে',
      'announcements_paused': 'স্বয়ংক্রিয় সময় ঘোষণা বন্ধ আছে',
      'next_announcement_at': 'পরবর্তী ঘোষণা {time} টায়',
      'every_n_min': 'প্রতি {n} মিনিট পর',
      'every_hour': 'প্রতি ৬০ মিনিট (প্রতি ঘণ্টায়)',
      'background_service_title': 'ব্যাকগ্রাউন্ড ভয়েস ইঞ্জিন',
      'background_service_desc': 'অ্যাপ বন্ধ বা স্ক্রিন লক থাকলেও স্বয়ংক্রিয়ভাবে সময় বলে।',
      'battery_opt_button': 'ব্যাকগ্রাউন্ড ব্যাটারি অনুমতি দিন',
      'schedule_title': 'ঘোষণার সময়সূচী',
      'schedule_subtitle': 'স্বয়ংক্রিয় বিরতি নির্ধারণ করুন',
      'active_window_title': 'সক্রিয় সময়সীমা',
      'active_window_desc': 'শুধুমাত্র নির্ধারিত শুরু ও শেষ সময়ের মধ্যে সময় বলবে।',
      'start_time': 'শুরুর সময়',
      'end_time': 'শেষের সময়',
      'background_photo': 'ব্যাকগ্রাউন্ড ছবি',
      'background_photo_desc': 'ঘড়ির পেছনে ফ্রি ইন্টারনেট ওয়ালপেপার',
      'dim_overlay': 'ব্যাকগ্রাউন্ড অন্ধকার মাত্রা',
      'refresh_photos': 'নতুন ছবি লোড করুন',
      'done': 'সম্পন্ন',
      'reminders_title': 'জন্মদিন ও তারিখের রিমাইন্ডার',
      'reminders_subtitle': 'ভয়েস জন্মদিনের অ্যালার্ট',
      'utilities_title': 'ওয়ার্ল্ড ক্লক, স্টপওয়াচ ও টাইমার',
      'utilities_subtitle': 'বিশ্ব সময় ও কাউন্টডাউন টাইমার',
      'clock_prefs': 'ঘড়ি প্রদর্শন সেটিংস',
      'format_24h': '২৪-ঘণ্টার ফরম্যাট',
      'show_seconds': 'সেকেন্ড দেখান',
      'show_date': 'তারিখ ও বার দেখান',
      'language_section': 'ভাষা (অ্যাপ ও কণ্ঠস্বর)',
      'theme_section': 'রঙের থিম',
      'system_theme': 'সিস্টেম থিম',
      'light_theme': 'লাইট থিম',
      'dark_theme': 'ডার্ক থিম',
      'haptic_feedback': 'ভাইব্রেশন ফিডব্যাক',
      'all_faces': 'সবগুলো (20)',
      'analog_faces': 'অ্যানালগ (10)',
      'digital_faces': 'ডিজিটাল (10)',
      'search_faces': '২০টি ওয়াচ ফেস খুঁজুন...',
    },
    'pt': {
      'app_title': 'TalkTime',
      'speak_time_now': 'Falar a hora agora',
      'speaking': 'Falando...',
      'tap_to_speak': 'Toque para falar • Segure para mudar mostrador',
      'watch_faces': 'Mostradores',
      'features': 'Recursos',
      'settings': 'Configurações',
      'features_hub': 'Recursos e Ferramentas',
      'talking_clock_active': 'Relógio falante ativo',
      'talking_clock_off': 'Relógio falante desativado',
      'announcements_paused': 'Anúncios automáticos pausados',
      'next_announcement_at': 'Próximo anúncio às {time}',
      'every_n_min': 'A cada {n} min',
      'every_hour': 'A cada 60 min (De hora em hora)',
      'background_service_title': 'Motor de voz em segundo plano',
      'background_service_desc':
          'Anuncia a hora mesmo com o app minimizado ou a tela bloqueada.',
      'battery_opt_button': 'Permitir bateria sem restrições',
      'schedule_title': 'Agendamento de anúncios',
      'schedule_subtitle': 'Configurar intervalos automáticos',
      'active_window_title': 'Horário ativo de fala',
      'active_window_desc':
          'Fala a hora automaticamente apenas entre o início e o fim.',
      'start_time': 'Hora inicial',
      'end_time': 'Hora final',
      'background_photo': 'Foto de fundo',
      'background_photo_desc': 'Papéis de parede gratuitos atrás do relógio',
      'dim_overlay': 'Escurecer fundo',
      'refresh_photos': 'Carregar novas fotos',
      'done': 'Concluído',
      'reminders_title': 'Lembretes de Aniversário',
      'reminders_subtitle': 'Alertas falados de datas importantes',
      'utilities_title': 'Relógio Mundial, Cronômetro e Temporizador',
      'utilities_subtitle': 'Fusos horários e contagem regressiva',
      'clock_prefs': 'Preferências do Relógio',
      'format_24h': 'Formato 24 horas',
      'show_seconds': 'Mostrar segundos',
      'show_date': 'Mostrar data e dia',
      'language_section': 'Idioma (Aplicativo e Voz)',
      'theme_section': 'Tema de cores',
      'system_theme': 'Tema do sistema',
      'light_theme': 'Tema claro',
      'dark_theme': 'Tema escuro',
      'haptic_feedback': 'Resposta tátil',
      'all_faces': 'Todos (20)',
      'analog_faces': 'Analógicos (10)',
      'digital_faces': 'Digitais (10)',
      'search_faces': 'Pesquisar 20 mostradores...',
    },
    'ru': {
      'app_title': 'TalkTime',
      'speak_time_now': 'Озвучить время',
      'speaking': 'Говорю...',
      'tap_to_speak': 'Нажмите для озвучки • Удерживайте для смены циферблата',
      'watch_faces': 'Циферблаты',
      'features': 'Функции',
      'settings': 'Настройки',
      'features_hub': 'Функции и инструменты',
      'talking_clock_active': 'Говорящие часы включены',
      'talking_clock_off': 'Говорящие часы выключены',
      'announcements_paused': 'Автооповещения приостановлены',
      'next_announcement_at': 'Следующее объявление в {time}',
      'every_n_min': 'Каждые {n} мин',
      'every_hour': 'Каждые 60 мин (Каждый час)',
      'background_service_title': 'Фоновый голосовой движок',
      'background_service_desc':
          'Озвучивает время даже при свернутом приложении или заблокированном экране.',
      'battery_opt_button': 'Разрешить работу в фоне без ограничений',
      'schedule_title': 'Расписание объявлений',
      'schedule_subtitle': 'Настройка интервалов озвучивания',
      'active_window_title': 'Активные часы озвучки',
      'active_window_desc':
          'Автоматически озвучивать время только в выбранном диапазоне.',
      'start_time': 'Время начала',
      'end_time': 'Время окончания',
      'background_photo': 'Фоновое фото',
      'background_photo_desc': 'Бесплатные обои из интернета за циферблатом',
      'dim_overlay': 'Затемнение фона',
      'refresh_photos': 'Обновить фото',
      'done': 'Готово',
      'reminders_title': 'Напоминания о днях рождения',
      'reminders_subtitle': 'Голосовые напоминания о важных датах',
      'utilities_title': 'Мировое время, Секундомер и Таймер',
      'utilities_subtitle': 'Часовые пояса и обратный отсчет',
      'clock_prefs': 'Настройки отображения часов',
      'format_24h': '24-часовой формат',
      'show_seconds': 'Показывать секунды',
      'show_date': 'Показывать дату и день недели',
      'language_section': 'Язык (Интерфейс и голос)',
      'theme_section': 'Цветовая тема',
      'system_theme': 'Системная тема',
      'light_theme': 'Светлая тема',
      'dark_theme': 'Тёмная тема',
      'haptic_feedback': 'Тактильный отклик',
      'all_faces': 'Все (20)',
      'analog_faces': 'Аналоговые (10)',
      'digital_faces': 'Цифровые (10)',
      'search_faces': 'Поиск по 20 циферблатам...',
    },
    'ur': {
      'app_title': 'TalkTime بولتی گھڑی',
      'speak_time_now': 'ابھی وقت بتائیں',
      'speaking': 'بول رہا ہے...',
      'tap_to_speak': 'سننے کے لیے دبائیں • فیس بدلنے کے لیے دبا کر رکھیں',
      'watch_faces': 'واچ فیسز',
      'features': 'فیچرز',
      'settings': 'سیٹنگز',
      'features_hub': 'تمام فیچرز اور ٹولز',
      'talking_clock_active': 'بولتی گھڑی آن ہے',
      'talking_clock_off': 'بولتی گھڑی آف ہے',
      'announcements_paused': 'خودکار وقت کا اعلان رکا ہوا ہے',
      'next_announcement_at': 'اگلا اعلان {time} بجے',
      'every_n_min': 'ہر {n} منٹ بعد',
      'every_hour': 'ہر 60 منٹ (ہر گھنٹے)',
      'background_service_title': 'بیک گراؤنڈ وائس انجن',
      'background_service_desc': 'ایپ بند یا اسکرین لاک ہونے پر بھی وقت بتاتا ہے۔',
      'battery_opt_button': 'بیک گراؤنڈ بیٹری کی اجازت دیں',
      'schedule_title': 'اعلان کا شیڈول',
      'schedule_subtitle': 'خودکار وقفے منتخب کریں',
      'active_window_title': 'بولنے کا مقررہ وقت',
      'active_window_desc': 'صرف منتخب شروع اور اختتامی وقت کے درمیان وقت بتائے گا۔',
      'start_time': 'شروع کا وقت',
      'end_time': 'اختتام کا وقت',
      'background_photo': 'بیک گراؤنڈ تصویر',
      'background_photo_desc': 'گھڑی کے پیچھے مفت انٹرنیٹ وال پیپر',
      'dim_overlay': 'بیک گراؤنڈ مدھم کریں',
      'refresh_photos': 'نئی تصاویر لوڈ کریں',
      'done': 'مکمل',
      'reminders_title': 'سالگرہ اور تاریخ کی یاد دہانی',
      'reminders_subtitle': 'بولنے والے سالگرہ الرٹس',
      'utilities_title': 'ورلڈ کلاک، اسٹاپ واچ اور ٹائمر',
      'utilities_subtitle': 'عالمی اوقات اور کاؤنٹ ڈاؤن ٹائمر',
      'clock_prefs': 'گھڑی ڈسپلے سیٹنگز',
      'format_24h': '24 گھنٹے کا فارمیٹ',
      'show_seconds': 'سیکنڈ دکھائیں',
      'show_date': 'تاریخ اور دن دکھائیں',
      'language_section': 'زبان (ایپ اور بولنے کی آواز)',
      'theme_section': 'رنگین تھیم',
      'system_theme': 'سسٹم تھیم',
      'light_theme': 'لائٹ تھیم',
      'dark_theme': 'ڈارک تھیم',
      'haptic_feedback': 'وائبریشن فیڈ بیک',
      'all_faces': 'تمام (20)',
      'analog_faces': 'اینالاگ (10)',
      'digital_faces': 'ڈیجیٹل (10)',
      'search_faces': '20 واچ فیس تلاش کریں...',
    },
    'id': {
      'app_title': 'TalkTime',
      'speak_time_now': 'Ucapkan Waktu Sekarang',
      'speaking': 'Berbicara...',
      'tap_to_speak': 'Ketuk untuk Bicara • Tahan untuk Ganti Jam',
      'watch_faces': 'Tampilan Jam',
      'features': 'Fitur',
      'settings': 'Pengaturan',
      'features_hub': 'Fitur & Alat',
      'talking_clock_active': 'Jam Bicara Aktif',
      'talking_clock_off': 'Jam Bicara Mati',
      'announcements_paused': 'Pengumuman otomatis dijeda',
      'next_announcement_at': 'Pengumuman berikutnya pukul {time}',
      'every_n_min': 'Setiap {n} menit',
      'every_hour': 'Setiap 60 menit (Per jam)',
      'background_service_title': 'Mesin Suara Latar Belakang',
      'background_service_desc':
          'Mengumumkan waktu otomatis meski aplikasi diminimalkan atau layar terkunci.',
      'battery_opt_button': 'Izinkan Baterai Latar Belakang Tanpa Batas',
      'schedule_title': 'Jadwal Pengumuman',
      'schedule_subtitle': 'Atur interval pengumuman otomatis',
      'active_window_title': 'Jam Aktif Pengumuman',
      'active_window_desc':
          'Hanya mengumumkan waktu secara otomatis antara jam mulai dan selesai.',
      'start_time': 'Jam Mulai',
      'end_time': 'Jam Selesai',
      'background_photo': 'Foto Latar Belakang',
      'background_photo_desc': 'Wallpaper internet gratis di belakang jam',
      'dim_overlay': 'Redupkan Latar Belakang',
      'refresh_photos': 'Muat Foto Baru',
      'done': 'Selesai',
      'reminders_title': 'Pengingat Ulang Tahun & Tanggal',
      'reminders_subtitle': 'Peringatan suara hari penting',
      'utilities_title': 'Jam Dunia, Stopwatch & Timer',
      'utilities_subtitle': 'Zona waktu kota dan penghitung mundur',
      'clock_prefs': 'Preferensi Tampilan Jam',
      'format_24h': 'Format 24 Jam',
      'show_seconds': 'Tampilkan Detik',
      'show_date': 'Tampilkan Tanggal & Hari',
      'language_section': 'Bahasa (Aplikasi & Suara)',
      'theme_section': 'Tema Warna',
      'system_theme': 'Tema Sistem',
      'light_theme': 'Tema Terang',
      'dark_theme': 'Tema Gelap',
      'haptic_feedback': 'Getaran Sentuh',
      'all_faces': 'Semua (20)',
      'analog_faces': 'Analog (10)',
      'digital_faces': 'Digital (10)',
      'search_faces': 'Cari 20 tampilan jam...',
    },
    'de': {
      'app_title': 'TalkTime',
      'speak_time_now': 'Uhrzeit jetzt ansagen',
      'speaking': 'Spricht...',
      'tap_to_speak': 'Tippen zum Ansagen • Halten für Zifferblätter',
      'watch_faces': 'Zifferblätter',
      'features': 'Funktionen',
      'settings': 'Einstellungen',
      'features_hub': 'Funktionen & Werkzeuge',
      'talking_clock_active': 'Sprechende Uhr aktiv',
      'talking_clock_off': 'Sprechende Uhr aus',
      'announcements_paused': 'Automatische Ansagen pausiert',
      'next_announcement_at': 'Nächste Ansage um {time}',
      'every_n_min': 'Alle {n} Min.',
      'every_hour': 'Alle 60 Min. (Stündlich)',
      'background_service_title': 'Hintergrund-Sprachdienst',
      'background_service_desc':
          'Sagt die Uhrzeit auch bei minimierter App oder gesperrtem Bildschirm an.',
      'battery_opt_button': 'Uneingeschränkte Hintergrundnutzung erlauben',
      'schedule_title': 'Ansage-Zeitplan',
      'schedule_subtitle': 'Automatische Intervalle festlegen',
      'active_window_title': 'Aktive Ansagezeiten',
      'active_window_desc':
          'Uhrzeit nur zwischen Start- und Endzeit automatisch ansagen.',
      'start_time': 'Startzeit',
      'end_time': 'Endzeit',
      'background_photo': 'Hintergrundbild',
      'background_photo_desc': 'Kostenlose Internet-Hintergründe hinter der Uhr',
      'dim_overlay': 'Hintergrund abdunkeln',
      'refresh_photos': 'Neue Fotos laden',
      'done': 'Fertig',
      'reminders_title': 'Geburtstags- & Terminerinnerungen',
      'reminders_subtitle': 'Gesprochene Erinnerungen für wichtige Tage',
      'utilities_title': 'Weltuhr, Stoppuhr & Timer',
      'utilities_subtitle': 'Zeitzonen und Countdown-Timer',
      'clock_prefs': 'Uhrenanzeige',
      'format_24h': '24-Stunden-Format',
      'show_seconds': 'Sekunden anzeigen',
      'show_date': 'Datum & Wochentag anzeigen',
      'language_section': 'Sprache (App & Sprachausgabe)',
      'theme_section': 'Farbdesign',
      'system_theme': 'Systemstandard',
      'light_theme': 'Helles Design',
      'dark_theme': 'Dunkles Design',
      'haptic_feedback': 'Haptisches Feedback',
      'all_faces': 'Alle (20)',
      'analog_faces': 'Analog (10)',
      'digital_faces': 'Digital (10)',
      'search_faces': '20 Zifferblätter durchsuchen...',
    },
    'ja': {
      'app_title': 'TalkTime 音声時計',
      'speak_time_now': '現在時刻を読み上げる',
      'speaking': '読み上げ中...',
      'tap_to_speak': 'タップで読み上げ • 長押しで文字盤変更',
      'watch_faces': '文字盤',
      'features': '機能一覧',
      'settings': '設定',
      'features_hub': '機能とツール',
      'talking_clock_active': '音声時報オン',
      'talking_clock_off': '音声時報オフ',
      'announcements_paused': '自動時報は一時停止中です',
      'next_announcement_at': '次の時報：{time}',
      'every_n_min': '{n}分ごと',
      'every_hour': '60分ごと（毎時）',
      'background_service_title': 'バックグラウンド音声エンジン',
      'background_service_desc': 'アプリがバックグラウンドや画面ロック中でも自動で時刻を読み上げます。',
      'battery_opt_button': 'バックグラウンド動作を許可',
      'schedule_title': '時報スケジュール',
      'schedule_subtitle': '自動読み上げ間隔の設定',
      'active_window_title': '自動読み上げ時間帯',
      'active_window_desc': '指定した開始時刻から終了時刻の間のみ自動時報を再生します。',
      'start_time': '開始時刻',
      'end_time': '終了時刻',
      'background_photo': '背景写真',
      'background_photo_desc': '時計の背後に無料の壁紙を表示',
      'dim_overlay': '背景の暗さ調整',
      'refresh_photos': '新しい写真を読み込む',
      'done': '完了',
      'reminders_title': '誕生日・記念日リマインダー',
      'reminders_subtitle': '大切な日を音声でお知らせ',
      'utilities_title': '世界時計・ストップウォッチ・タイマー',
      'utilities_subtitle': '各都市のタイムゾーンとカウントダウン',
      'clock_prefs': '時計表示設定',
      'format_24h': '24時間表示',
      'show_seconds': '秒を表示',
      'show_date': '日付と曜日を表示',
      'language_section': '言語（画面表示と音声）',
      'theme_section': 'テーマ',
      'system_theme': 'システム設定に従う',
      'light_theme': 'ライトテーマ',
      'dark_theme': 'ダークテーマ',
      'haptic_feedback': '触覚フィードバック',
      'all_faces': 'すべて (20)',
      'analog_faces': 'アナログ (10)',
      'digital_faces': 'デジタル (10)',
      'search_faces': '20種類の文字盤を検索...',
    },
    'gu': {
      'app_title': 'TalkTime બોલતી ઘડિયાળ',
      'speak_time_now': 'હમણાં સમય બોલો',
      'speaking': 'સમય બોલે છે...',
      'tap_to_speak': 'સાંભળવા ટચ કરો • ફેસ બદલવા દબાવી રાખો',
      'watch_faces': 'વોચ ફેસ',
      'features': 'ફીચર્સ',
      'settings': 'સેટિંગ્સ',
      'features_hub': 'બધા ફીચર્સ અને ટૂલ્સ',
      'talking_clock_active': 'બોલતી ઘડિયાળ ચાલુ છે',
      'talking_clock_off': 'બોલતી ઘડિયાળ બંધ છે',
      'announcements_paused': 'ઓટોમેટિક સમય જાહેરાત બંધ છે',
      'next_announcement_at': 'આગળની જાહેરાત {time} વાગ્યે',
      'every_n_min': 'દર {n} મિનિટે',
      'every_hour': 'દર 60 મિનિટે (દર કલાકે)',
      'background_service_title': 'બેકગ્રાઉન્ડ વોઇસ એન્જિન',
      'background_service_desc':
          'એપ બંધ હોય કે સ્ક્રીન લોક હોય તો પણ આપમેળે સમય બોલે છે.',
      'battery_opt_button': 'બેકગ્રાઉન્ડ બેટરી પરવાનગી આપો',
      'schedule_title': 'જાહેરાત શેડ્યૂલ',
      'schedule_subtitle': 'ઓટોમેટિક સમય અંતરાલ પસંદ કરો',
      'active_window_title': 'સક્રિય બોલવાનો સમય (Time Range)',
      'active_window_desc':
          'ફક્ત પસંદ કરેલા શરૂઆત અને અંતિમ સમય વચ્ચે જ આપમેળે સમય બોલશે.',
      'start_time': 'શરૂઆતનો સમય',
      'end_time': 'અંતિમ સમય',
      'background_photo': 'બેકગ્રાઉન્ડ ફોટો',
      'background_photo_desc': 'ઘડિયાળની પાછળ ફ્રી ઇન્ટરનેટ વોલપેપર લગાવો',
      'dim_overlay': 'બેકગ્રાઉન્ડ ડાર્કનેસ',
      'refresh_photos': 'નવા ફોટા લાવો',
      'done': 'પૂર્ણ',
      'reminders_title': 'જન્મદિવસ અને તારીખ રિમાઇન્ડર',
      'reminders_subtitle': 'બોલતા જન્મદિવસ એલર્ટ',
      'utilities_title': 'વર્લ્ડ ક્લોક, સ્ટોપવોચ અને ટાઈમર',
      'utilities_subtitle': 'વિશ્વ સમય અને કાઉન્ટડાઉન ટાઈમર',
      'clock_prefs': 'ઘડિયાળ ડિસ્પ્લે સેટિંગ્સ',
      'format_24h': '24-કલાકનું ફોર્મેટ',
      'show_seconds': 'સેકન્ડ બતાવો',
      'show_date': 'તારીખ અને વાર બતાવો',
      'language_section': 'ભાષા (એપ અને બોલવાનો અવાજ)',
      'theme_section': 'કલર થીમ',
      'system_theme': 'સિસ્ટમ થીમ',
      'light_theme': 'લાઇટ થીમ',
      'dark_theme': 'ડાર્ક થીમ',
      'haptic_feedback': 'વાઇબ્રેશન ફીડબેક',
      'all_faces': 'બધા (20)',
      'analog_faces': 'એનાલોગ (10)',
      'digital_faces': 'ડિજિટલ (10)',
      'search_faces': '20 વોચ ફેસ શોધો...',
    },
  };
}