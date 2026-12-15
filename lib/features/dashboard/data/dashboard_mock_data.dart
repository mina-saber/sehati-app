/// Local mock data models and initial fixture values for the `dashboard` feature.
///
/// All data is strictly local and static/in-memory (UI/UX phase — no backend).
library;

/// Protein priority options available in the Screen 08 Target Adjuster.
enum ProteinPriority {
  standard('Standard', 0.20),
  high('High', 0.25),
  extraHigh('Extra High', 0.30);

  const ProteinPriority(this.label, this.calorieShare);

  final String label;
  final double calorieShare;
}

/// Model representing the user's AI-calibrated nutrition plan (Screen 08).
class PersonalizedPlanModel {
  const PersonalizedPlanModel({
    required this.userName,
    required this.targetObjective,
    required this.maintenanceTdeeKcal,
    required this.calorieDeficitKcal,
    required this.hydrationLiters,
    required this.proteinPriority,
  });

  final String userName;
  final String targetObjective;
  final int maintenanceTdeeKcal;
  final int calorieDeficitKcal;
  final double hydrationLiters;
  final ProteinPriority proteinPriority;

  /// Daily calorie target = Maintenance TDEE - Calorie Deficit.
  int get dailyCalorieTarget => maintenanceTdeeKcal - calorieDeficitKcal;

  /// Approximate hydration glasses (1 glass ≈ 250 ml).
  int get hydrationGlasses => (hydrationLiters / 0.25).round();

  /// Estimated weekly weight loss pace in kg (calibrated to 0.45 kg at 400 kcal deficit).
  double get weeklyPaceKg => (calorieDeficitKcal / 400.0) * 0.45;

  /// Protein percentage of daily calories.
  int get proteinPercent => (proteinPriority.calorieShare * 100).round();

  /// Fat percentage (kept at 30% for hormonal & metabolic health).
  int get fatPercent => 30;

  /// Carbohydrates percentage (remaining energy).
  int get carbsPercent => 100 - proteinPercent - fatPercent;

  /// Macro targets in grams and kcal (rounded to 5g increments for protein/carbs).
  int get proteinGrams =>
      (((dailyCalorieTarget * proteinPercent / 100) / 4) / 5).round() * 5;
  int get proteinKcal => proteinGrams * 4;

  int get carbsGrams =>
      (((dailyCalorieTarget * carbsPercent / 100) / 4) / 5).round() * 5;
  int get carbsKcal => carbsGrams * 4;

  int get fatsGrams => ((dailyCalorieTarget * fatPercent / 100) / 9).round();
  int get fatsKcal => fatsGrams * 9;

  PersonalizedPlanModel copyWith({
    String? userName,
    String? targetObjective,
    int? maintenanceTdeeKcal,
    int? calorieDeficitKcal,
    double? hydrationLiters,
    ProteinPriority? proteinPriority,
  }) {
    return PersonalizedPlanModel(
      userName: userName ?? this.userName,
      targetObjective: targetObjective ?? this.targetObjective,
      maintenanceTdeeKcal: maintenanceTdeeKcal ?? this.maintenanceTdeeKcal,
      calorieDeficitKcal: calorieDeficitKcal ?? this.calorieDeficitKcal,
      hydrationLiters: hydrationLiters ?? this.hydrationLiters,
      proteinPriority: proteinPriority ?? this.proteinPriority,
    );
  }
}

/// Model representing a single meal card in the Today's Meals timeline (Screen 09).
class DashboardMealEntry {
  const DashboardMealEntry({
    required this.id,
    required this.mealType,
    required this.title,
    required this.timeLabel,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    this.imageAssetPath,
    this.isAiScanned = false,
  });

  final String id;
  final String mealType;
  final String title;
  final String timeLabel;
  final int calories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatsGrams;
  final String? imageAssetPath;
  final bool isAiScanned;
}

