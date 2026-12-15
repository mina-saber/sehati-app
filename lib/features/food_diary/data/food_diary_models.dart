import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';

/// Meal slots supported in the Food Diary.
enum MealType {
  breakfast,
  lunch,
  snack,
  dinner,
}

/// Visual and semantic metadata for [MealType].
extension MealTypeX on MealType {
  String get label => switch (this) {
    MealType.breakfast => 'Breakfast',
    MealType.lunch => 'Lunch',
    MealType.snack => 'Afternoon Snack',
    MealType.dinner => 'Dinner',
  };

  String localizedLabel(BuildContext context) => switch (this) {
    MealType.breakfast => context.tr('Breakfast', 'الإفطار'),
    MealType.lunch => context.tr('Lunch', 'الغداء'),
    MealType.snack => context.tr('Afternoon Snack', 'وجبة خفيفة'),
    MealType.dinner => context.tr('Dinner', 'العشاء'),
  };

  String get shortLabel => switch (this) {
    MealType.breakfast => 'Breakfast',
    MealType.lunch => 'Lunch',
    MealType.snack => 'Snack',
    MealType.dinner => 'Dinner',
  };

  String localizedShortLabel(BuildContext context) => switch (this) {
    MealType.breakfast => context.tr('Breakfast', 'الإفطار'),
    MealType.lunch => context.tr('Lunch', 'الغداء'),
    MealType.snack => context.tr('Snack', 'سناك'),
    MealType.dinner => context.tr('Dinner', 'العشاء'),
  };

  IconData get icon => switch (this) {
    MealType.breakfast => Icons.wb_twilight_rounded,
    MealType.lunch => Icons.wb_sunny_rounded,
    MealType.snack => Icons.cookie_outlined,
    MealType.dinner => Icons.nights_stay_outlined,
  };

  Color get iconBackgroundColor => switch (this) {
    MealType.breakfast => AppColors.secondaryContainer,
    MealType.lunch => AppColors.accentAIContainer,
    MealType.snack => AppColors.primaryContainer,
    MealType.dinner => AppColors.surfaceVariant,
  };

  Color get iconForegroundColor => switch (this) {
    MealType.breakfast => AppColors.secondary,
    MealType.lunch => AppColors.accentAI,
    MealType.snack => AppColors.primaryDark,
    MealType.dinner => AppColors.textSecondary,
  };

  String get emptyStateHint => switch (this) {
    MealType.breakfast => 'Start your morning with balanced fuel',
    MealType.lunch => 'Add your midday meal',
    MealType.snack => 'Log a light snack to stay energized',
    MealType.dinner => 'Light balanced dinner recommended · Tap + to log',
  };

  String localizedEmptyStateHint(BuildContext context) => switch (this) {
    MealType.breakfast => context.tr(
      'Start your morning with balanced fuel',
      'ابدأ صباحك بوجبة متوازنة',
    ),
    MealType.lunch => context.tr('Add your midday meal', 'أضف وجبة منتصف اليوم'),
    MealType.snack => context.tr(
      'Log a light snack to stay energized',
      'سجّل وجبة خفيفة للحفاظ على نشاطك',
    ),
    MealType.dinner => context.tr(
      'Light balanced dinner recommended · Tap + to log',
      'يُفضّل عشاء خفيف ومتوازن · اضغط + للتسجيل',
    ),
  };
}

/// How a food item was added to the diary.
enum FoodEntrySource {
  search,
  barcode,
  custom,
  aiScan,
}

/// Input tab modes in [AddFoodManuallyScreen].
enum AddFoodInputMode {
  search,
  barcode,
  custom,
}

/// Quick macro filter chips in the Search tab.
enum FoodFilterChip {
  highProtein,
  lowCarb,
  recentFavorites,
  verifiedOnly,
}

extension FoodFilterChipX on FoodFilterChip {
  String get label => switch (this) {
    FoodFilterChip.highProtein => 'High Protein',
    FoodFilterChip.lowCarb => 'Low Carb',
    FoodFilterChip.recentFavorites => 'Recent Favorites',
    FoodFilterChip.verifiedOnly => 'Verified Only',
  };

  String localizedLabel(BuildContext context) => switch (this) {
    FoodFilterChip.highProtein => context.tr('High Protein', 'عالي البروتين'),
    FoodFilterChip.lowCarb => context.tr('Low Carb', 'قليل الكربوهيدرات'),
    FoodFilterChip.recentFavorites => context.tr('Recent Favorites', 'المفضلة الأخيرة'),
    FoodFilterChip.verifiedOnly => context.tr('Verified Only', 'موثّق فقط'),
  };
}

