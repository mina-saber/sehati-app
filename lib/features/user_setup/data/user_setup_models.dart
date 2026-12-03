import 'package:flutter/material.dart';

/// Measurement unit system for biometric inputs.
enum MeasurementUnit { metric, imperial }

/// Biological sex options used by the Mifflin-St Jeor equation.
enum BiologicalSex {
  female('Female', Icons.female_rounded),
  male('Male', Icons.male_rounded),
  other('Other', Icons.transgender_rounded);

  const BiologicalSex(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Daily activity levels with their corresponding TDEE multipliers.
enum ActivityLevel {
  sedentary(
    id: 'sedentary',
    title: 'Sedentary',
    multiplier: 1.2,
    multiplierLabel: '1.2x',
    description: 'Desk job, little or no structured exercise',
    icon: Icons.airline_seat_recline_normal_rounded,
  ),
  light(
    id: 'light',
    title: 'Lightly Active',
    multiplier: 1.375,
    multiplierLabel: '1.375x',
    description: 'Light exercise or casual sports 1–3 days / week',
    icon: Icons.directions_walk_rounded,
  ),
  moderate(
    id: 'moderate',
    title: 'Moderately Active',
    multiplier: 1.55,
    multiplierLabel: '1.55x',
    description: 'Moderate exertion & training 3–5 days / week',
    icon: Icons.fitness_center_rounded,
  ),
  very(
    id: 'very',
    title: 'Very Active',
    multiplier: 1.725,
    multiplierLabel: '1.725x',
    description: 'Hard physical conditioning or athletic sports 6–7 days / week',
    icon: Icons.directions_run_rounded,
  );

  const ActivityLevel({
    required this.id,
    required this.title,
    required this.multiplier,
    required this.multiplierLabel,
    required this.description,
    required this.icon,
  });

  final String id;
  final String title;
  final double multiplier;
  final String multiplierLabel;
  final String description;
  final IconData icon;
}

/// Primary health goal options in Step 2.
enum HealthGoalFocus {
  lose(
    id: 'lose',
    title: 'Lose Weight',
    description: 'Safe, sustainable caloric deficit of 400–500 kcal/day',
    badgeLabel: 'Recommended Rate',
    badgeNote: 'Saves lean mass',
    icon: Icons.trending_down_rounded,
  ),
  maintain(
    id: 'maintain',
    title: 'Maintain Weight',
    description:
        'Maintain current energy balance and improve nutrition density',
    icon: Icons.balance_rounded,
  ),
  gain(
    id: 'gain',
    title: 'Gain Weight / Build Muscle',
    description: 'Calorie surplus with elevated protein targets for hypertrophy',
    icon: Icons.fitness_center_rounded,
  );

  const HealthGoalFocus({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.badgeLabel,
    this.badgeNote,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final String? badgeLabel;
  final String? badgeNote;
}

/// Dietary preference chip metadata.
class DietaryOption {
  const DietaryOption({required this.id, required this.label});

  final String id;
  final String label;
}

/// Food allergy or exclusion item.
class AllergyOption {
  const AllergyOption({
    required this.id,
    required this.label,
    required this.icon,
    this.isCustom = false,
  });

  final String id;
  final String label;
  final IconData icon;
  final bool isCustom;
}

/// Daily meal cadence item for the 2x2 selector grid.
class MealCadenceOption {
  const MealCadenceOption({
    required this.id,
    required this.title,
    required this.subtitle,
  });

  final String id;
  final String title;
  final String subtitle;
}

/// Dynamic weekly pace summary derived from current vs. target weight and goal.
class WeightPaceSummary {
  const WeightPaceSummary({
    required this.title,
    required this.rateLabel,
    required this.subtitle,
    this.isWarning = false,
  });

  final String title;
  final String rateLabel;
  final String subtitle;
  final bool isWarning;
}

/// Data collected on Screen 06 (`PersonalProfileSetupScreen`).
class UserProfileSetupData {
  const UserProfileSetupData({
    required this.unitSystem,
    required this.biologicalSex,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
    required this.estimatedBmr,
  });

  final MeasurementUnit unitSystem;
  final BiologicalSex biologicalSex;
  final int age;
  final double heightCm;
  final double weightKg;
  final ActivityLevel activityLevel;
  final int estimatedBmr;

  int get estimatedTdee => (estimatedBmr * activityLevel.multiplier).round();
}

/// Data collected on Screen 07 (`HealthAndGoalsSetupScreen`).
class HealthGoalsSetupData {
  const HealthGoalsSetupData({
    required this.goalFocus,
    required this.unitSystem,
    required this.currentWeightKg,
    required this.targetWeightKg,
    required this.dietaryPreferenceId,
    required this.selectedAllergies,
    required this.mealCadenceId,
    required this.paceSummary,
  });

  final HealthGoalFocus goalFocus;
  final MeasurementUnit unitSystem;
  final double currentWeightKg;
  final double targetWeightKg;
  final String dietaryPreferenceId;
  final List<String> selectedAllergies;
  final String mealCadenceId;
  final WeightPaceSummary paceSummary;
}
