import 'package:flutter/material.dart';
import 'package:fitness_app/Features/onboarding/presentation/screens/questions/weight_goal_screen.dart';
import 'package:fitness_app/Features/onboarding/presentation/screens/calculation_screen.dart';

// Wrapper screen that adapts WeightGoalScreen to accept additional parameters
class WeightGoalCopyScreen extends StatelessWidget {
  final bool isMetric;
  final int initialWeight;
  final String? selectedGoal;
  final String gender;
  final int heightInCm;
  final DateTime birthDate;
  final String? gymGoal;

  const WeightGoalCopyScreen({
    Key? key,
    required this.isMetric,
    required this.initialWeight,
    this.selectedGoal,
    required this.gender,
    required this.heightInCm,
    required this.birthDate,
    this.gymGoal,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // If a goal is already selected, go directly to calculation
    if (selectedGoal != null && selectedGoal!.toLowerCase().contains('maintain')) {
      return CalculationScreen(
        isMetric: isMetric,
        initialWeight: initialWeight,
        dreamWeight: initialWeight,
        isGaining: false,
        speedValue: 0,
        gender: gender,
        heightInCm: heightInCm,
        birthDate: birthDate,
        gymGoal: gymGoal ?? 'Maintain',
      );
    }
    
    // Otherwise use the regular weight goal screen
    return const WeightGoalScreen();
  }
}
