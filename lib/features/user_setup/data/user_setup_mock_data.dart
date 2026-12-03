import 'package:flutter/material.dart';

import 'user_setup_models.dart';

/// Local mock data, default presets, and metabolic calculation helpers
/// for the `user_setup` feature (Screens 06 & 07).
abstract final class UserSetupMockData {
  static const String healthyMealBannerAsset =
      'assets/images/user_setup/healthy_meal_banner.jpg';

  // Default biometric starting values matching reference screen_06.
  static const int defaultAge = 28;
  static const double defaultHeightCm = 168.0;
  static const double defaultWeightKg = 64.5;
  static const double defaultTargetWeightKg = 58.0;

  static const double _cmPerInch = 2.54;
  static const double _lbsPerKg = 2.2046226218;

  static const List<DietaryOption> dietaryOptions = <DietaryOption>[
    DietaryOption(id: 'balanced', label: 'Balanced / No Restrictions'),
    DietaryOption(id: 'vegetarian', label: 'Vegetarian'),
    DietaryOption(id: 'vegan', label: 'Vegan'),
    DietaryOption(id: 'pescatarian', label: 'Pescatarian'),
    DietaryOption(id: 'keto', label: 'Keto'),
    DietaryOption(id: 'halal', label: 'Halal'),
  ];

  static const List<AllergyOption> defaultAllergies = <AllergyOption>[
    AllergyOption(
      id: 'gluten',
      label: 'Gluten-Free',
      icon: Icons.grain_rounded,
    ),
    AllergyOption(
      id: 'dairy',
      label: 'Dairy-Free',
      icon: Icons.local_cafe_outlined,
    ),
    AllergyOption(
      id: 'nut',
      label: 'Nut Allergy',
      icon: Icons.spa_outlined,
    ),
    AllergyOption(
      id: 'shellfish',
      label: 'Shellfish',
      icon: Icons.set_meal_outlined,
    ),
  ];

  static const List<MealCadenceOption> mealCadences = <MealCadenceOption>[
    MealCadenceOption(
      id: '2m',
      title: '2 Meals (IF)',
      subtitle: 'Intermittent fasting rhythm',
    ),
    MealCadenceOption(
      id: '3m1s',
      title: '3 Meals + 1 Snack',
      subtitle: 'Optimal blood sugar control',
    ),
    MealCadenceOption(
      id: '3m',
      title: '3 Large Meals',
      subtitle: 'Classic breakfast, lunch, dinner',
    ),
    MealCadenceOption(
      id: '5m',
      title: '5-6 Grazing Meals',
      subtitle: 'Athlete high-protein cadence',
    ),
  ];

  static double cmToInches(double cm) => cm / _cmPerInch;

  static double inchesToCm(double inches) => inches * _cmPerInch;

  static double kgToLbs(double kg) => kg * _lbsPerKg;

  static double lbsToKg(double lbs) => lbs / _lbsPerKg;

  /// Formats total inches as feet and inches (e.g. `5'6"`).
  static String formatFeetInches(double totalInches) {
    final int rounded = totalInches.round().clamp(12, 120);
    final int feet = rounded ~/ 12;
    final int inches = rounded % 12;
    return "$feet'$inches\"";
  }

  /// Formats an integer with thousands commas (e.g. `1418` -> `1,418`).
  static String formatThousands(int value) {
    final String digits = value.abs().toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final int remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return value < 0 ? '-$buffer' : buffer.toString();
  }

  /// Calculates estimated Basal Metabolic Rate (kcal/day) using the
  /// Mifflin-St Jeor equation.
  static int calculateMifflinStJeorBmr({
    required double weightKg,
    required double heightCm,
    required int age,
    required BiologicalSex sex,
  }) {
    final int sexOffset = switch (sex) {
      BiologicalSex.male => 5,
      BiologicalSex.female => -161,
      BiologicalSex.other => -78,
    };
    final double raw =
        (10.0 * weightKg) + (6.25 * heightCm) - (5.0 * age) + sexOffset;
    return raw.round().clamp(800, 4500);
  }

  /// Computes a realistic pace indicator from the chosen goal and weight delta.
  static WeightPaceSummary computePaceSummary({
    required HealthGoalFocus goal,
    required double currentWeightKg,
    required double targetWeightKg,
    required MeasurementUnit unitSystem,
  }) {
    final double deltaKg = targetWeightKg - currentWeightKg;
    final String unitLabel = unitSystem == MeasurementUnit.metric ? 'kg' : 'lbs';

    String formatRate(double kgPerWeek) {
      final double displayRate = unitSystem == MeasurementUnit.metric
          ? kgPerWeek
          : kgToLbs(kgPerWeek);
      final String sign = displayRate > 0 ? '+' : '';
      return '$sign${displayRate.toStringAsFixed(1)} $unitLabel / week';
    }

    switch (goal) {
      case HealthGoalFocus.maintain:
        if (deltaKg.abs() <= 1.0) {
          return WeightPaceSummary(
            title: 'Maintenance Balance',
            rateLabel: '0.0 $unitLabel / week',
            subtitle: 'Sustains current weight & optimizes micronutrient intake',
          );
        }
        return WeightPaceSummary(
          title: 'Recomposition Focus',
          rateLabel: '0.0 $unitLabel / week',
          subtitle: 'Keeps calories steady around maintenance energy balance',
        );

      case HealthGoalFocus.lose:
        if (deltaKg >= 0) {
          return WeightPaceSummary(
            title: 'Target Above Current',
            rateLabel: 'Adjust target',
            subtitle: 'Set a target below current weight for fat loss',
            isWarning: true,
          );
        }
        final double lossMagnitude = deltaKg.abs();
        if (lossMagnitude <= 8.0) {
          return WeightPaceSummary(
            title: 'Gentle Pace',
            rateLabel: formatRate(-0.5),
            subtitle: 'Realistic, metabolic-sparing & healthy trajectory',
          );
        }
        return WeightPaceSummary(
          title: 'Steady Deficit',
          rateLabel: formatRate(-0.6),
          subtitle: 'Consistent fat loss while preserving lean muscle mass',
        );

      case HealthGoalFocus.gain:
        if (deltaKg <= 0) {
          return WeightPaceSummary(
            title: 'Target Below Current',
            rateLabel: 'Adjust target',
            subtitle: 'Set a target above current weight for muscle gain',
            isWarning: true,
          );
        }
        return WeightPaceSummary(
          title: 'Lean Surplus',
          rateLabel: formatRate(0.25),
          subtitle: 'Controlled hypertrophy pace minimizing excess fat gain',
        );
    }
  }
}
