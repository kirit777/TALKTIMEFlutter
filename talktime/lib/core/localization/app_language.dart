import 'package:flutter/material.dart';

enum AppLanguage {
  english(
    code: 'en',
    ttsLocale: 'en-US',
    nativeName: 'English',
    englishName: 'English',
    flag: '🇬🇧',
    isRtl: false,
  ),
  mandarin(
    code: 'zh',
    ttsLocale: 'zh-CN',
    nativeName: '中文 (普通话)',
    englishName: 'Mandarin Chinese',
    flag: '🇨🇳',
    isRtl: false,
  ),
  hindi(
    code: 'hi',
    ttsLocale: 'hi-IN',
    nativeName: 'हिन्दी',
    englishName: 'Hindi',
    flag: '🇮🇳',
    isRtl: false,
  ),
  spanish(
    code: 'es',
    ttsLocale: 'es-ES',
    nativeName: 'Español',
    englishName: 'Spanish',
    flag: '🇪🇸',
    isRtl: false,
  ),
  arabic(
    code: 'ar',
    ttsLocale: 'ar-SA',
    nativeName: 'العربية',
    englishName: 'Arabic',
    flag: '🇸🇦',
    isRtl: true,
  ),
  french(
    code: 'fr',
    ttsLocale: 'fr-FR',
    nativeName: 'Français',
    englishName: 'French',
    flag: '🇫🇷',
    isRtl: false,
  ),
  bengali(
    code: 'bn',
    ttsLocale: 'bn-IN',
    nativeName: 'বাংলা',
    englishName: 'Bengali',
    flag: '🇧🇩',
    isRtl: false,
  ),
  portuguese(
    code: 'pt',
    ttsLocale: 'pt-PT',
    nativeName: 'Português',
    englishName: 'Portuguese',
    flag: '🇵🇹',
    isRtl: false,
  ),
  russian(
    code: 'ru',
    ttsLocale: 'ru-RU',
    nativeName: 'Русский',
    englishName: 'Russian',
    flag: '🇷🇺',
    isRtl: false,
  ),
  urdu(
    code: 'ur',
    ttsLocale: 'ur-PK',
    nativeName: 'اردو',
    englishName: 'Urdu',
    flag: '🇵🇰',
    isRtl: true,
  ),
  indonesian(
    code: 'id',
    ttsLocale: 'id-ID',
    nativeName: 'Bahasa Indonesia',
    englishName: 'Indonesian',
    flag: '🇮🇩',
    isRtl: false,
  ),
  german(
    code: 'de',
    ttsLocale: 'de-DE',
    nativeName: 'Deutsch',
    englishName: 'German',
    flag: '🇩🇪',
    isRtl: false,
  ),
  japanese(
    code: 'ja',
    ttsLocale: 'ja-JP',
    nativeName: '日本語',
    englishName: 'Japanese',
    flag: '🇯🇵',
    isRtl: false,
  ),
  gujarati(
    code: 'gu',
    ttsLocale: 'gu-IN',
    nativeName: 'ગુજરાતી',
    englishName: 'Gujarati',
    flag: '🇮🇳',
    isRtl: false,
  );

  const AppLanguage({
    required this.code,
    required this.ttsLocale,
    required this.nativeName,
    required this.englishName,
    required this.flag,
    required this.isRtl,
  });

  final String code;
  final String ttsLocale;
  final String nativeName;
  final String englishName;
  final String flag;
  final bool isRtl;

  Locale get locale => Locale(code);

  TextDirection get textDirection =>
      isRtl ? TextDirection.rtl : TextDirection.ltr;

  static AppLanguage fromCode(String code) {
    for (final AppLanguage lang in AppLanguage.values) {
      if (lang.code == code) {
        return lang;
      }
    }
    return AppLanguage.english;
  }
}