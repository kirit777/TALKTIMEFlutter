import 'package:intl/intl.dart';
import 'package:talktime/core/localization/app_language.dart';

class WorldClockCity {
  const WorldClockCity({
    required this.id,
    required this.cityName,
    required this.country,
    required this.regionCode,
    required this.utcOffsetMinutes,
  });

  final String id;
  final String cityName;
  final String country;
  final String regionCode;
  final int utcOffsetMinutes;

  String get formattedUtcOffset {
    final String sign = utcOffsetMinutes >= 0 ? '+' : '-';
    final int absMin = utcOffsetMinutes.abs();
    final int hours = absMin ~/ 60;
    final int mins = absMin % 60;
    return mins == 0
        ? 'UTC$sign$hours'
        : 'UTC$sign$hours:${mins.toString().padLeft(2, '0')}';
  }

  /// Computes the wall-clock DateTime in this city from [referenceLocalNow].
  DateTime currentTimeInCity(DateTime referenceLocalNow) {
    final DateTime utcNow = referenceLocalNow.toUtc();
    final DateTime shifted = utcNow.add(Duration(minutes: utcOffsetMinutes));
    return DateTime(
      shifted.year,
      shifted.month,
      shifted.day,
      shifted.hour,
      shifted.minute,
      shifted.second,
    );
  }

  String relativeOffsetLabel(DateTime referenceLocalNow) {
    final int localOffsetMin = referenceLocalNow.timeZoneOffset.inMinutes;
    final int diffMin = utcOffsetMinutes - localOffsetMin;
    if (diffMin == 0) return 'Same time';
    final String sign = diffMin > 0 ? '+' : '-';
    final int absMin = diffMin.abs();
    final int h = absMin ~/ 60;
    final int m = absMin % 60;
    return m == 0 ? '$sign${h}h' : '$sign${h}h ${m}m';
  }

  String relativeDayLabel(DateTime referenceLocalNow) {
    final DateTime cityNow = currentTimeInCity(referenceLocalNow);
    final DateTime localDay = DateTime(
      referenceLocalNow.year,
      referenceLocalNow.month,
      referenceLocalNow.day,
    );
    final DateTime cityDay = DateTime(cityNow.year, cityNow.month, cityNow.day);
    final int dayDiff = cityDay.difference(localDay).inDays;
    if (dayDiff == 0) return 'Today';
    if (dayDiff > 0) return 'Tomorrow';
    return 'Yesterday';
  }

  String buildSpokenCityTime({
    required DateTime referenceLocalNow,
    required bool use24HourFormat,
    required AppLanguage language,
  }) {
    final DateTime cityTime = currentTimeInCity(referenceLocalNow);
    final String formattedTime = use24HourFormat
        ? DateFormat('HH:mm').format(cityTime)
        : DateFormat('h:mm a').format(cityTime);

    switch (language) {
      case AppLanguage.hindi:
        return '$cityName में अभी समय है $formattedTime।';
      case AppLanguage.gujarati:
        return '$cityName માં અત્યારે સમય $formattedTime થયો છે.';
      case AppLanguage.spanish:
        return 'En $cityName son las $formattedTime.';
      case AppLanguage.french:
        return 'À $cityName, il est $formattedTime.';
      case AppLanguage.german:
        return 'In $cityName ist es $formattedTime.';
      case AppLanguage.japanese:
        return '$cityNameの現在時刻は$formattedTimeです。';
      case AppLanguage.mandarin:
        return '$cityName现在时间是$formattedTime。';
      case AppLanguage.arabic:
        return 'الساعة الآن في $cityName هي $formattedTime.';
      default:
        return 'In $cityName, the time is $formattedTime.';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cityName': cityName,
      'country': country,
      'regionCode': regionCode,
      'utcOffsetMinutes': utcOffsetMinutes,
    };
  }

  factory WorldClockCity.fromMap(Map<dynamic, dynamic> map) {
    return WorldClockCity(
      id: (map['id'] ?? '').toString(),
      cityName: (map['cityName'] ?? 'City').toString(),
      country: (map['country'] ?? '').toString(),
      regionCode: (map['regionCode'] ?? 'UTC').toString(),
      utcOffsetMinutes: (map['utcOffsetMinutes'] as num?)?.toInt() ?? 0,
    );
  }

