import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mct_models.dart';

class StorageService {
  static const String _periodsKey = 'mct_periods';
  static const String _settingsKey = 'mct_settings';

  Future<void> savePeriods(List<Period> periods) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(periods.map((p) => p.toJson()).toList());
    await prefs.setString(_periodsKey, encoded);
  }

  Future<List<Period>> loadPeriods() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encoded = prefs.getString(_periodsKey);
    if (encoded == null) return [];
    final List<dynamic> decoded = json.decode(encoded);
    return decoded.map((item) => Period.fromJson(item)).toList();
  }

  Future<void> saveSettings(CycleSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(settings.toJson());
    await prefs.setString(_settingsKey, encoded);
  }

  Future<CycleSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encoded = prefs.getString(_settingsKey);
    if (encoded == null) return CycleSettings();
    return CycleSettings.fromJson(json.decode(encoded));
  }
}
