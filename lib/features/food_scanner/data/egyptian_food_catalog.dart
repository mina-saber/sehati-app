import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import 'food_analysis_mock_data.dart';

/// Nutrition entry for one of the 24 Egyptian food classes predicted by
/// `assets/models/food_model.onnx`. Mirrors `public.meals` (`model_label`).
@immutable
class EgyptianFoodEntry {
  const EgyptianFoodEntry({
    required this.modelLabel,
    required this.titleEn,
    required this.titleAr,
    required this.slotType,
    required this.servingGrams,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
  });

  final String modelLabel;
  final String titleEn;
  final String titleAr;
  final String slotType;
  final int servingGrams;
  final int calories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
}

/// Offline fallback catalog & helper builders matching the 24-class
/// `public.meals` migration (`20261215_seed_egyptian_food_model_meals.sql`).
abstract final class EgyptianFoodCatalog {
  static const Map<String, EgyptianFoodEntry> entries =
      <String, EgyptianFoodEntry>{
    'bamia': EgyptianFoodEntry(
      modelLabel: 'bamia',
      titleEn: 'Okra Stew (Bamia)',
      titleAr: 'بامية باللحمة',
      slotType: 'lunch',
      servingGrams: 300,
      calories: 340,
      proteinGrams: 18,
      carbsGrams: 28,
      fatGrams: 16,
    ),
    'basbousa': EgyptianFoodEntry(
      modelLabel: 'basbousa',
      titleEn: 'Basbousa',
      titleAr: 'بسبوسة',
      slotType: 'snack',
      servingGrams: 120,
      calories: 410,
      proteinGrams: 5,
      carbsGrams: 62,
      fatGrams: 16,
    ),
    'fatta': EgyptianFoodEntry(
      modelLabel: 'fatta',
      titleEn: 'Egyptian Fatta',
      titleAr: 'فتة مصرية',
      slotType: 'lunch',
      servingGrams: 380,
      calories: 640,
      proteinGrams: 28,
      carbsGrams: 68,
      fatGrams: 27,
    ),
    'feteer_meshaltet': EgyptianFoodEntry(
      modelLabel: 'feteer_meshaltet',
      titleEn: 'Feteer Meshaltet',
      titleAr: 'فطير مشلتت',
      slotType: 'breakfast',
      servingGrams: 180,
      calories: 590,
      proteinGrams: 11,
      carbsGrams: 64,
      fatGrams: 32,
    ),
    'ful_medames': EgyptianFoodEntry(
      modelLabel: 'ful_medames',
      titleEn: 'Ful Medames',
      titleAr: 'فول مدمس',
      slotType: 'breakfast',
      servingGrams: 250,
      calories: 280,
      proteinGrams: 15,
      carbsGrams: 38,
      fatGrams: 7,
    ),
    'hamam_mahshi': EgyptianFoodEntry(
      modelLabel: 'hamam_mahshi',
      titleEn: 'Stuffed Pigeon (Hamam Mahshi)',
      titleAr: 'حمام محشي',
      slotType: 'dinner',
      servingGrams: 300,
      calories: 560,
      proteinGrams: 34,
      carbsGrams: 45,
      fatGrams: 26,
    ),
    'hawawshi': EgyptianFoodEntry(
      modelLabel: 'hawawshi',
      titleEn: 'Hawawshi',
      titleAr: 'حواوشي',
      slotType: 'lunch',
      servingGrams: 240,
      calories: 520,
      proteinGrams: 24,
      carbsGrams: 46,
      fatGrams: 26,
    ),
    'hommos_el_sham': EgyptianFoodEntry(
      modelLabel: 'hommos_el_sham',
      titleEn: 'Hommos El Sham',
      titleAr: 'حمص الشام',
      slotType: 'snack',
      servingGrams: 250,
      calories: 210,
      proteinGrams: 11,
      carbsGrams: 34,
      fatGrams: 3,
    ),
    'kebda_eskandarani': EgyptianFoodEntry(
      modelLabel: 'kebda_eskandarani',
      titleEn: 'Alexandrian Liver (Kebda Eskandarani)',
      titleAr: 'كبدة إسكندراني',
      slotType: 'dinner',
      servingGrams: 200,
      calories: 390,
      proteinGrams: 31,
      carbsGrams: 14,
      fatGrams: 23,
    ),
    'kofta': EgyptianFoodEntry(
      modelLabel: 'kofta',
      titleEn: 'Grilled Kofta',
      titleAr: 'كفتة مشوية',
      slotType: 'dinner',
      servingGrams: 200,
      calories: 440,
      proteinGrams: 32,
      carbsGrams: 6,
      fatGrams: 31,
    ),
    'koshari': EgyptianFoodEntry(
      modelLabel: 'koshari',
      titleEn: 'Egyptian Koshari',
      titleAr: 'كشري مصري',
      slotType: 'lunch',
      servingGrams: 400,
      calories: 610,
      proteinGrams: 18,
      carbsGrams: 102,
      fatGrams: 14,
    ),
    'macaroni_bechamel': EgyptianFoodEntry(
      modelLabel: 'macaroni_bechamel',
      titleEn: 'Macaroni Bechamel',
      titleAr: 'مكرونة بالبشاميل',
      slotType: 'lunch',
      servingGrams: 350,
      calories: 620,
      proteinGrams: 26,
      carbsGrams: 62,
      fatGrams: 29,
    ),
    'mahshi_koromb': EgyptianFoodEntry(
      modelLabel: 'mahshi_koromb',
      titleEn: 'Stuffed Cabbage (Mahshi Koromb)',
      titleAr: 'محشي كرنب',
      slotType: 'lunch',
      servingGrams: 320,
      calories: 430,
      proteinGrams: 10,
      carbsGrams: 68,
      fatGrams: 13,
    ),
    'molokhia': EgyptianFoodEntry(
      modelLabel: 'molokhia',
      titleEn: 'Molokhia',
      titleAr: 'ملوخية',
      slotType: 'lunch',
      servingGrams: 280,
      calories: 240,
      proteinGrams: 12,
      carbsGrams: 14,
      fatGrams: 15,
    ),
    'moussaka': EgyptianFoodEntry(
      modelLabel: 'moussaka',
      titleEn: 'Egyptian Moussaka',
      titleAr: 'مسقعة',
      slotType: 'lunch',
      servingGrams: 300,
      calories: 360,
      proteinGrams: 11,
      carbsGrams: 26,
      fatGrams: 23,
    ),
    'qatayef': EgyptianFoodEntry(
      modelLabel: 'qatayef',
      titleEn: 'Qatayef',
      titleAr: 'قطايف',
      slotType: 'snack',
      servingGrams: 130,
      calories: 380,
      proteinGrams: 7,
      carbsGrams: 56,
      fatGrams: 14,
    ),
    'renga': EgyptianFoodEntry(
      modelLabel: 'renga',
      titleEn: 'Smoked Herring (Renga)',
      titleAr: 'رنجة',
      slotType: 'lunch',
      servingGrams: 200,
      calories: 350,
      proteinGrams: 30,
      carbsGrams: 4,
      fatGrams: 24,
    ),
    'roz_be_laban': EgyptianFoodEntry(
      modelLabel: 'roz_be_laban',
      titleEn: 'Rice Pudding (Roz Be Laban)',
      titleAr: 'رز بلبن',
      slotType: 'snack',
      servingGrams: 200,
      calories: 290,
      proteinGrams: 7,
      carbsGrams: 48,
      fatGrams: 8,
    ),
    'samak_mashwi': EgyptianFoodEntry(
      modelLabel: 'samak_mashwi',
      titleEn: 'Grilled Fish (Samak Mashwi)',
      titleAr: 'سمك مشوي',
      slotType: 'dinner',
      servingGrams: 260,
      calories: 340,
      proteinGrams: 42,
      carbsGrams: 4,
      fatGrams: 17,
    ),
    'shakshuka': EgyptianFoodEntry(
      modelLabel: 'shakshuka',
      titleEn: 'Shakshuka',
      titleAr: 'شكشوكة',
      slotType: 'breakfast',
      servingGrams: 260,
      calories: 310,
      proteinGrams: 17,
      carbsGrams: 16,
      fatGrams: 20,
    ),
    'shorbet_ads': EgyptianFoodEntry(
      modelLabel: 'shorbet_ads',
      titleEn: 'Lentil Soup (Shorbet Ads)',
      titleAr: 'شوربة عدس',
      slotType: 'dinner',
      servingGrams: 300,
      calories: 260,
      proteinGrams: 14,
      carbsGrams: 38,
      fatGrams: 6,
    ),
    'taameya': EgyptianFoodEntry(
      modelLabel: 'taameya',
      titleEn: 'Egyptian Falafel (Taameya)',
      titleAr: 'طعمية',
      slotType: 'breakfast',
      servingGrams: 150,
      calories: 330,
      proteinGrams: 13,
      carbsGrams: 32,
      fatGrams: 17,
    ),
    'warak_enab': EgyptianFoodEntry(
      modelLabel: 'warak_enab',
      titleEn: 'Stuffed Grape Leaves (Warak Enab)',
      titleAr: 'ورق عنب',
      slotType: 'lunch',
      servingGrams: 280,
      calories: 410,
      proteinGrams: 8,
      carbsGrams: 62,
      fatGrams: 14,
    ),
    'zalabia': EgyptianFoodEntry(
      modelLabel: 'zalabia',
      titleEn: 'Zalabia',
      titleAr: 'زلابية',
      slotType: 'snack',
      servingGrams: 120,
      calories: 420,
      proteinGrams: 5,
      carbsGrams: 64,
      fatGrams: 16,
    ),
  };

