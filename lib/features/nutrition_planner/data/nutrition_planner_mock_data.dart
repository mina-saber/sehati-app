import 'nutrition_planner_models.dart';

/// Centralized local mock data for Screen 14 (Nutrition Details)
/// and Screen 15 (Meal Planner).
abstract final class NutritionPlannerMockData {
  static const String _assetsDir = 'assets/images/nutrition_planner';

  static const String searedSalmonBowlImage =
      '$_assetsDir/seared_salmon_bowl.jpg';
  static const String avocadoEggToastImage =
      '$_assetsDir/avocado_poached_egg.jpg';
  static const String mediterraneanSalmonImage =
      '$_assetsDir/mediterranean_salmon_quinoa.jpg';
  static const String mixedBerriesSkyrImage =
      '$_assetsDir/mixed_berries_skyr.jpg';
  static const String herbChickenBroccoliImage =
      '$_assetsDir/herb_grilled_chicken_broccoli.jpg';
  static const String greekYogurtGranolaImage =
      '$_assetsDir/mixed_berries_skyr.jpg';
  static const String turkeyAvocadoWrapImage =
      '$_assetsDir/herb_grilled_chicken_broccoli.jpg';

  /// Day summaries selectable via the date picker on Screen 14.
  /// Index 2 (`Today, Oct 24 • Wednesday`) is the default day matching the UI reference.
  static const List<NutritionDaySummary> daySummaries = <NutritionDaySummary>[
    NutritionDaySummary(
      id: 'oct_22',
      dateLabel: 'Mon, Oct 22 • Monday',
      shortPickerLabel: 'Mon, Oct 22',
      consumedCalories: 1620,
      targetCalories: 1750,
      paceStatus: 'On Track',
      macros: <MacroDetail>[
        MacroDetail(
          id: 'protein',
          name: 'Protein',
          currentGrams: 102,
          targetGrams: 110,
          helperText: '8g remaining • Strong lean protein consistency.',
          topSources: <String>[
            'Grilled Chicken Breast (42g)',
            'Greek Yogurt & Chia (22g)',
            'Poached Eggs & Toast (18g)',
          ],
        ),
        MacroDetail(
          id: 'carbs',
          name: 'Carbohydrates',
          currentGrams: 178,
          targetGrams: 195,
          helperText: '17g remaining • Balanced complex grains and berries.',
          topSources: <String>[
            'Quinoa & Sweet Potato (74g)',
            'Rolled Oats (48g)',
            'Whole-Grain Sourdough (36g)',
          ],
        ),
        MacroDetail(
          id: 'fats',
          name: 'Healthy Fats',
          currentGrams: 51,
          targetGrams: 58,
          helperText: '7g remaining • Rich in omega-3 and olive oil.',
          topSources: <String>[
            'Atlantic Salmon (20g)',
            'Haas Avocado (16g)',
            'Roasted Almonds (15g)',
          ],
        ),
      ],
      bioInsightTitle: 'SEHATI BIO-INSIGHT',
      bioInsightBadge: 'AI INSIGHT • ACTIVE COACH',
      bioInsightMessage:
          'Monday closed with 93% caloric precision and high fiber intake, helping stabilize your morning fasting glucose curve.',
      micronutrients: <MicronutrientItem>[
        MicronutrientItem(
          id: 'fiber',
          name: 'Dietary Fiber',
          subtitle: '93% • Excellent',
          currentLabel: '26g',
          targetLabel: '/ 28g',
          isPositiveStatus: true,
        ),
        MicronutrientItem(
          id: 'sugar',
          name: 'Added Sugar',
          subtitle: 'Within safe limit',
          currentLabel: '11g',
          targetLabel: '/ 25g max',
          isPositiveStatus: false,
        ),
        MicronutrientItem(
          id: 'sodium',
          name: 'Sodium',
          subtitle: 'Controlled',
          currentLabel: '1,680mg',
          targetLabel: '/ 2,300mg',
          isPositiveStatus: false,
        ),
      ],
      waterLiters: 2.25,
      waterTargetLiters: 2.4,
      recommendedDinner: RecommendedMealPreview(
        badgeLabel: 'COMPLETED DINNER',
        title: 'Herb-Grilled Chicken & Broccoli',
        calories: 580,
        proteinGrams: 45,
        carbsGrams: 48,
        fatGrams: 14,
        imagePath: herbChickenBroccoliImage,
        prepTime: '22 min',
        ingredients: <String>[
          '160g herb-marinated chicken breast',
          '120g steamed tender broccoli',
          '90g roasted sweet potato cubes',
          '60g cooked tri-color quinoa',
        ],
      ),
    ),
    NutritionDaySummary(
      id: 'oct_23',
      dateLabel: 'Tue, Oct 23 • Tuesday',
      shortPickerLabel: 'Tue, Oct 23',
      consumedCalories: 1690,
      targetCalories: 1750,
      paceStatus: 'Optimal',
      macros: <MacroDetail>[
        MacroDetail(
          id: 'protein',
          name: 'Protein',
          currentGrams: 108,
          targetGrams: 110,
          helperText: '2g remaining • Muscle preservation goal nearly met.',
          topSources: <String>[
            'Wild Salmon Bowl (38g)',
            'Turkey Avocado Plate (34g)',
            'Skyr Yogurt Bowl (18g)',
          ],
        ),
        MacroDetail(
          id: 'carbs',
          name: 'Carbohydrates',
          currentGrams: 185,
          targetGrams: 195,
          helperText: '10g remaining • Steady glycemic response all day.',
          topSources: <String>[
            'Brown Rice & Quinoa (82g)',
            'Fresh Berries & Oats (52g)',
            'Steamed Asparagus & Yams (34g)',
          ],
        ),
        MacroDetail(
          id: 'fats',
          name: 'Healthy Fats',
          currentGrams: 54,
          targetGrams: 58,
          helperText: '4g remaining • Healthy omega-3 ratio maintained.',
          topSources: <String>[
            'Wild Salmon Fillet (22g)',
            'Avocado & Seeds (18g)',
            'Extra Virgin Olive Oil (14g)',
          ],
        ),
      ],
      bioInsightTitle: 'SEHATI BIO-INSIGHT',
      bioInsightBadge: 'AI INSIGHT • ACTIVE COACH',
      bioInsightMessage:
          'Yesterday hit 97% of your protein target with balanced meal timing across 4 feedings, supporting lean recovery overnight.',
      micronutrients: <MicronutrientItem>[
        MicronutrientItem(
          id: 'fiber',
          name: 'Dietary Fiber',
          subtitle: '96% • Excellent',
          currentLabel: '27g',
          targetLabel: '/ 28g',
          isPositiveStatus: true,
        ),
        MicronutrientItem(
          id: 'sugar',
          name: 'Added Sugar',
          subtitle: 'Within safe limit',
          currentLabel: '8g',
          targetLabel: '/ 25g max',
          isPositiveStatus: false,
        ),
        MicronutrientItem(
          id: 'sodium',
          name: 'Sodium',
          subtitle: 'Controlled',
          currentLabel: '1,540mg',
          targetLabel: '/ 2,300mg',
          isPositiveStatus: false,
        ),
      ],
      waterLiters: 2.4,
      waterTargetLiters: 2.4,
      recommendedDinner: RecommendedMealPreview(
        badgeLabel: 'LOGGED DINNER',
        title: 'Mediterranean Salmon & Quinoa',
        calories: 540,
        proteinGrams: 42,
        carbsGrams: 44,
        fatGrams: 18,
        imagePath: mediterraneanSalmonImage,
        prepTime: '20 min',
        ingredients: <String>[
          '150g Atlantic salmon fillet',
          '80g cooked fluffy quinoa',
          'Baby spinach, cucumber & cherry tomatoes',
          'Kalamata olives & lemon herb dressing',
        ],
      ),
    ),
    NutritionDaySummary(
      id: 'oct_24',
      dateLabel: 'Today, Oct 24 • Wednesday',
      shortPickerLabel: 'Today, Oct 24',
      consumedCalories: 1120,
      targetCalories: 1750,
      paceStatus: 'Optimal',
      macros: <MacroDetail>[
        MacroDetail(
          id: 'protein',
          name: 'Protein',
          currentGrams: 72,
          targetGrams: 110,
          helperText: '38g remaining tonight to meet muscle preservation target.',
          topSources: <String>[
            'Mediterranean Salmon Salad (42g)',
            'Avocado & Poached Eggs (18g)',
            'Mixed Berries with Skyr (12g)',
          ],
        ),
        MacroDetail(
          id: 'carbs',
          name: 'Carbohydrates',
          currentGrams: 124,
          targetGrams: 195,
          helperText:
              '71g remaining • Clean complex energy from oats & quinoa.',
          topSources: <String>[
            'Quinoa & Greens Bowl (44g)',
            'Whole-Grain Sourdough Toast (35g)',
            'Wild Blueberries & Oats (45g)',
          ],
        ),
        MacroDetail(
          id: 'fats',
          name: 'Healthy Fats',
          currentGrams: 38,
          targetGrams: 58,
          helperText:
              '20g remaining • Monounsaturated fats from avocado & almonds.',
          topSources: <String>[
            'Haas Avocado & Poached Egg (18g)',
            'Atlantic Salmon & Olive Oil (16g)',
            'Chia & Almond Garnish (4g)',
          ],
        ),
      ],
      bioInsightTitle: 'SEHATI BIO-INSIGHT',
      bioInsightBadge: 'AI INSIGHT • ACTIVE COACH',
      bioInsightMessage:
          'Your protein distribution is well-paced. A dinner containing ~38g of protein (e.g., grilled salmon or seared tofu) will achieve 100% of your metabolic goals without surpassing your 630 kcal ceiling.',
      micronutrients: <MicronutrientItem>[
        MicronutrientItem(
          id: 'fiber',
          name: 'Dietary Fiber',
          subtitle: '85% • Excellent',
          currentLabel: '24g',
          targetLabel: '/ 28g',
          isPositiveStatus: true,
        ),
        MicronutrientItem(
          id: 'sugar',
          name: 'Added Sugar',
          subtitle: 'Within safe limit',
          currentLabel: '9g',
          targetLabel: '/ 25g max',
          isPositiveStatus: false,
        ),
        MicronutrientItem(
          id: 'sodium',
          name: 'Sodium',
          subtitle: 'Controlled',
          currentLabel: '1,420mg',
          targetLabel: '/ 2,300mg',
          isPositiveStatus: false,
        ),
      ],
      waterLiters: 1.8,
      waterTargetLiters: 2.4,
      recommendedDinner: RecommendedMealPreview(
        badgeLabel: 'RECOMMENDED DINNER',
        title: 'Seared Salmon & Greens Bowl',
        calories: 380,
        proteinGrams: 36,
        carbsGrams: 26,
        fatGrams: 14,
        imagePath: searedSalmonBowlImage,
        prepTime: '18 min',
        ingredients: <String>[
          '150g pan-seared wild salmon fillet',
          '100g crisp steamed asparagus spears',
          '90g roasted sweet potato cubes',
          'Fresh organic greens & lemon thyme',
        ],
      ),
    ),
  ];

