import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'food_analysis_mock_data.dart';

/// Alignment slot for floating AR detection tags inside the scanner reticle.
enum DetectionTagAlignment {
  topRight,
  topCenter,
  midLeft,
  bottomLeft,
  bottomCenter,
}

/// A single AI-detected component tag shown over the live scanner viewfinder.
class ScannerDetectionTag {
  const ScannerDetectionTag({
    required this.label,
    required this.details,
    required this.accentColor,
    required this.alignment,
    this.isPulsing = false,
  });

  final String label;
  final String details;
  final Color accentColor;
  final DetectionTagAlignment alignment;
  final bool isPulsing;
}

/// Represents a demo preset meal or scanned food target for Screen 10.
class ScannerPresetMeal {
  const ScannerPresetMeal({
    required this.id,
    required this.shortTitle,
    required this.subtitle,
    required this.imageAssetPath,
    required this.totalCalories,
    required this.detectionTags,
    required this.analysisResult,
  });

  final String id;
  final String shortTitle;
  final String subtitle;
  final String imageAssetPath;
  final int totalCalories;
  final List<ScannerDetectionTag> detectionTags;
  final FoodAnalysisResult analysisResult;
}

/// Barcode lookup item for the Barcode quick-scan dialog on Screen 10.
class BarcodeFoodPreset {
  const BarcodeFoodPreset({
    required this.barcode,
    required this.name,
    required this.subtitle,
    required this.analysisResult,
  });

  final String barcode;
  final String name;
  final String subtitle;
  final FoodAnalysisResult analysisResult;
}

/// Local mock data for Screen 10 (`food_scanner`).
abstract final class FoodScannerMockData {
  static const String salmonSaladImagePath =
      'assets/images/food_scanner/mediterranean_salmon_salad.jpg';

  static const List<ScannerPresetMeal> presetMeals = <ScannerPresetMeal>[
    ScannerPresetMeal(
      id: 'preset_chicken_bowl',
      shortTitle: 'Chicken Bowl',
      subtitle: '537 kcal · High Protein',
      imageAssetPath: FoodAnalysisMockData.wellnessBowlImagePath,
      totalCalories: 537,
      detectionTags: <ScannerDetectionTag>[
        ScannerDetectionTag(
          label: 'Grilled Chicken Breast',
          details: 'Est. 160g · 264 kcal',
          accentColor: AppColors.primary,
          alignment: DetectionTagAlignment.topRight,
          isPulsing: true,
        ),
        ScannerDetectionTag(
          label: 'Avocado Slices',
          details: 'Est. 55g · 88 kcal',
          accentColor: AppColors.secondary,
          alignment: DetectionTagAlignment.midLeft,
        ),
        ScannerDetectionTag(
          label: 'Steamed Broccoli & Quinoa',
          details: 'Est. 190g · 185 kcal',
          accentColor: AppColors.accentAI,
          alignment: DetectionTagAlignment.bottomCenter,
        ),
      ],
      analysisResult: FoodAnalysisMockData.defaultAnalysisResult,
    ),
    ScannerPresetMeal(
      id: 'preset_salmon_salad',
      shortTitle: 'Salmon Salad',
      subtitle: '482 kcal · Omega 3',
      imageAssetPath: salmonSaladImagePath,
      totalCalories: 482,
      detectionTags: <ScannerDetectionTag>[
        ScannerDetectionTag(
          label: 'Wild Salmon Fillet',
          details: 'Est. 180g · 370 kcal',
          accentColor: AppColors.primary,
          alignment: DetectionTagAlignment.topCenter,
          isPulsing: true,
        ),
        ScannerDetectionTag(
          label: 'Greek Salad & Olives',
          details: 'Est. 140g · 112 kcal',
          accentColor: AppColors.secondary,
          alignment: DetectionTagAlignment.bottomLeft,
        ),
      ],
      analysisResult: FoodAnalysisMockData.salmonSaladAnalysisResult,
    ),
  ];

  static const List<BarcodeFoodPreset> barcodePresets = <BarcodeFoodPreset>[
    BarcodeFoodPreset(
      barcode: '6221039004128',
      name: 'Greek Yogurt High Protein Bowl',
      subtitle: '170g · 145 kcal · 18g Protein',
      analysisResult: FoodAnalysisMockData.greekYogurtBarcodeResult,
    ),
    BarcodeFoodPreset(
      barcode: '8901491101837',
      name: 'Roasted Almond & Oat Protein Bar',
      subtitle: '60g · 220 kcal · 20g Protein',
      analysisResult: FoodAnalysisMockData.proteinBarBarcodeResult,
    ),
  ];
}
