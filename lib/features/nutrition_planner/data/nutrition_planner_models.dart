import 'package:flutter/foundation.dart';

/// Meal slot classification used in the daily meal planner.
enum MealSlotType {
  breakfast,
  lunch,
  snack,
  dinner,
}

/// Visual badge tone for meal tags and status pills.
enum MealBadgeTone {
  primary,
  secondary,
  neutral,
}

/// Detailed macronutrient progress entry for Screen 14 (Nutrition Details).
@immutable
class MacroDetail {
  const MacroDetail({
    required this.id,
    required this.name,
    required this.currentGrams,
    required this.targetGrams,
    required this.helperText,
    required this.topSources,
  });

  final String id;
  final String name;
  final int currentGrams;
  final int targetGrams;
  final String helperText;
  final List<String> topSources;

  int get remainingGrams =>
      (targetGrams - currentGrams).clamp(0, targetGrams);

  double get ratio =>
      targetGrams <= 0 ? 0.0 : (currentGrams / targetGrams).clamp(0.0, 1.0);

  int get percentage => (ratio * 100).round();
}

/// Secondary micronutrient row item for Screen 14.
@immutable
class MicronutrientItem {
  const MicronutrientItem({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.currentLabel,
    required this.targetLabel,
    required this.isPositiveStatus,
  });

  final String id;
  final String name;
  final String subtitle;
  final String currentLabel;
  final String targetLabel;
  final bool isPositiveStatus;
}

/// Recommended meal banner preview displayed on Screen 14.
@immutable
class RecommendedMealPreview {
  const RecommendedMealPreview({
    required this.badgeLabel,
    required this.title,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.imagePath,
    required this.prepTime,
    required this.ingredients,
  });

  final String badgeLabel;
  final String title;
  final int calories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
  final String imagePath;
  final String prepTime;
  final List<String> ingredients;
}

/// Full daily nutrition breakdown displayed in Day View on Screen 14.
@immutable
class NutritionDaySummary {
  const NutritionDaySummary({
    required this.id,
    required this.dateLabel,
    required this.shortPickerLabel,
    required this.consumedCalories,
    required this.targetCalories,
    required this.paceStatus,
    required this.macros,
    required this.bioInsightTitle,
    required this.bioInsightBadge,
    required this.bioInsightMessage,
    required this.micronutrients,
    required this.waterLiters,
    required this.waterTargetLiters,
    required this.recommendedDinner,
  });

  final String id;
  final String dateLabel;
  final String shortPickerLabel;
  final int consumedCalories;
  final int targetCalories;
  final String paceStatus;
  final List<MacroDetail> macros;
  final String bioInsightTitle;
  final String bioInsightBadge;
  final String bioInsightMessage;
  final List<MicronutrientItem> micronutrients;
  final double waterLiters;
  final double waterTargetLiters;
  final RecommendedMealPreview recommendedDinner;

  int get remainingCalories =>
      (targetCalories - consumedCalories).clamp(0, targetCalories);

  double get calorieRatio => targetCalories <= 0
      ? 0.0
      : (consumedCalories / targetCalories).clamp(0.0, 1.0);

  int get caloriePercentage => (calorieRatio * 100).round();

  NutritionDaySummary copyWith({
    double? waterLiters,
  }) {
    return NutritionDaySummary(
      id: id,
      dateLabel: dateLabel,
      shortPickerLabel: shortPickerLabel,
      consumedCalories: consumedCalories,
      targetCalories: targetCalories,
      paceStatus: paceStatus,
      macros: macros,
      bioInsightTitle: bioInsightTitle,
      bioInsightBadge: bioInsightBadge,
      bioInsightMessage: bioInsightMessage,
      micronutrients: micronutrients,
      waterLiters: waterLiters ?? this.waterLiters,
      waterTargetLiters: waterTargetLiters,
      recommendedDinner: recommendedDinner,
    );
  }
}

/// Single day data point used in the Weekly Trend view on Screen 14.
@immutable
class WeeklyNutritionDayPoint {
  const WeeklyNutritionDayPoint({
    required this.dayLabel,
    required this.calories,
    required this.targetCalories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.waterLiters,
  });

  final String dayLabel;
  final int calories;
  final int targetCalories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
  final double waterLiters;
}

/// Individual planned meal card item for Screen 15 (Meal Planner).
@immutable
class PlannedMeal {
  const PlannedMeal({
    required this.id,
    required this.slotType,
    required this.slotLabel,
    required this.timeLabel,
    required this.title,
    required this.ingredientsSummary,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.badgeLabel,
    required this.badgeTone,
    required this.imagePath,
    required this.prepTime,
    required this.detailedIngredients,
    this.isAddedToDiary = false,
    this.mealId,
  });

