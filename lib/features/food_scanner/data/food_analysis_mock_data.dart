import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Represents a single food ingredient detected by the AI food scanner.
class DetectedIngredient {
  const DetectedIngredient({
    required this.id,
    required this.name,
    required this.grams,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.icon,
    required this.iconColor,
    required this.iconBackgroundColor,
  });

  final String id;
  final String name;
  final int grams;
  final int calories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
  final IconData icon;
  final Color iconColor;
  final Color iconBackgroundColor;

  /// Returns a scaled copy of this ingredient for a given serving [multiplier].
  DetectedIngredient scaled(double multiplier) {
    return DetectedIngredient(
      id: id,
      name: name,
      grams: (grams * multiplier).round(),
      calories: (calories * multiplier).round(),
      proteinGrams: (proteinGrams * multiplier).round(),
      carbsGrams: (carbsGrams * multiplier).round(),
      fatGrams: (fatGrams * multiplier).round(),
      icon: icon,
      iconColor: iconColor,
      iconBackgroundColor: iconBackgroundColor,
    );
  }

  /// Returns a copy with updated gram weight, scaling nutrition proportionally.
  DetectedIngredient withUpdatedGrams(int newGrams) {
    final int safeGrams = newGrams.clamp(5, 2000);
    if (grams <= 0) {
      return copyWith(grams: safeGrams);
    }
    final double ratio = safeGrams / grams;
    return copyWith(
      grams: safeGrams,
      calories: (calories * ratio).round(),
      proteinGrams: (proteinGrams * ratio).round(),
      carbsGrams: (carbsGrams * ratio).round(),
      fatGrams: (fatGrams * ratio).round(),
    );
  }

  DetectedIngredient copyWith({
    String? id,
    String? name,
    int? grams,
    int? calories,
    int? proteinGrams,
    int? carbsGrams,
    int? fatGrams,
    IconData? icon,
    Color? iconColor,
    Color? iconBackgroundColor,
  }) {
    return DetectedIngredient(
      id: id ?? this.id,
      name: name ?? this.name,
      grams: grams ?? this.grams,
      calories: calories ?? this.calories,
      proteinGrams: proteinGrams ?? this.proteinGrams,
      carbsGrams: carbsGrams ?? this.carbsGrams,
      fatGrams: fatGrams ?? this.fatGrams,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      iconBackgroundColor: iconBackgroundColor ?? this.iconBackgroundColor,
    );
  }
}

/// Complete nutritional analysis payload produced by the food scanner.
class FoodAnalysisResult {
  const FoodAnalysisResult({
    required this.mealTitle,
    required this.mealCategory,
    required this.mealTimeLabel,
    required this.confidencePercent,
    required this.visionModelVersion,
    required this.isUsdaLinked,
    required this.imageAssetPath,
    required this.baseGrams,
    required this.baseCalories,
    required this.baseProteinGrams,
    required this.baseCarbsGrams,
    required this.baseFatGrams,
    required this.dailyCalorieGoal,
    required this.ingredients,
    this.scanSessionId,
    this.capturedImageBytes,
    this.uploadedImageUrl,
  });

  final String mealTitle;
  final String mealCategory;
  final String mealTimeLabel;
  final int confidencePercent;
  final String visionModelVersion;
  final bool isUsdaLinked;
  final String imageAssetPath;
  final int baseGrams;
  final int baseCalories;
  final int baseProteinGrams;
  final int baseCarbsGrams;
  final int baseFatGrams;
  final int dailyCalorieGoal;
  final List<DetectedIngredient> ingredients;
  final int? scanSessionId;
  final Uint8List? capturedImageBytes;
  final String? uploadedImageUrl;

  FoodAnalysisResult copyWith({
    String? mealTitle,
    String? mealCategory,
    String? mealTimeLabel,
    int? confidencePercent,
    String? visionModelVersion,
    bool? isUsdaLinked,
    String? imageAssetPath,
    int? baseGrams,
    int? baseCalories,
    int? baseProteinGrams,
    int? baseCarbsGrams,
    int? baseFatGrams,
    int? dailyCalorieGoal,
    List<DetectedIngredient>? ingredients,
    int? scanSessionId,
    Uint8List? capturedImageBytes,
    String? uploadedImageUrl,
  }) {
    return FoodAnalysisResult(
      mealTitle: mealTitle ?? this.mealTitle,
      mealCategory: mealCategory ?? this.mealCategory,
      mealTimeLabel: mealTimeLabel ?? this.mealTimeLabel,
      confidencePercent: confidencePercent ?? this.confidencePercent,
      visionModelVersion: visionModelVersion ?? this.visionModelVersion,
      isUsdaLinked: isUsdaLinked ?? this.isUsdaLinked,
      imageAssetPath: imageAssetPath ?? this.imageAssetPath,
      baseGrams: baseGrams ?? this.baseGrams,
      baseCalories: baseCalories ?? this.baseCalories,
      baseProteinGrams: baseProteinGrams ?? this.baseProteinGrams,
      baseCarbsGrams: baseCarbsGrams ?? this.baseCarbsGrams,
      baseFatGrams: baseFatGrams ?? this.baseFatGrams,
      dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
      ingredients: ingredients ?? this.ingredients,
      scanSessionId: scanSessionId ?? this.scanSessionId,
      capturedImageBytes: capturedImageBytes ?? this.capturedImageBytes,
      uploadedImageUrl: uploadedImageUrl ?? this.uploadedImageUrl,
    );
  }
}

