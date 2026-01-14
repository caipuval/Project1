import 'package:flutter/material.dart';
import 'package:fitness_app/Features/onboarding/presentation/screens/questions/weight_height_screen.dart';

// Wrapper screen that adapts WeightHeightScreen to accept additional parameters
class WeightHeightCopyScreen extends StatelessWidget {
  final bool isMetric;
  final int initialWeight;
  final String? gymGoal;
  final int? initialHeightInCm;

  const WeightHeightCopyScreen({
    Key? key,
    required this.isMetric,
    required this.initialWeight,
    this.gymGoal,
    this.initialHeightInCm,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Use the regular weight height screen
    // It will handle the weight/height input
    return const WeightHeightScreen();
  }
}