  /// Looks up a local fallback entry by ONNX `modelLabel`.
  static EgyptianFoodEntry? byLabel(String label) => entries[label.trim()];

  /// Builds a complete [FoodAnalysisResult] from either a Supabase `public.meals`
  /// row or the local [entries] fallback table.
  static FoodAnalysisResult buildResult({
    required FoodAnalysisResult fallbackTemplate,
    required String modelLabel,
    required double confidence,
    required String modelVersion,
    Map<String, dynamic>? supabaseMealRow,
  }) {
    final EgyptianFoodEntry? local = byLabel(modelLabel);
    final bool isAr = AppLocaleController.isArabic;

    final String titleEn =
        (supabaseMealRow?['title'] as String?)?.trim().isNotEmpty == true
            ? (supabaseMealRow!['title'] as String).trim()
            : (local?.titleEn ?? _humanizeLabel(modelLabel));
    final String? titleAr =
        (supabaseMealRow?['title_ar'] as String?)?.trim().isNotEmpty == true
            ? (supabaseMealRow!['title_ar'] as String).trim()
            : local?.titleAr;
    final String displayTitle =
        (isAr && titleAr != null && titleAr.isNotEmpty) ? titleAr : titleEn;

    final String slotType =
        (supabaseMealRow?['slot_type'] as String?)?.trim().isNotEmpty == true
            ? (supabaseMealRow!['slot_type'] as String).trim().toLowerCase()
            : (local?.slotType ?? 'lunch');

    final int grams = _asInt(supabaseMealRow?['serving_grams']) ??
        local?.servingGrams ??
        fallbackTemplate.baseGrams;
    final int calories = _asInt(supabaseMealRow?['calories']) ??
        local?.calories ??
        fallbackTemplate.baseCalories;
    final int protein = _asInt(supabaseMealRow?['protein_g']) ??
        local?.proteinGrams ??
        fallbackTemplate.baseProteinGrams;
    final int carbs = _asInt(supabaseMealRow?['carbs_g']) ??
        local?.carbsGrams ??
        fallbackTemplate.baseCarbsGrams;
    final int fat = _asInt(supabaseMealRow?['fat_g']) ??
        local?.fatGrams ??
        fallbackTemplate.baseFatGrams;

    final int confidencePercent = (confidence * 100).round().clamp(1, 99);

    return fallbackTemplate.copyWith(
      mealTitle: displayTitle,
      mealCategory: _categoryBadge(slotType, isAr),
      mealTimeLabel: _mealTimeLabel(slotType),
      confidencePercent: confidencePercent,
      visionModelVersion: modelVersion,
      isUsdaLinked: true,
      baseGrams: grams,
      baseCalories: calories,
      baseProteinGrams: protein,
      baseCarbsGrams: carbs,
      baseFatGrams: fat,
      ingredients: _buildEstimatedIngredients(
        displayTitle: displayTitle,
        grams: grams,
        calories: calories,
        protein: protein,
        carbs: carbs,
        fat: fat,
        isAr: isAr,
      ),
    );
  }

