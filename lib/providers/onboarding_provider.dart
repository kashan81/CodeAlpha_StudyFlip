import 'package:flutter/material.dart';
import '../core/services/hive_service.dart';
import '../data/models/settings_model.dart';

class OnboardingProvider with ChangeNotifier {
  late SettingsModel _settings;

  OnboardingProvider() {
    _settings = HiveService.getSettings();
  }

  bool get hasSeenOnboarding => _settings.hasSeenOnboarding;

  void completeOnboarding() {
    _settings.hasSeenOnboarding = true;
    HiveService.saveSettings(_settings);
    notifyListeners();
  }

  void resetOnboarding() {
    _settings.hasSeenOnboarding = false;
    HiveService.saveSettings(_settings);
    notifyListeners();
  }
}