/// Model holding the daily home dashboard state (Screen 09).
class HomeDashboardState {
  const HomeDashboardState({
    required this.userName,
    required this.greeting,
    required this.dateLabel,
    required this.streakDays,
    required this.avatarAssetPath,
    this.avatarUrl,
    required this.calorieGoal,
    required this.caloriesBurned,
    required this.proteinGoalGrams,
    required this.carbsGoalGrams,
    required this.fatsGoalGrams,
    required this.waterLoggedLiters,
    required this.waterGoalLiters,
    required this.lastWeightKg,
    required this.suggestedWeightKg,
    required this.lastWeightNote,
    required this.meals,
    this.baselineCarbsOffsetGrams = 10,
  });

  final String userName;
  final String greeting;
  final String dateLabel;
  final int streakDays;
  final String avatarAssetPath;
  final String? avatarUrl;
  final int calorieGoal;
  final int caloriesBurned;
  final int proteinGoalGrams;
  final int carbsGoalGrams;
  final int fatsGoalGrams;
  final double waterLoggedLiters;
  final double waterGoalLiters;
  final double lastWeightKg;
  final double suggestedWeightKg;
  final String lastWeightNote;
  final List<DashboardMealEntry> meals;
  final int baselineCarbsOffsetGrams;

  int get caloriesConsumed =>
      meals.fold<int>(0, (int sum, DashboardMealEntry item) => sum + item.calories);

  int get caloriesRemaining => (calorieGoal - caloriesConsumed).clamp(0, calorieGoal);

  double get calorieProgress =>
      calorieGoal == 0 ? 0 : (caloriesConsumed / calorieGoal).clamp(0.0, 1.0);

  int get proteinConsumedGrams => meals.fold<int>(
        0,
        (int sum, DashboardMealEntry item) => sum + item.proteinGrams,
      );

  int get carbsConsumedGrams =>
      meals.fold<int>(
        0,
        (int sum, DashboardMealEntry item) => sum + item.carbsGrams,
      ) +
      baselineCarbsOffsetGrams;

  int get fatsConsumedGrams => meals.fold<int>(
        0,
        (int sum, DashboardMealEntry item) => sum + item.fatsGrams,
      );

  int get remainingProteinGrams =>
      (proteinGoalGrams - proteinConsumedGrams).clamp(0, proteinGoalGrams);

  bool get hasDinnerLogged =>
      meals.any((DashboardMealEntry m) => m.mealType.toLowerCase() == 'dinner');

  HomeDashboardState copyWith({
    int? calorieGoal,
    int? caloriesBurned,
    double? waterLoggedLiters,
    double? lastWeightKg,
    double? suggestedWeightKg,
    String? lastWeightNote,
    List<DashboardMealEntry>? meals,
  }) {
    return HomeDashboardState(
      userName: userName,
      greeting: greeting,
      dateLabel: dateLabel,
      streakDays: streakDays,
      avatarAssetPath: avatarAssetPath,
      avatarUrl: avatarUrl,
      calorieGoal: calorieGoal ?? this.calorieGoal,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      proteinGoalGrams: proteinGoalGrams,
      carbsGoalGrams: carbsGoalGrams,
      fatsGoalGrams: fatsGoalGrams,
      waterLoggedLiters: waterLoggedLiters ?? this.waterLoggedLiters,
      waterGoalLiters: waterGoalLiters,
      lastWeightKg: lastWeightKg ?? this.lastWeightKg,
      suggestedWeightKg: suggestedWeightKg ?? this.suggestedWeightKg,
      lastWeightNote: lastWeightNote ?? this.lastWeightNote,
      meals: meals ?? this.meals,
    );
  }
}

/// Static local mock fixtures matching the reference designs for `dashboard`.
abstract final class DashboardMockData {
  static const String avatarSarahPath =
      'assets/images/dashboard/avatar_sarah.jpg';
  static const String mealOatmealPath =
      'assets/images/dashboard/meal_oatmeal_bowl.jpg';
  static const String mealQuinoaChickenPath =
      'assets/images/dashboard/meal_quinoa_chicken.jpg';
  static const String mealGreekYogurtPath =
      'assets/images/dashboard/meal_greek_yogurt.jpg';

