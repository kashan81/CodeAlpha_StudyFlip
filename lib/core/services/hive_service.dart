import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/flashcard_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/settings_model.dart';

class HiveService {
  HiveService._();

  static const String flashcardsBoxName = 'flashcards';
  static const String categoriesBoxName = 'categories';
  static const String settingsBoxName = 'settings';

  static late Box<FlashcardModel> _flashcardsBox;
  static late Box<CategoryModel> _categoriesBox;
  static late Box<SettingsModel> _settingsBox;

  static Box<FlashcardModel> get flashcardsBox => _flashcardsBox;
  static Box<CategoryModel> get categoriesBox => _categoriesBox;
  static Box<SettingsModel> get settingsBox => _settingsBox;

  static Future<void> init() async {
    // Initialize Hive for Flutter
    await Hive.initFlutter();

    // Register Type Adapters
    Hive.registerAdapter(FlashcardModelAdapter());
    Hive.registerAdapter(CategoryModelAdapter());
    Hive.registerAdapter(SettingsModelAdapter());

    // Open Box instances
    _flashcardsBox = await Hive.openBox<FlashcardModel>(flashcardsBoxName);
    _categoriesBox = await Hive.openBox<CategoryModel>(categoriesBoxName);
    _settingsBox = await Hive.openBox<SettingsModel>(settingsBoxName);

    // Initial Database Seeding
    await _seedDatabaseIfNeeded();
  }

  static Future<void> _seedDatabaseIfNeeded() async {
    // Ensure Settings exist
    if (_settingsBox.isEmpty) {
      await _settingsBox.put(
        'app_settings',
        SettingsModel(isDarkMode: false, hasSeenOnboarding: false),
      );
    }

    // Seed default categories if empty
    if (_categoriesBox.isEmpty) {
      final defaultCategories = [
        CategoryModel(
          id: 'cat_general',
          name: 'General Knowledge',
          iconCode: Icons.lightbulb_outline.codePoint,
          colorValue: const Color(0xFF3B82F6).value, // Blue
        ),
        CategoryModel(
          id: 'cat_programming',
          name: 'Programming',
          iconCode: Icons.code.codePoint,
          colorValue: const Color(0xFF10B981).value, // Emerald
        ),
        CategoryModel(
          id: 'cat_languages',
          name: 'Languages',
          iconCode: Icons.translate.codePoint,
          colorValue: const Color(0xFF8B5CF6).value, // Violet
        ),
        CategoryModel(
          id: 'cat_history',
          name: 'History',
          iconCode: Icons.menu_book.codePoint,
          colorValue: const Color(0xFFF59E0B).value, // Amber
        ),
      ];

      for (var cat in defaultCategories) {
        await _categoriesBox.put(cat.id, cat);
      }
    }

    // Seed default flashcards if empty
    if (_flashcardsBox.isEmpty) {
      final defaultFlashcards = [
        // General Knowledge
        FlashcardModel(
          id: 'fc_gk1',
          question: 'What is the approximate speed of light?',
          answer: 'Approximately 299,792 kilometers per second (or 186,282 miles per second) in a vacuum.',
          category: 'cat_general',
          isFavorite: true,
          createdAt: DateTime.now().subtract(const Duration(days: 4)),
        ),
        FlashcardModel(
          id: 'fc_gk2',
          question: 'Which chemical element has the symbol Au?',
          answer: 'Gold. Its atomic number is 79, and the symbol comes from the Latin word "aurum" meaning shining dawn.',
          category: 'cat_general',
          isFavorite: false,
          createdAt: DateTime.now().subtract(const Duration(days: 4)),
        ),
        // Programming
        FlashcardModel(
          id: 'fc_prog1',
          question: 'What is the main difference between StatelessWidget and StatefulWidget in Flutter?',
          answer: 'StatelessWidget is immutable, meaning its properties cannot change once built. StatefulWidget can maintain mutable state that can change over time and trigger rebuilds using setState().',
          category: 'cat_programming',
          isFavorite: true,
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
        FlashcardModel(
          id: 'fc_prog2',
          question: 'What is the complexity of searching an element in a balanced binary search tree?',
          answer: 'O(log n) in average and worst-case scenarios, where n is the number of elements.',
          category: 'cat_programming',
          isFavorite: false,
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
        // Languages
        FlashcardModel(
          id: 'fc_lang1',
          question: 'How do you say "Thank you very much" in Japanese?',
          answer: 'Domo arigatou gozaimasu (どうもありがとうございます).',
          category: 'cat_languages',
          isFavorite: false,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
        // History
        FlashcardModel(
          id: 'fc_hist1',
          question: 'In which year did the Titanic sink?',
          answer: 'The Titanic sank on April 15, 1912, during its maiden voyage, after colliding with an iceberg.',
          category: 'cat_history',
          isFavorite: false,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ];

      for (var fc in defaultFlashcards) {
        await _flashcardsBox.put(fc.id, fc);
      }
    }
  }

  // Helper getters/setters for Settings
  static SettingsModel getSettings() {
    return _settingsBox.get('app_settings') ?? SettingsModel();
  }

  static Future<void> saveSettings(SettingsModel settings) async {
    await _settingsBox.put('app_settings', settings);
  }
}