/// Highlighted macro column in a search result card.
enum MacroHighlight {
  none,
  protein,
  carbs,
  fat,
}

/// Catalog food item displayed in search and barcode lookup.
@immutable
class FoodCatalogItem {
  const FoodCatalogItem({
    required this.id,
    required this.name,
    required this.servingDescription,
    required this.servingGrams,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.emoji,
    this.imageAssetPath,
    this.isVerified = false,
    this.isHighProtein = false,
    this.isLowCarb = false,
    this.isFavorite = false,
    this.isShowcaseDefault = false,
    this.macroHighlight = MacroHighlight.none,
    this.fatLabelOverride,
    this.foodProductId,
    this.mealId,
  });

  final String id;
  final String name;
  final String servingDescription;
  final double servingGrams;
  final int calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatGrams;
  final String emoji;
  final String? imageAssetPath;
  final bool isVerified;
  final bool isHighProtein;
  final bool isLowCarb;
  final bool isFavorite;
  final bool isShowcaseDefault;
  final MacroHighlight macroHighlight;
  final String? fatLabelOverride;
  final int? foodProductId;
  final int? mealId;

  LoggedFoodEntry toLoggedEntry({
    required MealType mealType,
    double portionFactor = 1.0,
    FoodEntrySource source = FoodEntrySource.search,
  }) {
    return LoggedFoodEntry(
      id: '${id}_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      servingText: servingDescription,
      servingGrams: servingGrams,
      baseCalories: calories,
      baseProteinGrams: proteinGrams,
      baseCarbsGrams: carbsGrams,
      baseFatGrams: fatGrams,
      portionFactor: portionFactor,
      mealType: mealType,
      source: source,
      imageAssetPath: imageAssetPath,
      emoji: emoji,
      foodProductId: foodProductId,
      mealId: mealId,
    );
  }
}

/// Barcode scan product wrapper.
@immutable
class BarcodeProductItem {
  const BarcodeProductItem({
    required this.upc,
    required this.subtitle,
    required this.item,
  });

  final String upc;
  final String subtitle;
  final FoodCatalogItem item;
}

/// Summary of a user-submitted missing product awaiting or post admin review.
@immutable
class UserProductSubmissionSummary {
  const UserProductSubmissionSummary({
    required this.id,
    required this.productName,
    required this.status,
    required this.calories,
    required this.createdAt,
    this.barcode,
    this.brand,
    this.reviewNotes,
  });

  final String id;
  final String productName;
  final String status;
  final int calories;
  final DateTime createdAt;
  final String? barcode;
  final String? brand;
  final String? reviewNotes;
}

/// Food entry logged inside a specific meal slot for a given day.
@immutable
class LoggedFoodEntry {
  const LoggedFoodEntry({
    required this.id,
    required this.name,
    required this.servingText,
    required this.servingGrams,
    required this.baseCalories,
    required this.baseProteinGrams,
    required this.baseCarbsGrams,
    required this.baseFatGrams,
    required this.mealType,
    this.portionFactor = 1.0,
    this.source = FoodEntrySource.search,
    this.imageAssetPath,
    this.emoji = '🍽️',
    this.foodProductId,
    this.mealId,
  });

  final String id;
  final String name;
  final String servingText;
  final double servingGrams;
  final int baseCalories;
  final double baseProteinGrams;
  final double baseCarbsGrams;
  final double baseFatGrams;
  final double portionFactor;
  final MealType mealType;
  final FoodEntrySource source;
  final String? imageAssetPath;
  final String emoji;
  final int? foodProductId;
  final int? mealId;

  int get calories => (baseCalories * portionFactor).round();
  double get proteinGrams => baseProteinGrams * portionFactor;
  double get carbsGrams => baseCarbsGrams * portionFactor;
  double get fatGrams => baseFatGrams * portionFactor;
  int get scaledGrams => (servingGrams * portionFactor).round();

  String get displayServing {
    if ((portionFactor - 1.0).abs() < 0.01) {
      return servingText;
    }
    final String factorStr = portionFactor == portionFactor.roundToDouble()
        ? '${portionFactor.toInt()}x'
        : '${portionFactor}x';
    return '$factorStr ($scaledGrams g) · $servingText';
  }