  /// 7-day data points for the Weekly Trend toggle on Screen 14.
  static const List<WeeklyNutritionDayPoint> weeklyTrendPoints =
      <WeeklyNutritionDayPoint>[
    WeeklyNutritionDayPoint(
      dayLabel: 'Mon',
      calories: 1620,
      targetCalories: 1750,
      proteinGrams: 102,
      carbsGrams: 178,
      fatGrams: 51,
      waterLiters: 2.25,
    ),
    WeeklyNutritionDayPoint(
      dayLabel: 'Tue',
      calories: 1690,
      targetCalories: 1750,
      proteinGrams: 108,
      carbsGrams: 185,
      fatGrams: 54,
      waterLiters: 2.40,
    ),
    WeeklyNutritionDayPoint(
      dayLabel: 'Wed',
      calories: 1720,
      targetCalories: 1750,
      proteinGrams: 121,
      carbsGrams: 149,
      fatGrams: 54,
      waterLiters: 2.05,
    ),
    WeeklyNutritionDayPoint(
      dayLabel: 'Thu',
      calories: 1650,
      targetCalories: 1750,
      proteinGrams: 112,
      carbsGrams: 170,
      fatGrams: 53,
      waterLiters: 2.30,
    ),
    WeeklyNutritionDayPoint(
      dayLabel: 'Fri',
      calories: 1740,
      targetCalories: 1750,
      proteinGrams: 114,
      carbsGrams: 190,
      fatGrams: 56,
      waterLiters: 2.15,
    ),
    WeeklyNutritionDayPoint(
      dayLabel: 'Sat',
      calories: 1710,
      targetCalories: 1750,
      proteinGrams: 109,
      carbsGrams: 182,
      fatGrams: 57,
      waterLiters: 2.35,
    ),
    WeeklyNutritionDayPoint(
      dayLabel: 'Sun',
      calories: 1630,
      targetCalories: 1750,
      proteinGrams: 106,
      carbsGrams: 172,
      fatGrams: 52,
      waterLiters: 2.20,
    ),
  ];