  static List<DetectedIngredient> _buildEstimatedIngredients({
    required String displayTitle,
    required int grams,
    required int calories,
    required int protein,
    required int carbs,
    required int fat,
    required bool isAr,
  }) {
    final int mainGrams = (grams * 0.7).round().clamp(1, grams);
    final int sideGrams = (grams - mainGrams).clamp(0, grams);
    final int mainCals = (calories * 0.75).round();
    final int sideCals = (calories - mainCals).clamp(0, calories);

    return <DetectedIngredient>[
      DetectedIngredient(
        id: 'ing_primary',
        name: isAr ? '$displayTitle (الحصة الرئيسية)' : '$displayTitle (Main Portion)',
        grams: mainGrams,
        calories: mainCals,
        proteinGrams: (protein * 0.8).round(),
        carbsGrams: (carbs * 0.75).round(),
        fatGrams: (fat * 0.75).round(),
        icon: Icons.restaurant_rounded,
        iconColor: AppColors.primary,
        iconBackgroundColor: AppColors.primaryContainer,
      ),
      if (sideGrams > 0)
        DetectedIngredient(
          id: 'ing_garnish',
          name: isAr ? 'الصوص والإضافات الجانبية' : 'Sauce, Oils & Seasoning',
          grams: sideGrams,
          calories: sideCals,
          proteinGrams: (protein - (protein * 0.8).round()).clamp(0, protein),
          carbsGrams: (carbs - (carbs * 0.75).round()).clamp(0, carbs),
          fatGrams: (fat - (fat * 0.75).round()).clamp(0, fat),
          icon: Icons.soup_kitchen_outlined,
          iconColor: AppColors.secondary,
          iconBackgroundColor: AppColors.secondaryContainer,
        ),
    ];
  }

  static String _categoryBadge(String slotType, bool isAr) {
    return switch (slotType) {
      'breakfast' => isAr ? 'إفطار مصري متوازن' : 'BALANCED BREAKFAST',
      'snack' => isAr ? 'وجبة خفيفة / تحلية' : 'SNACK & TREAT',
      'dinner' => isAr ? 'عشاء غني بالبروتين' : 'SAVORY DINNER',
      _ => isAr ? 'غداء مصري متكامل' : 'EGYPTIAN LUNCH',
    };
  }

  static String _mealTimeLabel(String slotType) {
    return switch (slotType) {
      'breakfast' => 'Breakfast',
      'snack' => 'Snack',
      'dinner' => 'Dinner',
      _ => 'Lunch',
    };
  }

  static String _humanizeLabel(String label) {
    return label
        .split('_')
        .where((String w) => w.isNotEmpty)
        .map((String w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
