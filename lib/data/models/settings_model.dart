import 'package:hive/hive.dart';

part 'settings_model.g.dart';

@HiveType(typeId: 2)
class SettingsModel extends HiveObject {
  @HiveField(0)
  bool isDarkMode;

  @HiveField(1)
  bool hasSeenOnboarding;

  SettingsModel({
    this.isDarkMode = false,
    this.hasSeenOnboarding = false,
  });

  SettingsModel copyWith({
    bool? isDarkMode,
    bool? hasSeenOnboarding,
  }) {
    return SettingsModel(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
    );
  }
}
