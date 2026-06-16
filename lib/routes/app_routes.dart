import 'package:flutter/material.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/flashcard/flashcard_detail_screen.dart';
import '../screens/add_edit/add_edit_flashcard_screen.dart';
import '../screens/settings/settings_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String detail = '/detail';
  static const String addEdit = '/add-edit';
  static const String settings = '/settings';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _buildFadeRoute(const SplashScreen());
      case AppRoutes.onboarding:
        return _buildSlideRoute(const OnboardingScreen(), AxisDirection.left);
      case AppRoutes.home:
        return _buildFadeRoute(const HomeScreen());
      case AppRoutes.detail:
        final categoryId = settings.arguments as String?;
        return _buildSlideRoute(FlashcardDetailScreen(categoryId: categoryId), AxisDirection.up);
      case AppRoutes.addEdit:
        final flashcardId = settings.arguments as String?;
        return _buildSlideRoute(AddEditFlashcardScreen(flashcardId: flashcardId), AxisDirection.up);
      case AppRoutes.settings:
        return _buildSlideRoute(const SettingsScreen(), AxisDirection.left);
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text(
                'No route defined for ${settings.name}',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
        );
    }
  }

  static Route _buildFadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 500),
    );
  }

  static Route _buildSlideRoute(Widget page, AxisDirection direction) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        Offset begin;
        switch (direction) {
          case AxisDirection.left:
            begin = const Offset(1.0, 0.0);
            break;
          case AxisDirection.right:
            begin = const Offset(-1.0, 0.0);
            break;
          case AxisDirection.up:
            begin = const Offset(0.0, 1.0);
            break;
          case AxisDirection.down:
            begin = const Offset(0.0, -1.0);
            break;
        }

        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;
        final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 400),
    );
  }
}