  static const List<WorldClockCity> catalog = [
    WorldClockCity(
      id: 'new_delhi',
      cityName: 'New Delhi',
      country: 'India',
      regionCode: 'IST',
      utcOffsetMinutes: 330,
    ),
    WorldClockCity(
      id: 'london',
      cityName: 'London',
      country: 'United Kingdom',
      regionCode: 'GMT',
      utcOffsetMinutes: 0,
    ),
    WorldClockCity(
      id: 'new_york',
      cityName: 'New York',
      country: 'United States',
      regionCode: 'EST',
      utcOffsetMinutes: -300,
    ),
    WorldClockCity(
      id: 'tokyo',
      cityName: 'Tokyo',
      country: 'Japan',
      regionCode: 'JST',
      utcOffsetMinutes: 540,
    ),
    WorldClockCity(
      id: 'dubai',
      cityName: 'Dubai',
      country: 'UAE',
      regionCode: 'GST',
      utcOffsetMinutes: 240,
    ),
    WorldClockCity(
      id: 'singapore',
      cityName: 'Singapore',
      country: 'Singapore',
      regionCode: 'SGT',
      utcOffsetMinutes: 480,
    ),
    WorldClockCity(
      id: 'paris',
      cityName: 'Paris',
      country: 'France',
      regionCode: 'CET',
      utcOffsetMinutes: 60,
    ),
    WorldClockCity(
      id: 'berlin',
      cityName: 'Berlin',
      country: 'Germany',
      regionCode: 'CET',
      utcOffsetMinutes: 60,
    ),
    WorldClockCity(
      id: 'sydney',
      cityName: 'Sydney',
      country: 'Australia',
      regionCode: 'AEST',
      utcOffsetMinutes: 600,
    ),
    WorldClockCity(
      id: 'los_angeles',
      cityName: 'Los Angeles',
      country: 'United States',
      regionCode: 'PST',
      utcOffsetMinutes: -480,
    ),
    WorldClockCity(
      id: 'chicago',
      cityName: 'Chicago',
      country: 'United States',
      regionCode: 'CST',
      utcOffsetMinutes: -360,
    ),
    WorldClockCity(
      id: 'toronto',
      cityName: 'Toronto',
      country: 'Canada',
      regionCode: 'EST',
      utcOffsetMinutes: -300,
    ),
    WorldClockCity(
      id: 'sao_paulo',
      cityName: 'São Paulo',
      country: 'Brazil',
      regionCode: 'BRT',
      utcOffsetMinutes: -180,
    ),
    WorldClockCity(
      id: 'cairo',
      cityName: 'Cairo',
      country: 'Egypt',
      regionCode: 'EET',
      utcOffsetMinutes: 120,
    ),
    WorldClockCity(
      id: 'riyadh',
      cityName: 'Riyadh',
      country: 'Saudi Arabia',
      regionCode: 'AST',
      utcOffsetMinutes: 180,
    ),
    WorldClockCity(
      id: 'moscow',
      cityName: 'Moscow',
      country: 'Russia',
      regionCode: 'MSK',
      utcOffsetMinutes: 180,
    ),
    WorldClockCity(
      id: 'karachi',
      cityName: 'Karachi',
      country: 'Pakistan',
      regionCode: 'PKT',
      utcOffsetMinutes: 300,
    ),
    WorldClockCity(
      id: 'kathmandu',
      cityName: 'Kathmandu',
      country: 'Nepal',
      regionCode: 'NPT',
      utcOffsetMinutes: 345,
    ),
    WorldClockCity(
      id: 'dhaka',
      cityName: 'Dhaka',
      country: 'Bangladesh',
      regionCode: 'BST',
      utcOffsetMinutes: 360,
    ),
    WorldClockCity(
      id: 'jakarta',
      cityName: 'Jakarta',
      country: 'Indonesia',
      regionCode: 'WIB',
      utcOffsetMinutes: 420,
    ),
    WorldClockCity(
      id: 'beijing',
      cityName: 'Beijing',
      country: 'China',
      regionCode: 'CST',
      utcOffsetMinutes: 480,
    ),
    WorldClockCity(
      id: 'seoul',
      cityName: 'Seoul',
      country: 'South Korea',
      regionCode: 'KST',
      utcOffsetMinutes: 540,
    ),
    WorldClockCity(
      id: 'adelaide',
      cityName: 'Adelaide',
      country: 'Australia',
      regionCode: 'ACST',
      utcOffsetMinutes: 570,
    ),
    WorldClockCity(
      id: 'auckland',
      cityName: 'Auckland',
      country: 'New Zealand',
      regionCode: 'NZST',
      utcOffsetMinutes: 720,
    ),
  ];

  static List<WorldClockCity> defaultSelected() => [
        catalog[0], // New Delhi
        catalog[1], // London
        catalog[2], // New York
        catalog[3], // Tokyo
      ];
}