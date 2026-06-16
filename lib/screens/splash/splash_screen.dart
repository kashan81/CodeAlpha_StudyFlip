import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/onboarding_provider.dart';
import '../../routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  void _navigateToNext() async {
    // Wait for the animation to play
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;

    final onboardingProvider = Provider.of<OnboardingProvider>(context, listen: false);
    
    if (onboardingProvider.hasSeenOnboarding) {
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Styled animated logo
            Stack(
              alignment: Alignment.center,
              children: [
                // Back card (shadow card)
                Transform.rotate(
                  angle: -0.15,
                  child: Container(
                    width: 90,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.lightSecondary.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                )
                    .animate()
                    .fade(duration: 600.ms)
                    .slide(begin: const Offset(-0.2, -0.2), end: Offset.zero, duration: 600.ms),

                // Front card
                Container(
                  width: 90,
                  height: 120,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withOpacity(0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.flip_camera_android_rounded,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                )
                    .animate()
                    .fade(duration: 600.ms)
                    .scale(begin: const Offset(0.7, 0.7), duration: 600.ms, curve: Curves.easeOutBack),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              AppStrings.appName,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            )
                .animate()
                .fade(delay: 400.ms, duration: 400.ms)
                .slideY(begin: 0.2, end: 0.0),
            const SizedBox(height: 8),
            Text(
              AppStrings.appTagline,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                fontWeight: FontWeight.w500,
              ),
            )
                .animate()
                .fade(delay: 700.ms, duration: 400.ms)
                .slideY(begin: 0.2, end: 0.0),
          ],
        ),
      ),
    );
  }
}