  /// Meal definitions reusable across planner days and swap sheets.
  static const PlannedMeal breakfastAvocadoEgg = PlannedMeal(
    id: 'meal_breakfast_avocado_egg',
    slotType: MealSlotType.breakfast,
    slotLabel: 'Breakfast',
    timeLabel: '8:00 AM',
    title: 'Avocado & Poached Egg Toast',
    ingredientsSummary: 'Whole grain slice, Haas avocado, organic egg',
    calories: 390,
    proteinGrams: 18,
    carbsGrams: 35,
    fatGrams: 18,
    badgeLabel: 'High Satiety',
    badgeTone: MealBadgeTone.primary,
    imagePath: avocadoEggToastImage,
    prepTime: '12 min',
    detailedIngredients: <String>[
      '2 slices sprouted whole-grain toast',
      '1/2 ripe Haas avocado, sliced',
      '2 poached organic pasture-raised eggs',
      'Microgreens & cracked black pepper',
    ],
  );

  static const PlannedMeal breakfastYogurtGranola = PlannedMeal(
    id: 'meal_breakfast_yogurt_granola',
    slotType: MealSlotType.breakfast,
    slotLabel: 'Breakfast',
    timeLabel: '8:00 AM',
    title: 'Greek Yogurt & Berry Oat Bowl',
    ingredientsSummary: 'Rolled oats, Greek yogurt, strawberries, almonds',
    calories: 375,
    proteinGrams: 24,
    carbsGrams: 42,
    fatGrams: 11,
    badgeLabel: 'Steady Energy',
    badgeTone: MealBadgeTone.secondary,
    imagePath: greekYogurtGranolaImage,
    prepTime: '8 min',
    detailedIngredients: <String>[
      '180g 2% Greek yogurt',
      '40g toasted rolled oats',
      '60g fresh sliced strawberries',
      '15g slivered almonds & raw honey drizzle',
    ],
  );

