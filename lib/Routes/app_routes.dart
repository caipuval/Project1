import 'package:flutter/material.dart';
import 'package:fitness_app/Features/onboarding_screen.dart';
import 'package:fitness_app/Features/onboarding/presentation/screens/calculation_screen.dart';
import 'package:fitness_app/Screens/WorkoutHistoryScreen.dart';

class AppRouter {
  static const String mainRoute = '/';
  static const String onboardingRoute = '/onboarding';
  static const String calculationRoute = '/calculation';
  static const String workoutHistoryRoute = '/workout_history';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case mainRoute:
      case onboardingRoute:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case calculationRoute:
        // CalculationScreen requires parameters, so return a placeholder
        // In practice, this should be navigated to with proper parameters
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Calculation')),
            body: const Center(
              child: Text('Calculation screen requires parameters'),
            ),
          ),
        );
      case workoutHistoryRoute:
        return MaterialPageRoute(builder: (_) => const WorkoutHistoryScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
