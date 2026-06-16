import 'dart:math';
import 'package:flutter/material.dart';
import '../data/models/flashcard_model.dart';
import '../core/constants/app_colors.dart';

class FlashcardWidget extends StatefulWidget {
  final FlashcardModel flashcard;
  final Color categoryColor;
  final VoidCallback onFavoriteToggle;

  const FlashcardWidget({
    super.key,
    required this.flashcard,
    required this.categoryColor,
    required this.onFavoriteToggle,
  });

  @override
  State<FlashcardWidget> createState() => FlashcardWidgetState();
}

class FlashcardWidgetState extends State<FlashcardWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: pi).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Exposed method so parent screens can trigger flip programmatically if needed
  void flip() {
    if (_controller.status == AnimationStatus.dismissed) {
      _controller.forward();
    } else if (_controller.status == AnimationStatus.completed) {
      _controller.reverse();
    }
  }

  void reset() {
    _controller.reset();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final angle = _animation.value;
        final isFrontSide = angle < pi / 2;

        return Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001) // perspective depth
            ..rotateY(angle),
          alignment: Alignment.center,
          child: GestureDetector(
            onTap: flip,
            child: isFrontSide
                ? _buildCardSide(
                    isFront: true,
                    content: widget.flashcard.question,
                    label: 'QUESTION',
                    actionLabel: 'Show Answer',
                    icon: Icons.help_outline,
                    theme: theme,
                    isDark: isDark,
                  )
                : Transform(
                    // Rotate the back side content so it's not mirrored
                    transform: Matrix4.identity()..rotateY(pi),
                    alignment: Alignment.center,
                    child: _buildCardSide(
                      isFront: false,
                      content: widget.flashcard.answer,
                      label: 'ANSWER',
                      actionLabel: 'Show Question',
                      icon: Icons.check_circle_outline,
                      theme: theme,
                      isDark: isDark,
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildCardSide({
    required bool isFront,
    required String content,
    required String label,
    required String actionLabel,
    required IconData icon,
    required ThemeData theme,
    required bool isDark,
  }) {
    return Container(
      width: double.infinity,
      height: 380,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? AppColors.darkCardShadow : AppColors.lightCardShadow,
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Top Accent Color Strip
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 8,
              child: Container(color: widget.categoryColor),
            ),

            // Subtle Background Watermark Icon
            Positioned(
              right: -20,
              bottom: -20,
              child: Icon(
                icon,
                size: 150,
                color: widget.categoryColor.withOpacity(0.06),
              ),
            ),

            // Card Contents
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  // Header row: Question/Answer label & Favorite toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: widget.categoryColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          label,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: widget.categoryColor,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: widget.onFavoriteToggle,
                        icon: Icon(
                          widget.flashcard.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                          color: widget.flashcard.isFavorite ? Colors.amber : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // Text Area (scrollable if content overflows)
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            content,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontSize: content.length > 100 ? 20 : 24,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Footer action note
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.flip_camera_android_rounded,
                              size: 16,
                              color: widget.categoryColor,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              actionLabel,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: widget.categoryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