  static const PlannedMeal lunchMediterraneanSalmon = PlannedMeal(
    id: 'meal_lunch_med_salmon',
    slotType: MealSlotType.lunch,
    slotLabel: 'Lunch',
    timeLabel: '1:00 PM',
    title: 'Mediterranean Salmon & Quinoa',
    ingredientsSummary: 'Atlantic salmon, baby spinach, quinoa, kalamata',
    calories: 540,
    proteinGrams: 42,
    carbsGrams: 44,
    fatGrams: 18,
    badgeLabel: 'Rich in Omega-3',
    badgeTone: MealBadgeTone.secondary,
    imagePath: mediterraneanSalmonImage,
    prepTime: '20 min',
    detailedIngredients: <String>[
      '150g Atlantic salmon fillet, seared',
      '90g cooked white & red quinoa',
      'Baby spinach, diced cucumber & cherry tomatoes',
      'Kalamata olives, feta crumble & lemon vinaigrette',
    ],
  );

  static const PlannedMeal lunchTurkeyPlate = PlannedMeal(
    id: 'meal_lunch_turkey_plate',
    slotType: MealSlotType.lunch,
    slotLabel: 'Lunch',
    timeLabel: '1:00 PM',
    title: 'Herb Turkey & Avocado Power Plate',
    ingredientsSummary: 'Roasted turkey, quinoa, chickpeas, avocado',
    calories: 510,
    proteinGrams: 44,
    carbsGrams: 46,
    fatGrams: 15,
    badgeLabel: 'Lean Protein',
    badgeTone: MealBadgeTone.primary,
    imagePath: turkeyAvocadoWrapImage,
    prepTime: '15 min',
    detailedIngredients: <String>[
      '160g oven-roasted turkey breast',
      '80g roasted chickpeas & quinoa',
      '1/3 sliced avocado & mixed greens',
      'Herb mustard lemon dressing',
    ],
  );

  static const PlannedMeal snackBerriesSkyr = PlannedMeal(
    id: 'meal_snack_berries_skyr',
    slotType: MealSlotType.snack,
    slotLabel: 'Afternoon Snack',
    timeLabel: '4:30 PM',
    title: 'Mixed Berries with Skyr',
    ingredientsSummary: 'Icelandic Skyr, wild blueberries, chia seed dust',
    calories: 210,
    proteinGrams: 16,
    carbsGrams: 22,
    fatGrams: 4,
    badgeLabel: 'Probiotic Boost',
    badgeTone: MealBadgeTone.neutral,
    imagePath: mixedBerriesSkyrImage,
    prepTime: '5 min',
    detailedIngredients: <String>[
      '150g plain Icelandic Skyr yogurt',
      '50g wild blueberries & blackberries',
      '1 tbsp organic chia seeds',
      'Fresh garden mint leaf',
    ],
  );

