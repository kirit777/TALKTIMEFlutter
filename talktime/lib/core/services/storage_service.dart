import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talktime/core/constants/storage_keys.dart';

abstract class StorageService {
  bool getBool(String key, {bool defaultValue = false});
  Future<bool> setBool(String key, bool value);

  int getInt(String key, {int defaultValue = 0});
  Future<bool> setInt(String key, int value);

  double getDouble(String key, {double defaultValue = 0.0});
  Future<bool> setDouble(String key, double value);

  String getString(String key, {String defaultValue = ''});
  Future<bool> setString(String key, String value);

  Box<dynamic> box(String boxName);
  Map<String, dynamic> exportAllPreferences();
  Future<void> importAllPreferences(Map<String, dynamic> data);
}

class LocalStorageService implements StorageService {
  LocalStorageService._(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStorageService> initialize() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<dynamic>(StorageKeys.settingsBox),
      Hive.openBox<dynamic>(StorageKeys.schedulesBox),
      Hive.openBox<dynamic>(StorageKeys.remindersBox),
      Hive.openBox<dynamic>(StorageKeys.historyBox),
      Hive.openBox<dynamic>(StorageKeys.worldClockBox),
    ]);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return LocalStorageService._(prefs);
  }

  @override
  bool getBool(String key, {bool defaultValue = false}) {
    return _prefs.getBool(key) ?? defaultValue;
  }

  @override
  Future<bool> setBool(String key, bool value) {
    return _prefs.setBool(key, value);
  }

  @override
  int getInt(String key, {int defaultValue = 0}) {
    return _prefs.getInt(key) ?? defaultValue;
  }

  @override
  Future<bool> setInt(String key, int value) {
    return _prefs.setInt(key, value);
  }

  @override
  double getDouble(String key, {double defaultValue = 0.0}) {
    return _prefs.getDouble(key) ?? defaultValue;
  }

  @override
  Future<bool> setDouble(String key, double value) {
    return _prefs.setDouble(key, value);
  }

  @override
  String getString(String key, {String defaultValue = ''}) {
    return _prefs.getString(key) ?? defaultValue;
  }

  @override
  Future<bool> setString(String key, String value) {
    return _prefs.setString(key, value);
  }

  @override
  Box<dynamic> box(String boxName) {
    return Hive.box<dynamic>(boxName);
  }

  @override
  Map<String, dynamic> exportAllPreferences() {
    final Map<String, dynamic> exported = {};
    for (final String key in _prefs.getKeys()) {
      exported[key] = _prefs.get(key);
    }
    return exported;
  }

  @override
  Future<void> importAllPreferences(Map<String, dynamic> data) async {
    for (final MapEntry<String, dynamic> entry in data.entries) {
      final dynamic value = entry.value;
      if (value is bool) {
        await _prefs.setBool(entry.key, value);
      } else if (value is int) {
        await _prefs.setInt(entry.key, value);
      } else if (value is double) {
        await _prefs.setDouble(entry.key, value);
      } else if (value is String) {
        await _prefs.setString(entry.key, value);
      }
    }
  }
}