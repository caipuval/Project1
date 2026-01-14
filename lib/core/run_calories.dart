class RunCalories {
  // Placeholder compute to match current callers in RunCardOpen.dart
  // TODO: Replace with validated MET-based formula.
  static int compute({
    required double weightKg,
    required double distanceMeters,
    required int durationSeconds,
    String? gender,
  }) {
    // Simple estimate: kcal ~= 1 kcal/kg/km
    final double distanceKm = distanceMeters / 1000.0;
    final double kcal = (weightKg > 0 ? weightKg : 70.0) * distanceKm;
    return kcal.round();
  }
}
