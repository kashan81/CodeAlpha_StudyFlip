import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/theme_provider.dart';
import '../../providers/flashcard_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final themeProvider = Provider.of<ThemeProvider>(context);
    final flashcardProvider = Provider.of<FlashcardProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settingsTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          children: [
            // Theme Customisation Group
            _buildSectionHeader(theme, 'APPEARANCE'),
            Card(
              child: SwitchListTile(
                title: const Text(
                  AppStrings.settingsDarkMode,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  isDark ? 'Dark theme is active' : 'Light theme is active',
                  style: TextStyle(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                secondary: Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  color: theme.colorScheme.primary,
                ),
                value: themeProvider.isDarkMode,
                onChanged: (bool value) {
                  themeProvider.setDarkMode(value);
                },
              ),
            ),
            const SizedBox(height: 24),

            // Statistics Summary
            _buildSectionHeader(theme, 'APP DATA SUMMARY'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildStatRow(
                      context: context,
                      label: 'Total Flashcards',
                      value: '${flashcardProvider.totalFlashcardsCount}',
                      icon: Icons.copy_rounded,
                      color: theme.colorScheme.primary,
                      isDark: isDark,
                    ),
                    const Divider(height: 24),
                    _buildStatRow(
                      context: context,
                      label: 'Categories',
                      value: '${flashcardProvider.categories.length}',
                      icon: Icons.folder_open_rounded,
                      color: AppColors.success,
                      isDark: isDark,
                    ),
                    const Divider(height: 24),
                    _buildStatRow(
                      context: context,
                      label: 'Starred Items',
                      value: '${flashcardProvider.totalFavoritesCount}',
                      icon: Icons.star_rounded,
                      color: Colors.amber,
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Info and CodeAlpha details
            _buildSectionHeader(theme, 'ABOUT INTERNSHIP'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.workspace_premium_rounded,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.appName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                AppStrings.settingsVersion,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppStrings.settingsAboutDesc,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        height: 1.4,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                    const Divider(height: 24),
                    Text(
                      'Task Information:',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '• Task 1: Flashcard Quiz App\n• Purpose: Memorization & Learning Active Recall\n• Organization: CodeAlpha App Development Internship',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        height: 1.5,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Danger settings: Reset database
            _buildSectionHeader(theme, 'MAINTENANCE'),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: AppColors.error.withOpacity(0.3), width: 1.5),
              ),
              child: ListTile(
                title: const Text(
                  'Reset App Database',
                  style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Delete all flashcards, categories and reset theme settings to default seeding.',
                  style: TextStyle(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                leading: const Icon(
                  Icons.delete_forever_rounded,
                  color: AppColors.error,
                ),
                onTap: () => _confirmResetData(context, flashcardProvider),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 12.0, bottom: 8.0),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildStatRow({
    required BuildContext context,
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 14),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  void _confirmResetData(BuildContext context, FlashcardProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Reset All Study Data?'),
          content: const Text(
            'This action will permanently delete all your custom categories and flashcards, and restore initial seed cards. This operation is irreversible.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(AppStrings.cancelAction),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              onPressed: () async {
                Navigator.of(context).pop();
                
                // Show loading indicator
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(child: CircularProgressIndicator()),
                );

                await provider.resetAllData();
                
                if (context.mounted) {
                  Navigator.of(context).pop(); // dismiss loader
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('StudyFlip database has been successfully reset!')),
                  );
                }
              },
              child: const Text('Reset All'),
            ),
          ],
        );
      },
    );
  }
}
