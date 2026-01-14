import 'package:flutter/material.dart';
import '../models/intensity_level.dart';
import 'SaveWorkout.dart';

class SaveWorkout1 extends StatelessWidget {
  final int duration;
  final int volume;
  final int prs;
  final String? workoutType;
  final double? distance;
  final String? exerciseName;
  final IntensityLevel? intensityLevel;
  final String? initialTitle;
  final String? runId;

  const SaveWorkout1({
    Key? key,
    required this.duration,
    required this.volume,
    required this.prs,
    this.workoutType,
    this.distance,
    this.exerciseName,
    this.intensityLevel,
    this.initialTitle,
    this.runId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SaveWorkout(
      duration: duration,
      volume: volume,
      prs: prs,
      workoutType: workoutType,
      distance: distance,
      exerciseName: exerciseName,
      intensityLevel: intensityLevel,
      initialTitle: initialTitle,
      headerTitle: 'Save Meal',
      titleHint: 'Meal title',
      descriptionHint: 'Describe your meal',
      primaryButtonText: 'Publish Meal',
      isMealMode: true,
      runId: runId,
    );
  }
}