  LoggedFoodEntry copyWith({
    String? id,
    String? name,
    String? servingText,
    double? servingGrams,
    int? baseCalories,
    double? baseProteinGrams,
    double? baseCarbsGrams,
    double? baseFatGrams,
    double? portionFactor,
    MealType? mealType,
    FoodEntrySource? source,
    String? imageAssetPath,
    String? emoji,
    int? foodProductId,
    int? mealId,
  }) {
    return LoggedFoodEntry(
      id: id ?? this.id,
      name: name ?? this.name,
      servingText: servingText ?? this.servingText,
      servingGrams: servingGrams ?? this.servingGrams,
      baseCalories: baseCalories ?? this.baseCalories,
      baseProteinGrams: baseProteinGrams ?? this.baseProteinGrams,
      baseCarbsGrams: baseCarbsGrams ?? this.baseCarbsGrams,
      baseFatGrams: baseFatGrams ?? this.baseFatGrams,
      portionFactor: portionFactor ?? this.portionFactor,
      mealType: mealType ?? this.mealType,
      source: source ?? this.source,
      imageAssetPath: imageAssetPath ?? this.imageAssetPath,
      emoji: emoji ?? this.emoji,
      foodProductId: foodProductId ?? this.foodProductId,
      mealId: mealId ?? this.mealId,
    );
  }
}

/// Complete daily nutrition & hydration state for [FoodDiaryScreen].
@immutable
class DayDiaryData {
  const DayDiaryData({
    required this.id,
    required this.dayLabel,
    required this.dateBadge,
    required this.weekdayLabel,
    required this.calorieBudget,
    required this.proteinGoal,
    required this.carbsGoal,
    required this.fatGoal,
    required this.hydrationMl,
    required this.hydrationGoalMl,
    required this.entries,
  });

  final String id;
  final String dayLabel;
  final String dateBadge;
  final String weekdayLabel;
  final int calorieBudget;
  final int proteinGoal;
  final int carbsGoal;
  final int fatGoal;
  final int hydrationMl;
  final int hydrationGoalMl;
  final List<LoggedFoodEntry> entries;

  int get consumedCalories =>
      entries.fold<int>(0, (int sum, LoggedFoodEntry e) => sum + e.calories);

  int get remainingCalories => calorieBudget - consumedCalories;

  double get consumedProtein => entries.fold<double>(
    0,
    (double sum, LoggedFoodEntry e) => sum + e.proteinGrams,
  );

  double get consumedCarbs => entries.fold<double>(
    0,
    (double sum, LoggedFoodEntry e) => sum + e.carbsGrams,
  );

  double get consumedFat => entries.fold<double>(
    0,
    (double sum, LoggedFoodEntry e) => sum + e.fatGrams,
  );

  int get hydrationPercent {
    if (hydrationGoalMl <= 0) return 0;
    return ((hydrationMl / hydrationGoalMl) * 100).round().clamp(0, 200);
  }

  List<LoggedFoodEntry> entriesForMeal(MealType type) => entries
      .where((LoggedFoodEntry entry) => entry.mealType == type)
      .toList(growable: false);

  int caloriesForMeal(MealType type) => entriesForMeal(
    type,
  ).fold<int>(0, (int sum, LoggedFoodEntry e) => sum + e.calories);

  double proteinForMeal(MealType type) => entriesForMeal(
    type,
  ).fold<double>(0, (double sum, LoggedFoodEntry e) => sum + e.proteinGrams);

  double carbsForMeal(MealType type) => entriesForMeal(
    type,
  ).fold<double>(0, (double sum, LoggedFoodEntry e) => sum + e.carbsGrams);

  double fatForMeal(MealType type) => entriesForMeal(
    type,
  ).fold<double>(0, (double sum, LoggedFoodEntry e) => sum + e.fatGrams);

  DayDiaryData copyWith({
    String? id,
    String? dayLabel,
    String? dateBadge,
    String? weekdayLabel,
    int? calorieBudget,
    int? proteinGoal,
    int? carbsGoal,
    int? fatGoal,
    int? hydrationMl,
    int? hydrationGoalMl,
    List<LoggedFoodEntry>? entries,
  }) {
    return DayDiaryData(
      id: id ?? this.id,
      dayLabel: dayLabel ?? this.dayLabel,
      dateBadge: dateBadge ?? this.dateBadge,
      weekdayLabel: weekdayLabel ?? this.weekdayLabel,
      calorieBudget: calorieBudget ?? this.calorieBudget,
      proteinGoal: proteinGoal ?? this.proteinGoal,
      carbsGoal: carbsGoal ?? this.carbsGoal,
      fatGoal: fatGoal ?? this.fatGoal,
      hydrationMl: hydrationMl ?? this.hydrationMl,
      hydrationGoalMl: hydrationGoalMl ?? this.hydrationGoalMl,
      entries: entries ?? this.entries,
    );
  }
}
