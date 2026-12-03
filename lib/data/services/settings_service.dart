import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/app_language.dart';
import '../../core/utilities/khata_calculator.dart';

class SettingsService {
  static const _keyLanguage = 'handi_language';
  static const _keyThemeMode = 'handi_theme_mode';
  static const _keyCalcMode = 'handi_calc_mode';
  static const _keyActiveMemberId = 'handi_active_member_id';

  Future<AppLanguage> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return AppLanguage.fromCode(prefs.getString(_keyLanguage));
  }

  Future<void> saveLanguage(AppLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, language.code);
  }

  Future<ThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_keyThemeMode);
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_keyThemeMode, value);
  }

  Future<CalculationMode> loadCalculationMode() async {
    final prefs = await SharedPreferences.getInstance();
    return CalculationMode.fromString(prefs.getString(_keyCalcMode));
  }

  Future<void> saveCalculationMode(CalculationMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCalcMode, mode.value);
  }

  Future<String> loadActiveMemberId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyActiveMemberId) ??
        AppConstants.defaultMembers().first.id;
  }

  Future<void> saveActiveMemberId(String memberId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyActiveMemberId, memberId);
  }
}