  static const PersonalizedPlanModel initialPlan = PersonalizedPlanModel(
    userName: 'Sarah',
    targetObjective: 'Sustainable Weight Loss (64.5 kg → 58.0 kg)',
    maintenanceTdeeKcal: 2150,
    calorieDeficitKcal: 400,
    hydrationLiters: 2.4,
    proteinPriority: ProteinPriority.high,
  );

  static const HomeDashboardState initialDashboard = HomeDashboardState(
    userName: 'Sarah',
    greeting: 'Good afternoon, Sarah',
    dateLabel: 'Wednesday, Oct 24',
    streakDays: 12,
    avatarAssetPath: avatarSarahPath,
    calorieGoal: 1750,
    caloriesBurned: 240,
    proteinGoalGrams: 110,
    carbsGoalGrams: 195,
    fatsGoalGrams: 58,
    waterLoggedLiters: 1.8,
    waterGoalLiters: 2.4,
    lastWeightKg: 61.4,
    suggestedWeightKg: 61.2,
    lastWeightNote: 'Last recorded: 61.4 kg (3 days ago)',
    meals: <DashboardMealEntry>[
      DashboardMealEntry(
        id: 'meal_breakfast',
        mealType: 'Breakfast',
        title: 'Oatmeal Bowl with Berries & Almonds',
        timeLabel: '08:15 AM',
        calories: 380,
        proteinGrams: 18,
        carbsGrams: 52,
        fatsGrams: 11,
        imageAssetPath: mealOatmealPath,
      ),
      DashboardMealEntry(
        id: 'meal_lunch',
        mealType: 'Lunch',
        title: 'Grilled Chicken Quinoa Bowl',
        timeLabel: '01:05 PM',
        calories: 520,
        proteinGrams: 42,
        carbsGrams: 48,
        fatsGrams: 15,
        imageAssetPath: mealQuinoaChickenPath,
        isAiScanned: true,
      ),
      DashboardMealEntry(
        id: 'meal_snack',
        mealType: 'Afternoon Snack',
        title: 'Greek Yogurt & Walnuts',
        timeLabel: '04:10 PM',
        calories: 220,
        proteinGrams: 12,
        carbsGrams: 14,
        fatsGrams: 12,
        imageAssetPath: mealGreekYogurtPath,
      ),
    ],
  );

  /// Suggested dinner presets when user taps `+ Log Dinner` in standalone mode.
  static const List<DashboardMealEntry> dinnerSuggestions = <DashboardMealEntry>[
    DashboardMealEntry(
      id: 'meal_dinner_salmon',
      mealType: 'Dinner',
      title: 'Grilled Salmon & Quinoa Salad',
      timeLabel: '07:30 PM',
      calories: 540,
      proteinGrams: 38,
      carbsGrams: 42,
      fatsGrams: 19,
    ),
    DashboardMealEntry(
      id: 'meal_dinner_tofu',
      mealType: 'Dinner',
      title: 'Crisp Tofu & Roasted Veggie Bowl',
      timeLabel: '07:30 PM',
      calories: 490,
      proteinGrams: 32,
      carbsGrams: 50,
      fatsGrams: 16,
    ),
  ];

  /// Mock notifications shown when tapping the bell icon in standalone mode.
  static const List<({String title, String body, String time})> notifications =
      <({String title, String body, String time})>[
    (
      title: 'Hydration Reminder',
      body: 'You are 0.6 L away from your 2.4 L daily goal.',
      time: '15m ago',
    ),
    (
      title: '12-Day Streak Active!',
      body: 'Keep logging your meals to unlock your 2-week badge.',
      time: '2h ago',
    ),
    (
      title: 'AI Protein Tip',
      body: 'Aim for ~38g protein at dinner to hit 110g today.',
      time: '4h ago',
    ),
  ];
}
