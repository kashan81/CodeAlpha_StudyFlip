import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/flashcard_provider.dart';
import '../../providers/theme_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/empty_state.dart';
import '../../data/models/category_model.dart';
import '../../data/models/flashcard_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final flashcardProvider = Provider.of<FlashcardProvider>(context);

    final filteredCards = flashcardProvider.filteredFlashcards;
    final totalCards = flashcardProvider.totalFlashcardsCount;
    final totalFavs = flashcardProvider.totalFavoritesCount;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row (Greeting, Theme Toggle, Settings)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.homeGreeting,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStrings.appName,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      // Theme toggle
                      IconButton(
                        onPressed: () {
                          Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
                        },
                        icon: Icon(
                          isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                          color: isDark ? Colors.amber : AppColors.lightTextPrimary,
                        ),
                      ),
                      // Settings
                      IconButton(
                        onPressed: () {
                          Navigator.pushNamed(context, AppRoutes.settings);
                        },
                        icon: const Icon(Icons.settings_outlined),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Statistics Summary Card Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: AppStrings.statTotalCards,
                      value: '$totalCards',
                      icon: Icons.copy_rounded,
                      accentColor: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: StatCard(
                      title: AppStrings.statFavorites,
                      value: '$totalFavs',
                      icon: Icons.star_rounded,
                      accentColor: Colors.amber,
                    ),
                  ),
                ],
              ),
            ),

            // Search Bar Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  flashcardProvider.updateSearchQuery(value);
                },
                decoration: InputDecoration(
                  hintText: AppStrings.searchPlaceholder,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            flashcardProvider.updateSearchQuery('');
                          },
                        )
                      : null,
                ),
              ),
            ),

            // Category Section Title + Action Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.sectionCategories,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _showAddCategorySheet(context),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('New Category'),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.primary,
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            // Categories horizontal list row
            SizedBox(
              height: 48,
              child: ListView.builder(
                padding: const EdgeInsets.only(left: 20, right: 20),
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: flashcardProvider.categories.length + 2, // 'All' + Categories + Favorites filter
                itemBuilder: (context, index) {
                  // Index 0: All Chip
                  if (index == 0) {
                    final isSelected = flashcardProvider.selectedCategoryId == null && !flashcardProvider.isOnlyFavorites;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10.0),
                      child: FilterChip(
                        selected: isSelected,
                        label: const Text('All Cards'),
                        onSelected: (selected) {
                          flashcardProvider.selectCategory(null);
                          if (flashcardProvider.isOnlyFavorites) {
                            flashcardProvider.toggleOnlyFavoritesFilter();
                          }
                        },
                        selectedColor: theme.colorScheme.primary.withOpacity(0.15),
                        checkmarkColor: theme.colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected ? theme.colorScheme.primary : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                          ),
                        ),
                      ),
                    );
                  }

                  // Index 1: Favorites Chip filter
                  if (index == 1) {
                    final isSelected = flashcardProvider.isOnlyFavorites;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10.0),
                      child: FilterChip(
                        selected: isSelected,
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                            const SizedBox(width: 4),
                            const Text('Starred Only'),
                          ],
                        ),
                        onSelected: (selected) {
                          flashcardProvider.toggleOnlyFavoritesFilter();
                        },
                        selectedColor: Colors.amber.withOpacity(0.15),
                        checkmarkColor: Colors.amber,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected ? Colors.amber : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                          ),
                        ),
                      ),
                    );
                  }

                  // Other indices: Category models
                  final catIndex = index - 2;
                  final category = flashcardProvider.categories[catIndex];
                  final isSelected = flashcardProvider.selectedCategoryId == category.id && !flashcardProvider.isOnlyFavorites;
                  final catColor = Color(category.colorValue);

                  return Padding(
                    padding: const EdgeInsets.only(right: 10.0),
                    child: GestureDetector(
                      onLongPress: () => _confirmDeleteCategory(context, category),
                      child: FilterChip(
                        selected: isSelected,
                        avatar: Icon(
                          IconData(category.iconCode, fontFamily: 'MaterialIcons'),
                          size: 16,
                          color: isSelected ? catColor : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                        ),
                        label: Text(category.name),
                        onSelected: (selected) {
                          if (flashcardProvider.isOnlyFavorites) {
                            flashcardProvider.toggleOnlyFavoritesFilter();
                          }
                          flashcardProvider.selectCategory(category.id);
                        },
                        selectedColor: catColor.withOpacity(0.15),
                        checkmarkColor: catColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected ? catColor : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Flashcards Content Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _getSectionTitle(flashcardProvider),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${filteredCards.length} found',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // Flashcard List/Grid (Scrollable)
            Expanded(
              child: filteredCards.isEmpty
                  ? EmptyState(
                      icon: Icons.find_in_page_outlined,
                      title: 'No Flashcards found',
                      description: 'Create your first flashcard by tapping the floating action button below, or adjust your active filters.',
                      buttonText: totalCards == 0 ? 'Create Card' : null,
                      onButtonPressed: totalCards == 0
                          ? () => Navigator.pushNamed(context, AppRoutes.addEdit)
                          : null,
                    )
                  : _buildCardsView(context, filteredCards, flashcardProvider, theme, isDark),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to add card, pass active category as hint argument if possible
          Navigator.pushNamed(
            context,
            AppRoutes.addEdit,
            arguments: flashcardProvider.selectedCategoryId,
          );
        },
        tooltip: 'Add Flashcard',
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  String _getSectionTitle(FlashcardProvider provider) {
    if (provider.isOnlyFavorites) {
      return AppStrings.sectionFavorites;
    }
    if (provider.selectedCategoryId != null) {
      final cat = provider.getCategoryById(provider.selectedCategoryId!);
      return cat?.name ?? AppStrings.sectionRecent;
    }
    return AppStrings.sectionRecent;
  }

  Widget _buildCardsView(
    BuildContext context,
    List<FlashcardModel> cards,
    FlashcardProvider provider,
    ThemeData theme,
    bool isDark,
  ) {
    final orientation = MediaQuery.of(context).orientation;
    final isTablet = MediaQuery.of(context).size.width > 600;
    
    final crossAxisCount = (isTablet || orientation == Orientation.landscape) ? 2 : 1;

    return AnimationLimiter(
      child: GridView.builder(
        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 80, top: 8),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          mainAxisExtent: 140,
        ),
        physics: const BouncingScrollPhysics(),
        itemCount: cards.length,
        itemBuilder: (context, index) {
          final card = cards[index];
          final category = provider.getCategoryById(card.category);
          final categoryColor = category != null ? Color(category.colorValue) : AppColors.lightPrimary;

          return AnimationConfiguration.staggeredGrid(
            position: index,
            duration: const Duration(milliseconds: 375),
            columnCount: crossAxisCount,
            child: ScaleAnimation(
              scale: 0.9,
              child: FadeInAnimation(
                child: Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      // Navigate to details page starting at this card's index in the filtered deck
                      Navigator.pushNamed(
                        context,
                        AppRoutes.detail,
                        arguments: card.category,
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          // Category Left Indicator Strip
                          Container(
                            width: 6,
                            height: double.infinity,
                            decoration: BoxDecoration(
                              color: categoryColor,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 14),
                          
                          // Question Text & Category Tag
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  card.question,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: categoryColor.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    category?.name ?? 'General',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: categoryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          // Operations Actions Column
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              GestureDetector(
                                onTap: () => provider.toggleFavorite(card.id),
                                child: Icon(
                                  card.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                                  color: card.isFavorite ? Colors.amber : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                                  size: 24,
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, size: 20),
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        AppRoutes.addEdit,
                                        arguments: card.id,
                                      );
                                    },
                                    constraints: const BoxConstraints(),
                                    padding: EdgeInsets.zero,
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                                    color: AppColors.error,
                                    onPressed: () => _confirmDeleteFlashcard(context, card, provider),
                                    constraints: const BoxConstraints(),
                                    padding: EdgeInsets.zero,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDeleteFlashcard(BuildContext context, FlashcardModel card, FlashcardProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(AppStrings.confirmDeleteTitle),
          content: const Text(AppStrings.confirmDeleteContent),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(AppStrings.cancelAction),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              onPressed: () {
                provider.deleteFlashcard(card.id);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text(AppStrings.msgCardDeleted)),
                );
              },
              child: const Text(AppStrings.deleteAction),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteCategory(BuildContext context, CategoryModel category) {
    final provider = Provider.of<FlashcardProvider>(context, listen: false);
    final count = provider.getCardCountForCategory(category.id);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Delete "${category.name}"?'),
          content: Text(
            'Deleting this category will also permanently delete all $count associated flashcard(s). Are you sure you want to proceed?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(AppStrings.cancelAction),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              onPressed: () {
                provider.deleteCategory(category.id);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Category "${category.name}" deleted.')),
                );
              },
              child: const Text(AppStrings.deleteAction),
            ),
          ],
        );
      },
    );
  }

  void _showAddCategorySheet(BuildContext context) {
    final textController = TextEditingController();
    Color selectedColor = AppColors.categoryColors[0];
    int selectedIconCode = Icons.school.codePoint;

    final List<IconData> iconsList = [
      Icons.school,
      Icons.code,
      Icons.translate,
      Icons.menu_book,
      Icons.science,
      Icons.calculate,
      Icons.palette,
      Icons.music_note,
      Icons.sports_basketball,
      Icons.flight,
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final theme = Theme.of(context);
            final isDark = theme.brightness == Brightness.dark;

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Create Category',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: textController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: AppStrings.labelNewCategoryName,
                      hintText: 'e.g. Science',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Category Color',
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: AppColors.categoryColors.length,
                      itemBuilder: (context, colorIdx) {
                        final color = AppColors.categoryColors[colorIdx];
                        final isSelected = selectedColor == color;
                        return Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: InkWell(
                            onTap: () {
                              setSheetState(() => selectedColor = color);
                            },
                            child: CircleAvatar(
                              backgroundColor: color,
                              radius: 18,
                              child: isSelected
                                  ? const Icon(Icons.check, size: 18, color: Colors.white)
                                  : null,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Category Icon',
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 48,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: iconsList.length,
                      itemBuilder: (context, iconIdx) {
                        final icon = iconsList[iconIdx];
                        final isSelected = selectedIconCode == icon.codePoint;
                        return Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: InkWell(
                            onTap: () {
                              setSheetState(() => selectedIconCode = icon.codePoint);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? selectedColor.withOpacity(0.15)
                                    : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? selectedColor
                                      : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                                ),
                              ),
                              child: Icon(
                                icon,
                                color: isSelected ? selectedColor : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      final name = textController.text.trim();
                      if (name.isNotEmpty) {
                        Provider.of<FlashcardProvider>(context, listen: false).addCategory(
                          name,
                          selectedIconCode,
                          selectedColor.value,
                        );
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Category "$name" created successfully!')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: selectedColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Add Category'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