  static const PlannedMeal snackYogurtAlmond = PlannedMeal(
    id: 'meal_snack_yogurt_almond',
    slotType: MealSlotType.snack,
    slotLabel: 'Afternoon Snack',
    timeLabel: '4:30 PM',
    title: 'Strawberry Almond Yogurt Cup',
    ingredientsSummary: 'Greek yogurt, fresh berries, toasted almonds',
    calories: 230,
    proteinGrams: 18,
    carbsGrams: 20,
    fatGrams: 8,
    badgeLabel: 'Low Glycemic',
    badgeTone: MealBadgeTone.primary,
    imagePath: greekYogurtGranolaImage,
    prepTime: '5 min',
    detailedIngredients: <String>[
      '140g strained Greek yogurt',
      '45g fresh diced strawberries',
      '12g toasted sliced almonds',
    ],
  );

  static const PlannedMeal dinnerHerbChicken = PlannedMeal(
    id: 'meal_dinner_herb_chicken',
    slotType: MealSlotType.dinner,
    slotLabel: 'Dinner',
    timeLabel: '7:30 PM',
    title: 'Herb-Grilled Chicken & Broccoli',
    ingredientsSummary: 'Sliced chicken breast, roasted yams, broccoli, avocado',
    calories: 580,
    proteinGrams: 45,
    carbsGrams: 48,
    fatGrams: 14,
    badgeLabel: 'Goal Protein Met',
    badgeTone: MealBadgeTone.primary,
    imagePath: herbChickenBroccoliImage,
    prepTime: '22 min',
    detailedIngredients: <String>[
      '170g herb-marinated grilled chicken breast',
      '120g steamed green broccoli florets',
      '100g roasted spiced sweet potato cubes',
      '1/4 sliced avocado & sesame seeds',
    ],
  );

  static const PlannedMeal dinnerSearedSalmonBowl = PlannedMeal(
    id: 'meal_dinner_seared_salmon',
    slotType: MealSlotType.dinner,
    slotLabel: 'Dinner',
    timeLabel: '7:30 PM',
    title: 'Seared Salmon & Greens Bowl',
    ingredientsSummary: 'Wild salmon, steamed asparagus, sweet potato, greens',
    calories: 550,
    proteinGrams: 41,
    carbsGrams: 42,
    fatGrams: 19,
    badgeLabel: 'Anti-Inflammatory',
    badgeTone: MealBadgeTone.secondary,
    imagePath: searedSalmonBowlImage,
    prepTime: '18 min',
    detailedIngredients: <String>[
      '155g pan-seared wild salmon fillet',
      '100g steamed asparagus spears',
      '95g roasted sweet potato cubes',
      'Organic baby greens & herb dressing',
    ],
  );

