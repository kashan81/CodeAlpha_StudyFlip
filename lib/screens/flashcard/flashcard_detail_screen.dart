import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/flashcard_provider.dart';
import '../../widgets/flashcard_widget.dart';
import '../../widgets/empty_state.dart';
import '../../routes/app_routes.dart';

class FlashcardDetailScreen extends StatefulWidget {
  final String? categoryId;

  const FlashcardDetailScreen({super.key, this.categoryId});

  @override
  State<FlashcardDetailScreen> createState() => _FlashcardDetailScreenState();
}

class _FlashcardDetailScreenState extends State<FlashcardDetailScreen> {
  late PageController _pageController;
  int _currentIndex = 0;
  List<GlobalKey<FlashcardWidgetState>> _cardKeys = [];
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final provider = Provider.of<FlashcardProvider>(context);

    // Get list of cards for the active category
    final studyCards = provider.getStudyFlashcards(widget.categoryId);
    final totalCards = studyCards.length;

    // Build keys for the card widgets if the size changes
    if (_cardKeys.length != totalCards) {
      _cardKeys = List.generate(totalCards, (_) => GlobalKey<FlashcardWidgetState>());
    }

    final category = widget.categoryId != null ? provider.getCategoryById(widget.categoryId!) : null;
    final categoryName = category?.name ?? 'All Decks';
    final categoryColor = category != null ? Color(category.colorValue) : AppColors.lightPrimary;

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (totalCards > 0)
            IconButton(
              icon: Icon(
                studyCards[_currentIndex].isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                color: studyCards[_currentIndex].isFavorite ? Colors.amber : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                size: 26,
              ),
              onPressed: () {
                provider.toggleFavorite(studyCards[_currentIndex].id);
              },
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: totalCards == 0
            ? EmptyState(
                icon: Icons.filter_none_rounded,
                title: 'No Cards in this Deck',
                description: 'There are no flashcards available in this category yet. Add some to start learning!',
                buttonText: 'Add Flashcard',
                onButtonPressed: () => Navigator.pushReplacementNamed(
                  context,
                  AppRoutes.addEdit,
                  arguments: widget.categoryId,
                ),
              )
            : Column(
                children: [
                  const SizedBox(height: 12),
                  // Progress indicator row
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'STUDY PROGRESS',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.1,
                              ),
                            ),
                            Text(
                              'Card ${_currentIndex + 1} of $totalCards',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: categoryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (_currentIndex + 1) / totalCards,
                            backgroundColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                            color: categoryColor,
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Center slider cards
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      physics: const BouncingScrollPhysics(),
                      onPageChanged: (index) {
                        // Reset previously flipped card
                        if (_currentIndex < _cardKeys.length && _cardKeys[_currentIndex].currentState != null) {
                          _cardKeys[_currentIndex].currentState?.reset();
                        }
                        if (!_isDisposed) {
                          setState(() {
                            _currentIndex = index;
                          });
                        }
                      },
                      itemCount: totalCards,
                      itemBuilder: (context, index) {
                        final card = studyCards[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32),
                          child: FlashcardWidget(
                            key: _cardKeys[index],
                            flashcard: card,
                            categoryColor: categoryColor,
                            onFavoriteToggle: () {
                              provider.toggleFavorite(card.id);
                            },
                          ),
                        );
                      },
                    ),
                  ),

                  // Bottom action buttons panel
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Previous button
                        _buildNavButton(
                          icon: Icons.arrow_back_rounded,
                          label: 'Prev',
                          isEnabled: _currentIndex > 0,
                          onPressed: () {
                            _pageController.previousPage(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeInOut,
                            );
                          },
                          theme: theme,
                          isDark: isDark,
                        ),

                        // Center Flip action trigger
                        ElevatedButton.icon(
                          onPressed: () {
                            if (_currentIndex < _cardKeys.length) {
                              _cardKeys[_currentIndex].currentState?.flip();
                            }
                          },
                          icon: const Icon(Icons.flip_rounded, size: 20),
                          label: const Text('Flip Card'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: categoryColor,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(150, 56),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),

                        // Next button
                        _buildNavButton(
                          icon: Icons.arrow_forward_rounded,
                          label: 'Next',
                          isEnabled: _currentIndex < totalCards - 1,
                          onPressed: () {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeInOut,
                            );
                          },
                          theme: theme,
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildNavButton({
    required IconData icon,
    required String label,
    required bool isEnabled,
    required VoidCallback onPressed,
    required ThemeData theme,
    required bool isDark,
  }) {
    final buttonColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final contentColor = isEnabled
        ? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)
        : (isDark ? AppColors.darkBorder : AppColors.lightBorder);

    return OutlinedButton(
      onPressed: isEnabled ? onPressed : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: contentColor,
        side: BorderSide(color: isEnabled ? borderColor : Colors.transparent),
        backgroundColor: isEnabled ? buttonColor : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        minimumSize: const Size(64, 56),
      ),
      child: Icon(icon, color: contentColor),
    );
  }
}
