import 'package:flutter/material.dart';
import '../core/services/hive_service.dart';
import '../data/models/flashcard_model.dart';
import '../data/models/category_model.dart';

class FlashcardProvider with ChangeNotifier {
  List<FlashcardModel> _flashcards = [];
  List<CategoryModel> _categories = [];

  String? _selectedCategoryId;
  String _searchQuery = '';
  bool _isOnlyFavorites = false;

  FlashcardProvider() {
    _loadFromDatabase();
  }

  // Load initial data
  void _loadFromDatabase() {
    _flashcards = HiveService.flashcardsBox.values.toList();
    _categories = HiveService.categoriesBox.values.toList();
    notifyListeners();
  }

  // Getters
  List<CategoryModel> get categories => _categories;
  
  String? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  bool get isOnlyFavorites => _isOnlyFavorites;

  // Setters for filters
  void selectCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleOnlyFavoritesFilter() {
    _isOnlyFavorites = !_isOnlyFavorites;
    notifyListeners();
  }

  void resetFilters() {
    _selectedCategoryId = null;
    _searchQuery = '';
    _isOnlyFavorites = false;
    notifyListeners();
  }

  // Reactive filtered list of flashcards
  List<FlashcardModel> get filteredFlashcards {
    return _flashcards.where((fc) {
      // Category filter
      if (_selectedCategoryId != null && fc.category != _selectedCategoryId) {
        return false;
      }
      // Favorites filter
      if (_isOnlyFavorites && !fc.isFavorite) {
        return false;
      }
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchQuestion = fc.question.toLowerCase().contains(query);
        final matchAnswer = fc.answer.toLowerCase().contains(query);
        if (!matchQuestion && !matchAnswer) {
          return false;
        }
      }
      return true;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Raw flashcards list
  List<FlashcardModel> get allFlashcards => _flashcards;

  // Flashcards filtered *only* by selected category (useful for swipe/study detail view)
  List<FlashcardModel> getStudyFlashcards(String? categoryId) {
    var list = _flashcards;
    if (categoryId != null) {
      list = list.where((fc) => fc.category == categoryId).toList();
    }
    // Sort by creation date
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  // CRUD operations
  Future<void> addFlashcard(String question, String answer, String categoryId) async {
    final id = 'fc_${DateTime.now().millisecondsSinceEpoch}';
    final newCard = FlashcardModel(
      id: id,
      question: question,
      answer: answer,
      category: categoryId,
      isFavorite: false,
      createdAt: DateTime.now(),
    );

    // Save to Hive
    await HiveService.flashcardsBox.put(id, newCard);
    
    // Update local state
    _flashcards.add(newCard);
    notifyListeners();
  }

  Future<void> updateFlashcard(String id, String question, String answer, String categoryId) async {
    final box = HiveService.flashcardsBox;
    final existingCard = box.get(id);
    
    if (existingCard != null) {
      final updatedCard = existingCard.copyWith(
        question: question,
        answer: answer,
        category: categoryId,
      );
      
      await box.put(id, updatedCard);
      
      // Update local state list
      final index = _flashcards.indexWhere((fc) => fc.id == id);
      if (index != -1) {
        _flashcards[index] = updatedCard;
      }
      notifyListeners();
    }
  }

  Future<void> deleteFlashcard(String id) async {
    // Delete from Hive
    await HiveService.flashcardsBox.delete(id);
    
    // Update local state
    _flashcards.removeWhere((fc) => fc.id == id);
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    final box = HiveService.flashcardsBox;
    final card = box.get(id);
    if (card != null) {
      card.isFavorite = !card.isFavorite;
      await card.save(); // hive saves inline when model extends HiveObject
      
      // Sync local list
      final index = _flashcards.indexWhere((fc) => fc.id == id);
      if (index != -1) {
        _flashcards[index].isFavorite = card.isFavorite;
      }
      notifyListeners();
    }
  }

  // Category management
  Future<void> addCategory(String name, int iconCode, int colorValue) async {
    final id = 'cat_${DateTime.now().millisecondsSinceEpoch}';
    final newCat = CategoryModel(
      id: id,
      name: name,
      iconCode: iconCode,
      colorValue: colorValue,
    );

    // Save to Hive
    await HiveService.categoriesBox.put(id, newCat);
    
    // Update local state
    _categories.add(newCat);
    notifyListeners();
  }

  Future<void> deleteCategory(String categoryId) async {
    // Note: Deleting a category should ideally clean up or re-assign flashcards.
    // We will delete all flashcards associated with this category.
    await HiveService.categoriesBox.delete(categoryId);
    
    final cardsToDelete = _flashcards.where((fc) => fc.category == categoryId).toList();
    for (var card in cardsToDelete) {
      await HiveService.flashcardsBox.delete(card.id);
    }

    _categories.removeWhere((cat) => cat.id == categoryId);
    _flashcards.removeWhere((fc) => fc.category == categoryId);
    
    if (_selectedCategoryId == categoryId) {
      _selectedCategoryId = null;
    }
    
    notifyListeners();
  }

  // Statistics
  int get totalFlashcardsCount => _flashcards.length;
  
  int get totalFavoritesCount => _flashcards.where((fc) => fc.isFavorite).length;

  int getCardCountForCategory(String categoryId) {
    return _flashcards.where((fc) => fc.category == categoryId).length;
  }

  CategoryModel? getCategoryById(String categoryId) {
    try {
      return _categories.firstWhere((cat) => cat.id == categoryId);
    } catch (_) {
      return null;
    }
  }

  // Reset all database elements (useful for testing/clearing storage)
  Future<void> resetAllData() async {
    await HiveService.flashcardsBox.clear();
    await HiveService.categoriesBox.clear();
    await HiveService.settingsBox.clear();
    
    // Re-seed
    await HiveService.init();
    _loadFromDatabase();
  }
}