/// Local mock data for Screen 11 (`food_analysis_result`).
abstract final class FoodAnalysisMockData {
  static const String wellnessBowlImagePath =
      'assets/images/food_scanner/grilled_chicken_quinoa_bowl.jpg';

  static const String salmonSaladImagePath =
      'assets/images/food_scanner/mediterranean_salmon_salad.jpg';

  static const FoodAnalysisResult defaultAnalysisResult = FoodAnalysisResult(
    mealTitle: 'Grilled Chicken & Quinoa Wellness Bowl',
    mealCategory: 'BALANCED LUNCH',
    mealTimeLabel: 'Lunch',
    confidencePercent: 96,
    visionModelVersion: 'Smart Vision v2.4',
    isUsdaLinked: true,
    imageAssetPath: wellnessBowlImagePath,
    baseGrams: 380,
    baseCalories: 520,
    baseProteinGrams: 44,
    baseCarbsGrams: 48,
    baseFatGrams: 16,
    dailyCalorieGoal: 1750,
    ingredients: <DetectedIngredient>[
      DetectedIngredient(
        id: 'ing_chicken',
        name: 'Grilled Chicken Breast',
        grams: 150,
        calories: 248,
        proteinGrams: 42,
        carbsGrams: 0,
        fatGrams: 5,
        icon: Icons.lunch_dining_outlined,
        iconColor: AppColors.secondary,
        iconBackgroundColor: AppColors.secondaryContainer,
      ),
      DetectedIngredient(
        id: 'ing_quinoa',
        name: 'Cooked Quinoa',
        grams: 120,
        calories: 144,
        proteinGrams: 5,
        carbsGrams: 26,
        fatGrams: 2,
        icon: Icons.rice_bowl_outlined,
        iconColor: AppColors.accentAI,
        iconBackgroundColor: AppColors.accentAIContainer,
      ),
      DetectedIngredient(
        id: 'ing_broccoli',
        name: 'Steamed Broccoli',
        grams: 80,
        calories: 28,
        proteinGrams: 2,
        carbsGrams: 5,
        fatGrams: 0,
        icon: Icons.eco_outlined,
        iconColor: AppColors.primaryDark,
        iconBackgroundColor: AppColors.primaryContainer,
      ),
      DetectedIngredient(
        id: 'ing_sweet_potato',
        name: 'Roasted Sweet Potato',
        grams: 50,
        calories: 45,
        proteinGrams: 1,
        carbsGrams: 10,
        fatGrams: 0,
        icon: Icons.local_dining_outlined,
        iconColor: AppColors.secondary,
        iconBackgroundColor: Color(0xFFD9F9F4),
      ),
      DetectedIngredient(
        id: 'ing_avocado',
        name: 'Fresh Avocado',
        grams: 30,
        calories: 48,
        proteinGrams: 1,
        carbsGrams: 2,
        fatGrams: 4,
        icon: Icons.spa_outlined,
        iconColor: AppColors.primary,
        iconBackgroundColor: Color(0xFFDCFCE7),
      ),
    ],
  );

