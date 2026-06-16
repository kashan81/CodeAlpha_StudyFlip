import 'package:flutter/material.dart';
import '../core/services/hive_service.dart';
import '../data/models/settings_model.dart';

class ThemeProvider with ChangeNotifier {
  late SettingsModel _settings;

  ThemeProvider() {
    _settings = HiveService.getSettings();
  }

  bool get isDarkMode => _settings.isDarkMode;

  ThemeMode get themeMode => _settings.isDarkMode ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme() {
    _settings.isDarkMode = !_settings.isDarkMode;
    HiveService.saveSettings(_settings);
    notifyListeners();
  }

  void setDarkMode(bool value) {
    if (_settings.isDarkMode != value) {
      _settings.isDarkMode = value;
      HiveService.saveSettings(_settings);
      notifyListeners();
    }
  }
}