  final String id;
  final int? mealId;
  final MealSlotType slotType;
  final String slotLabel;
  final String timeLabel;
  final String title;
  final String ingredientsSummary;
  final int calories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
  final String badgeLabel;
  final MealBadgeTone badgeTone;
  final String imagePath;
  final String prepTime;
  final List<String> detailedIngredients;
  final bool isAddedToDiary;

  PlannedMeal copyWith({
    String? id,
    MealSlotType? slotType,
    String? slotLabel,
    String? timeLabel,
    String? title,
    String? ingredientsSummary,
    int? calories,
    int? proteinGrams,
    int? carbsGrams,
    int? fatGrams,
    String? badgeLabel,
    MealBadgeTone? badgeTone,
    String? imagePath,
    String? prepTime,
    List<String>? detailedIngredients,
    bool? isAddedToDiary,
    int? mealId,
  }) {
    return PlannedMeal(
      id: id ?? this.id,
      mealId: mealId ?? this.mealId,
      slotType: slotType ?? this.slotType,
      slotLabel: slotLabel ?? this.slotLabel,
      timeLabel: timeLabel ?? this.timeLabel,
      title: title ?? this.title,
      ingredientsSummary: ingredientsSummary ?? this.ingredientsSummary,
      calories: calories ?? this.calories,
      proteinGrams: proteinGrams ?? this.proteinGrams,
      carbsGrams: carbsGrams ?? this.carbsGrams,
      fatGrams: fatGrams ?? this.fatGrams,
      badgeLabel: badgeLabel ?? this.badgeLabel,
      badgeTone: badgeTone ?? this.badgeTone,
      imagePath: imagePath ?? this.imagePath,
      prepTime: prepTime ?? this.prepTime,
      detailedIngredients: detailedIngredients ?? this.detailedIngredients,
      isAddedToDiary: isAddedToDiary ?? this.isAddedToDiary,
    );
  }
}

/// Complete day entry for the horizontal day strip on Screen 15.
@immutable
class MealPlanDay {
  const MealPlanDay({
    required this.id,
    required this.dayShort,
    required this.dayNumber,
    required this.weekDayMeta,
    required this.planTitle,
    required this.targetCalories,
    required this.carbsPercent,
    required this.proteinPercent,
    required this.fatPercent,
    required this.targetCarbsGrams,
    required this.targetProteinGrams,
    required this.targetFatGrams,
    required this.meals,
  });

  final String id;
  final String dayShort;
  final String dayNumber;
  final String weekDayMeta;
  final String planTitle;
  final int targetCalories;
  final int carbsPercent;
  final int proteinPercent;
  final int fatPercent;
  final int targetCarbsGrams;
  final int targetProteinGrams;
  final int targetFatGrams;
  final List<PlannedMeal> meals;

  int get plannedCalories =>
      meals.fold<int>(0, (int sum, PlannedMeal meal) => sum + meal.calories);

  int get matchPercentage {
    if (targetCalories <= 0) return 0;
    final int diff = (targetCalories - plannedCalories).abs();
    final double ratio = 1.0 - (diff / targetCalories);
    return (ratio * 100).round().clamp(0, 100);
  }

  String get marginLabel {
    final int diff = targetCalories - plannedCalories;
    if (diff == 0) return 'Exact calorie target match';
    if (diff > 0) return '$diff kcal deficit margin';
    return '${diff.abs()} kcal above target';
  }

  MealPlanDay copyWith({
    String? planTitle,
    int? targetCalories,
    int? carbsPercent,
    int? proteinPercent,
    int? fatPercent,
    int? targetCarbsGrams,
    int? targetProteinGrams,
    int? targetFatGrams,
    List<PlannedMeal>? meals,
  }) {
    return MealPlanDay(
      id: id,
      dayShort: dayShort,
      dayNumber: dayNumber,
      weekDayMeta: weekDayMeta,
      planTitle: planTitle ?? this.planTitle,
      targetCalories: targetCalories ?? this.targetCalories,
      carbsPercent: carbsPercent ?? this.carbsPercent,
      proteinPercent: proteinPercent ?? this.proteinPercent,
      fatPercent: fatPercent ?? this.fatPercent,
      targetCarbsGrams: targetCarbsGrams ?? this.targetCarbsGrams,
      targetProteinGrams: targetProteinGrams ?? this.targetProteinGrams,
      targetFatGrams: targetFatGrams ?? this.targetFatGrams,
      meals: meals ?? this.meals,
    );
  }
}

/// Dietary style preset used in the Regenerate Plan modal sheet on Screen 15.
@immutable
class DietaryPlanPreset {
  const DietaryPlanPreset({
    required this.id,
    required this.label,
    required this.description,
    required this.carbsPercent,
    required this.proteinPercent,
    required this.fatPercent,
  });

  final String id;
  final String label;
  final String description;
  final int carbsPercent;
  final int proteinPercent;
  final int fatPercent;
}