  /// Initial weekly meal plan days (Mon 22 - Sat 27).
  /// Default selected index is 2 (`Wed 24`) matching Screen 15 reference.
  static List<MealPlanDay> createInitialMealPlanDays() {
    return <MealPlanDay>[
      MealPlanDay(
        id: 'mon_22',
        dayShort: 'Mon',
        dayNumber: '22',
        weekDayMeta: 'Week 4 · Day 1',
        planTitle: 'Personalized Deficit Plan',
        targetCalories: 1750,
        carbsPercent: 40,
        proteinPercent: 30,
        fatPercent: 30,
        targetCarbsGrams: 175,
        targetProteinGrams: 131,
        targetFatGrams: 58,
        meals: <PlannedMeal>[
          breakfastYogurtGranola,
          lunchTurkeyPlate,
          snackBerriesSkyr,
          dinnerSearedSalmonBowl,
        ],
      ),
      MealPlanDay(
        id: 'tue_23',
        dayShort: 'Tue',
        dayNumber: '23',
        weekDayMeta: 'Week 4 · Day 2',
        planTitle: 'Personalized Deficit Plan',
        targetCalories: 1750,
        carbsPercent: 40,
        proteinPercent: 30,
        fatPercent: 30,
        targetCarbsGrams: 175,
        targetProteinGrams: 131,
        targetFatGrams: 58,
        meals: <PlannedMeal>[
          breakfastAvocadoEgg,
          lunchTurkeyPlate,
          snackYogurtAlmond,
          dinnerSearedSalmonBowl,
        ],
      ),
      MealPlanDay(
        id: 'wed_24',
        dayShort: 'Wed',
        dayNumber: '24',
        weekDayMeta: 'Week 4 · Day 3',
        planTitle: 'Personalized Deficit Plan',
        targetCalories: 1750,
        carbsPercent: 40,
        proteinPercent: 30,
        fatPercent: 30,
        targetCarbsGrams: 175,
        targetProteinGrams: 131,
        targetFatGrams: 58,
        meals: <PlannedMeal>[
          breakfastAvocadoEgg,
          lunchMediterraneanSalmon,
          snackBerriesSkyr,
          dinnerHerbChicken,
        ],
      ),
      MealPlanDay(
        id: 'thu_25',
        dayShort: 'Thu',
        dayNumber: '25',
        weekDayMeta: 'Week 4 · Day 4',
        planTitle: 'Personalized Deficit Plan',
        targetCalories: 1750,
        carbsPercent: 40,
        proteinPercent: 30,
        fatPercent: 30,
        targetCarbsGrams: 175,
        targetProteinGrams: 131,
        targetFatGrams: 58,
        meals: <PlannedMeal>[
          breakfastYogurtGranola,
          lunchMediterraneanSalmon,
          snackYogurtAlmond,
          dinnerHerbChicken,
        ],
      ),
      MealPlanDay(
        id: 'fri_26',
        dayShort: 'Fri',
        dayNumber: '26',
        weekDayMeta: 'Week 4 · Day 5',
        planTitle: 'Personalized Deficit Plan',
        targetCalories: 1750,
        carbsPercent: 40,
        proteinPercent: 30,
        fatPercent: 30,
        targetCarbsGrams: 175,
        targetProteinGrams: 131,
        targetFatGrams: 58,
        meals: <PlannedMeal>[
          breakfastAvocadoEgg,
          lunchTurkeyPlate,
          snackBerriesSkyr,
          dinnerHerbChicken,
        ],
      ),
      MealPlanDay(
        id: 'sat_27',
        dayShort: 'Sat',
        dayNumber: '27',
        weekDayMeta: 'Week 4 · Day 6',
        planTitle: 'Personalized Deficit Plan',
        targetCalories: 1750,
        carbsPercent: 40,
        proteinPercent: 30,
        fatPercent: 30,
        targetCarbsGrams: 175,
        targetProteinGrams: 131,
        targetFatGrams: 58,
        meals: <PlannedMeal>[
          breakfastYogurtGranola,
          lunchMediterraneanSalmon,
          snackBerriesSkyr,
          dinnerSearedSalmonBowl,
        ],
      ),
    ];
  }

  /// Swap alternatives keyed by meal slot so users can replace any meal locally.
  static const Map<MealSlotType, List<PlannedMeal>> swapAlternativesBySlot =
      <MealSlotType, List<PlannedMeal>>{
    MealSlotType.breakfast: <PlannedMeal>[
      breakfastAvocadoEgg,
      breakfastYogurtGranola,
    ],
    MealSlotType.lunch: <PlannedMeal>[
      lunchMediterraneanSalmon,
      lunchTurkeyPlate,
    ],
    MealSlotType.snack: <PlannedMeal>[
      snackBerriesSkyr,
      snackYogurtAlmond,
    ],
    MealSlotType.dinner: <PlannedMeal>[
      dinnerHerbChicken,
      dinnerSearedSalmonBowl,
    ],
  };

  /// Dietary focus presets shown in the Regenerate Plan modal sheet.
  static const List<DietaryPlanPreset> dietaryPresets = <DietaryPlanPreset>[
    DietaryPlanPreset(
      id: 'balanced_deficit',
      label: 'Balanced Deficit',
      description: '40% Carb / 30% Protein / 30% Fat',
      carbsPercent: 40,
      proteinPercent: 30,
      fatPercent: 30,
    ),
    DietaryPlanPreset(
      id: 'high_protein',
      label: 'High Protein',
      description: '30% Carb / 40% Protein / 30% Fat',
      carbsPercent: 30,
      proteinPercent: 40,
      fatPercent: 30,
    ),
    DietaryPlanPreset(
      id: 'mediterranean',
      label: 'Mediterranean Balance',
      description: '42% Carb / 28% Protein / 30% Fat',
      carbsPercent: 42,
      proteinPercent: 28,
      fatPercent: 30,
    ),
    DietaryPlanPreset(
      id: 'low_carb',
      label: 'Lower Carb Cut',
      description: '25% Carb / 38% Protein / 37% Fat',
      carbsPercent: 25,
      proteinPercent: 38,
      fatPercent: 37,
    ),
  ];
}
