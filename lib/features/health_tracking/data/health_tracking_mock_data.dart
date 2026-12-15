import 'package:flutter/foundation.dart';

@immutable
class FoodAlternative {
  const FoodAlternative({
    required this.title,
    required this.description,
    required this.imagePath,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.match,
    required this.calorieDifference,
    required this.proteinDifference,
    required this.carbsDifference,
    required this.fatDifference,
    required this.insight,
    this.badge,
    this.proteinDensity,
  });

  final String title;
  final String description;
  final String imagePath;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final int match;
  final int calorieDifference;
  final int proteinDifference;
  final int carbsDifference;
  final int fatDifference;
  final String insight;
  final String? badge;
  final int? proteinDensity;
}

/// Target meal currently being evaluated for healthier swap alternatives.
@immutable
class SwapTargetMeal {
  const SwapTargetMeal({
    required this.title,
    required this.subtitle,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    this.isFromTodayLog = false,
  });

  final String title;
  final String subtitle;
  final int calories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
  final bool isFromTodayLog;
}

@immutable
class WeightLogEntry {
  const WeightLogEntry({
    required this.id,
    required this.weight,
    required this.date,
    required this.context,
    this.changeLabel,
    this.isBaseline = false,
  });

  final String id;
  final double weight;
  final DateTime date;
  final String context;
  final String? changeLabel;
  final bool isBaseline;
}

abstract final class HealthTrackingMockData {
  static const List<FoodAlternative> foodAlternatives = <FoodAlternative>[
    FoodAlternative(
      title: 'Garlic Herb Grilled Salmon with Zucchini Noodles & Quinoa',
      description: 'Omega-3 • Anti-inflammatory',
      imagePath: 'assets/images/health_tracking/grilled_salmon.jpg',
      calories: 480,
      protein: 42,
      carbs: 22,
      fat: 18,
      match: 98,
      calorieDifference: -360,
      proteinDifference: 24,
      carbsDifference: -64,
      fatDifference: -30,
      insight: 'Saves 360 calories while delivering +24g lean protein for muscle preservation. Rich in brain-boosting, anti-inflammatory omega-3.',
      badge: 'Top Goal Fit',
      proteinDensity: 233,
    ),
    FoodAlternative(
      title:
          'Whole Wheat Spaghetti with Grilled Chicken Breast & Light Pomodoro',
      description: 'Complex grain carbs with ultra-lean poultry',
      imagePath: 'assets/images/health_tracking/chicken_spaghetti.jpg',
      calories: 520,
      protein: 44,
      carbs: 54,
      fat: 9,
      match: 91,
      calorieDifference: -320,
      proteinDifference: 26,
      carbsDifference: -32,
      fatDifference: -39,
      insight: 'Complex dietary fiber keeps you full for 4+ hours with 70% less dietary fat.',
      badge: 'High Fiber',
    ),
  ];

  static final List<WeightLogEntry> initialWeightEntries = <WeightLogEntry>[
    WeightLogEntry(
      id: 'oct-24',
      weight: 61.2,
      date: DateTime(2025, 10, 24),
      context: 'Fasted, Post workout',
      changeLabel: '-0.2 kg',
    ),
    WeightLogEntry(
      id: 'oct-21',
      weight: 61.4,
      date: DateTime(2025, 10, 21),
      context: 'Morning routine',
      changeLabel: '-0.4 kg',
    ),
    WeightLogEntry(
      id: 'oct-14',
      weight: 62.1,
      date: DateTime(2025, 10, 14),
      context: 'Weekly standard weigh-in',
      changeLabel: '-0.6 kg',
    ),
    WeightLogEntry(
      id: 'oct-07',
      weight: 63.2,
      date: DateTime(2025, 10, 7),
      context: 'Ketogenic phase 1',
      changeLabel: '-0.8 kg',
    ),
    WeightLogEntry(
      id: 'oct-01',
      weight: 64.5,
      date: DateTime(2025, 10, 1),
      context: 'SEHATI Initial Profile Setup',
      isBaseline: true,
    ),
  ];
}