  static const FoodAnalysisResult salmonSaladAnalysisResult = FoodAnalysisResult(
    mealTitle: 'Mediterranean Wild Salmon Salad',
    mealCategory: 'OMEGA-3 POWER BOWL',
    mealTimeLabel: 'Lunch',
    confidencePercent: 95,
    visionModelVersion: 'Smart Vision v2.4',
    isUsdaLinked: true,
    imageAssetPath: salmonSaladImagePath,
    baseGrams: 320,
    baseCalories: 482,
    baseProteinGrams: 39,
    baseCarbsGrams: 16,
    baseFatGrams: 28,
    dailyCalorieGoal: 1750,
    ingredients: <DetectedIngredient>[
      DetectedIngredient(
        id: 'ing_salmon',
        name: 'Wild Salmon Fillet',
        grams: 180,
        calories: 370,
        proteinGrams: 36,
        carbsGrams: 0,
        fatGrams: 24,
        icon: Icons.set_meal_outlined,
        iconColor: AppColors.secondary,
        iconBackgroundColor: AppColors.secondaryContainer,
      ),
      DetectedIngredient(
        id: 'ing_greek_salad',
        name: 'Mixed Greens & Cherry Tomatoes',
        grams: 105,
        calories: 46,
        proteinGrams: 2,
        carbsGrams: 9,
        fatGrams: 0,
        icon: Icons.eco_outlined,
        iconColor: AppColors.primaryDark,
        iconBackgroundColor: AppColors.primaryContainer,
      ),
      DetectedIngredient(
        id: 'ing_olives_feta',
        name: 'Kalamata Olives & Feta',
        grams: 35,
        calories: 66,
        proteinGrams: 1,
        carbsGrams: 7,
        fatGrams: 4,
        icon: Icons.spa_outlined,
        iconColor: AppColors.accentAI,
        iconBackgroundColor: AppColors.accentAIContainer,
      ),
    ],
  );

  static const FoodAnalysisResult greekYogurtBarcodeResult = FoodAnalysisResult(
    mealTitle: 'Greek Yogurt High Protein Bowl',
    mealCategory: 'BARCODE VERIFIED SNACK',
    mealTimeLabel: 'Snack',
    confidencePercent: 99,
    visionModelVersion: 'Barcode Lookup',
    isUsdaLinked: true,
    imageAssetPath: wellnessBowlImagePath,
    baseGrams: 170,
    baseCalories: 145,
    baseProteinGrams: 18,
    baseCarbsGrams: 11,
    baseFatGrams: 3,
    dailyCalorieGoal: 1750,
    ingredients: <DetectedIngredient>[
      DetectedIngredient(
        id: 'ing_yogurt',
        name: 'Strained Greek Yogurt (2%)',
        grams: 170,
        calories: 145,
        proteinGrams: 18,
        carbsGrams: 11,
        fatGrams: 3,
        icon: Icons.breakfast_dining_outlined,
        iconColor: AppColors.accentAI,
        iconBackgroundColor: AppColors.accentAIContainer,
      ),
    ],
  );

  static const FoodAnalysisResult proteinBarBarcodeResult = FoodAnalysisResult(
    mealTitle: 'Roasted Almond & Oat Protein Bar',
    mealCategory: 'BARCODE VERIFIED SNACK',
    mealTimeLabel: 'Snack',
    confidencePercent: 99,
    visionModelVersion: 'Barcode Lookup',
    isUsdaLinked: true,
    imageAssetPath: wellnessBowlImagePath,
    baseGrams: 60,
    baseCalories: 220,
    baseProteinGrams: 20,
    baseCarbsGrams: 19,
    baseFatGrams: 7,
    dailyCalorieGoal: 1750,
    ingredients: <DetectedIngredient>[
      DetectedIngredient(
        id: 'ing_protein_bar',
        name: 'Almond Oat Protein Bar',
        grams: 60,
        calories: 220,
        proteinGrams: 20,
        carbsGrams: 19,
        fatGrams: 7,
        icon: Icons.bakery_dining_outlined,
        iconColor: AppColors.primary,
        iconBackgroundColor: AppColors.primaryContainer,
      ),
    ],
  );

  /// Quick add-ons offered in the ingredient adjuster sheet.
  static const List<DetectedIngredient> suggestedAddOns = <DetectedIngredient>[
    DetectedIngredient(
      id: 'addon_olive_oil',
      name: 'Extra Virgin Olive Oil',
      grams: 10,
      calories: 88,
      proteinGrams: 0,
      carbsGrams: 0,
      fatGrams: 10,
      icon: Icons.water_drop_outlined,
      iconColor: AppColors.primary,
      iconBackgroundColor: AppColors.primaryContainer,
    ),
    DetectedIngredient(
      id: 'addon_feta',
      name: 'Crumbled Feta Cheese',
      grams: 25,
      calories: 66,
      proteinGrams: 4,
      carbsGrams: 1,
      fatGrams: 5,
      icon: Icons.bakery_dining_outlined,
      iconColor: AppColors.accentAI,
      iconBackgroundColor: AppColors.accentAIContainer,
    ),
    DetectedIngredient(
      id: 'addon_sesame',
      name: 'Toasted Sesame Seeds',
      grams: 8,
      calories: 46,
      proteinGrams: 1,
      carbsGrams: 2,
      fatGrams: 4,
      icon: Icons.grain_outlined,
      iconColor: AppColors.secondary,
      iconBackgroundColor: AppColors.secondaryContainer,
    ),
  ];
}
