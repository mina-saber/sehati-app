import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/supabase/supabase_service.dart';
import '../../features/ai_assistant/data/ai_assistant_mock_data.dart';
import '../../features/ai_assistant/data/ai_assistant_models.dart';
import '../../features/food_diary/data/food_diary_models.dart';
import '../../features/health_tracking/data/health_tracking_mock_data.dart';
import '../../features/nutrition_planner/data/nutrition_planner_mock_data.dart';
import '../../features/nutrition_planner/data/nutrition_planner_models.dart';
import '../../features/progress_tracking/services/on_device_weight_predictor.dart';
import 'daily_tracking_repository.dart';
import 'health_progress_repository.dart';

/// Repository backing:
/// - Screen 15: Meal Planner (`meal_plans`, `meal_plan_items`, `food_logs`)
/// - Screen 16: Healthy Alternatives (`recommendations`, `food_logs`)
/// - Screen 18: Weight Predictions (`weight_predictions`, Edge `weight-predict`)
/// - Screen 20: AI Nutrition Assistant (`chat_messages`, Edge `ai-coach`)
/// - Screen 21: Notifications (`notifications`)
abstract final class PlannerAndAssistantRepository {
  // ────────────────────────── Screen 15: Meal Planner ──────────────────────────

  static List<Map<String, dynamic>>? _cachedPublicMeals;
  static DateTime? _mealsCachedAt;

  /// Lightweight 5-minute cached fetch of `public.meals` (~3 KB payload).
  static Future<List<Map<String, dynamic>>> fetchPublicMealsCatalog({
    bool forceRefresh = false,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    if (client == null) return const <Map<String, dynamic>>[];

    final DateTime now = DateTime.now();
    if (!forceRefresh &&
        _cachedPublicMeals != null &&
        _mealsCachedAt != null &&
        now.difference(_mealsCachedAt!).inMinutes < 5) {
      return _cachedPublicMeals!;
    }

    try {
      final List<dynamic> rows = await client
          .from('meals')
          .select(
            'id, title, title_ar, description, slot_type, prep_time_minutes, calories, protein_g, carbs_g, fat_g, serving_grams, dietary_tags',
          )
          .eq('is_public', true)
          .order('id', ascending: true);
      final List<Map<String, dynamic>> parsed =
          rows.whereType<Map<String, dynamic>>().toList(growable: false);
      _cachedPublicMeals = parsed;
      _mealsCachedAt = now;
      return parsed;
    } catch (error) {
      debugPrint('Failed to load public.meals: $error');
      return _cachedPublicMeals ?? const <Map<String, dynamic>>[];
    }
  }

  /// Groups real Supabase `public.meals` by [MealSlotType] for fast Swap/Planner use.
  static Future<Map<MealSlotType, List<PlannedMeal>>> fetchPublicMealsBySlot({
    bool forceRefresh = false,
  }) async {
    final List<Map<String, dynamic>> rows =
        await fetchPublicMealsCatalog(forceRefresh: forceRefresh);
    if (rows.isEmpty) {
      return NutritionPlannerMockData.swapAlternativesBySlot;
    }

    final Map<MealSlotType, List<PlannedMeal>> grouped =
        <MealSlotType, List<PlannedMeal>>{
      for (final MealSlotType s in MealSlotType.values) s: <PlannedMeal>[],
    };

    for (final Map<String, dynamic> row in rows) {
      final PlannedMeal meal = _plannedMealFromCatalogRow(row);
      grouped[meal.slotType]!.add(meal);
    }

    // Ensure every slot has options even if one slot has few DB entries.
    for (final MealSlotType slot in MealSlotType.values) {
      if (grouped[slot]!.isEmpty) {
        grouped[slot]!.addAll(
          NutritionPlannerMockData.swapAlternativesBySlot[slot] ??
              const <PlannedMeal>[],
        );
      }
    }
    return grouped;
  }

  /// Loads the user's active meal plan days backed by `public.meals`,
  /// `public.meal_plans`, and `public.meal_plan_items`.
  static Future<List<MealPlanDay>> fetchMealPlanDays() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return NutritionPlannerMockData.createInitialMealPlanDays();
    }

    try {
      final List<dynamic> setupResults = await Future.wait<dynamic>(<Future<dynamic>>[
        client
            .from('user_goals')
            .select(
              'daily_calorie_target, protein_target_g, carbs_target_g, fats_target_g',
            )
            .eq('user_id', user.id)
            .eq('is_active', true)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle(),
        fetchPublicMealsCatalog(),
        client
            .from('meal_plans')
            .select()
            .eq('user_id', user.id)
            .eq('is_template', false)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle(),
      ]);

      final Map<String, dynamic>? goalRow =
          setupResults[0] as Map<String, dynamic>?;
      final List<Map<String, dynamic>> catalogRows =
          setupResults[1] as List<Map<String, dynamic>>;
      Map<String, dynamic>? planRow = setupResults[2] as Map<String, dynamic>?;

      final int targetCalories =
          _asInt(goalRow?['daily_calorie_target']) ?? 1850;
      final int targetProtein = _asInt(goalRow?['protein_target_g']) ?? 130;
      final int targetCarbs = _asInt(goalRow?['carbs_target_g']) ?? 195;
      final int targetFat = _asInt(goalRow?['fats_target_g']) ?? 60;

      final Map<int, Map<String, dynamic>> catalogById =
          <int, Map<String, dynamic>>{
        for (final Map<String, dynamic> r in catalogRows)
          if (_asInt(r['id']) != null) _asInt(r['id'])!: r,
      };
      final Map<MealSlotType, List<PlannedMeal>> bySlot =
          await fetchPublicMealsBySlot();
      final List<MealPlanDay> baseDays = _buildRollingWeekScaffold();

      if (planRow == null) {
        planRow = await client
            .from('meal_plans')
            .insert(<String, dynamic>{
              'user_id': user.id,
              'title': 'SEHATI Personalized Plan',
              'description':
                  'Calibrated daily menu built from verified SEHATI meals',
              'dietary_preset': 'balanced',
              'daily_calorie_target': targetCalories,
              'is_template': false,
              'created_by': user.id,
            })
            .select()
            .single();

        final int planId = _asInt(planRow['id'])!;
        final List<Map<String, dynamic>> seedItems = <Map<String, dynamic>>[];
        for (int dayIdx = 0; dayIdx < baseDays.length; dayIdx++) {
          final List<PlannedMeal> pickedMeals = _pickBalancedMealsForDay(
            bySlot: bySlot,
            dayIndex: dayIdx,
            targetCalories: targetCalories,
            presetId: 'balanced',
          );
          for (final PlannedMeal meal in pickedMeals) {
            seedItems.add(<String, dynamic>{
              'meal_plan_id': planId,
              'day_index': dayIdx,
              'slot_type': _slotToDb(meal.slotType),
              'meal_id': meal.mealId,
              'custom_title': meal.title,
              'calories': meal.calories,
              'protein_g': meal.proteinGrams,
              'carbs_g': meal.carbsGrams,
              'fat_g': meal.fatGrams,
              'is_logged_to_diary': false,
            });
          }
        }
        if (seedItems.isNotEmpty) {
          await client.from('meal_plan_items').insert(seedItems);
        }
      }

      final int planId = _asInt(planRow['id'])!;
      final List<dynamic> itemRows = await client
          .from('meal_plan_items')
          .select()
          .eq('meal_plan_id', planId)
          .order('day_index', ascending: true)
          .order('id', ascending: true);

      final Map<int, List<PlannedMeal>> byDay = <int, List<PlannedMeal>>{};
      final bool isArabic = AppLocaleController.isArabic;
      for (final dynamic raw in itemRows) {
        if (raw is Map<String, dynamic>) {
          final int dIdx = _asInt(raw['day_index']) ?? 0;
          final MealSlotType slot = _slotFromDb(raw['slot_type'] as String?);
          final int? linkedMealId = _asInt(raw['meal_id']);
          final Map<String, dynamic>? catalogMatch =
              linkedMealId != null ? catalogById[linkedMealId] : null;
          final PlannedMeal templateMeal = catalogMatch != null
              ? _plannedMealFromCatalogRow(catalogMatch)
              : _templateMealFor(slot);

          String title = (raw['custom_title'] as String?) ?? templateMeal.title;
          if (isArabic && catalogMatch != null) {
            final String ar =
                (catalogMatch['title_ar'] as String?)?.trim() ?? '';
            if (ar.isNotEmpty) title = ar;
          }

          byDay.putIfAbsent(dIdx, () => <PlannedMeal>[]).add(
                templateMeal.copyWith(
                  id: raw['id'].toString(),
                  mealId: linkedMealId ?? templateMeal.mealId,
                  slotType: slot,
                  slotLabel: _slotLabel(slot),
                  title: title,
                  calories: _asInt(raw['calories']) ?? templateMeal.calories,
                  proteinGrams:
                      (_asDouble(raw['protein_g']) ?? templateMeal.proteinGrams)
                          .round(),
                  carbsGrams:
                      (_asDouble(raw['carbs_g']) ?? templateMeal.carbsGrams)
                          .round(),
                  fatGrams:
                      (_asDouble(raw['fat_g']) ?? templateMeal.fatGrams)
                          .round(),
                  isAddedToDiary:
                      (raw['is_logged_to_diary'] as bool?) ?? false,
                ),
              );
        }
      }

      final int totalMacroKcal =
          (targetProtein * 4) + (targetCarbs * 4) + (targetFat * 9);
      final int proteinPct = totalMacroKcal > 0
          ? ((targetProtein * 4 * 100) / totalMacroKcal).round().clamp(10, 65)
          : 30;
      final int fatPct = totalMacroKcal > 0
          ? ((targetFat * 9 * 100) / totalMacroKcal).round().clamp(10, 60)
          : 25;
      final int carbsPct = (100 - proteinPct - fatPct).clamp(10, 70);

      return List<MealPlanDay>.generate(baseDays.length, (int i) {
        final MealPlanDay base = baseDays[i];
        return base.copyWith(
          planTitle: (planRow?['title'] as String?) ?? base.planTitle,
          targetCalories: targetCalories,
          carbsPercent: carbsPct,
          proteinPercent: proteinPct,
          fatPercent: fatPct,
          targetCarbsGrams: targetCarbs,
          targetProteinGrams: targetProtein,
          targetFatGrams: targetFat,
          meals: byDay[i] ??
              _pickBalancedMealsForDay(
                bySlot: bySlot,
                dayIndex: i,
                targetCalories: targetCalories,
                presetId: 'balanced',
              ),
        );
      });
    } catch (error) {
      debugPrint('Failed to load meal plans: $error');
      return NutritionPlannerMockData.createInitialMealPlanDays();
    }
  }

  /// Updates a swapped meal item inside `public.meal_plan_items`.
  static Future<void> swapMealPlanItem({
    required String itemId,
    required PlannedMeal chosen,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final int? dbId = int.tryParse(itemId);
    if (client == null || dbId == null) return;

    await client.from('meal_plan_items').update(<String, dynamic>{
      if (chosen.mealId != null) 'meal_id': chosen.mealId,
      'custom_title': chosen.title,
      'calories': chosen.calories,
      'protein_g': chosen.proteinGrams,
      'carbs_g': chosen.carbsGrams,
      'fat_g': chosen.fatGrams,
      'is_logged_to_diary': false,
    }).eq('id', dbId);
  }

  /// Regenerates one day of the user's meal plan from `public.meals` tuned to
  /// [targetCalories] and [preset], persisting the updated items in Supabase.
  static Future<List<PlannedMeal>> regenerateMealPlanDay({
    required int dayIndex,
    required int targetCalories,
    required DietaryPlanPreset preset,
    int rotationSeed = 1,
  }) async {
    final Map<MealSlotType, List<PlannedMeal>> bySlot =
        await fetchPublicMealsBySlot();
    final List<PlannedMeal> picked = _pickBalancedMealsForDay(
      bySlot: bySlot,
      dayIndex: dayIndex + rotationSeed,
      targetCalories: targetCalories,
      presetId: preset.id,
    );

    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return picked;
    }

    try {
      final Map<String, dynamic>? planRow = await client
          .from('meal_plans')
          .select('id')
          .eq('user_id', user.id)
          .eq('is_template', false)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (planRow == null) return picked;
      final int planId = _asInt(planRow['id'])!;

      await client
          .from('meal_plans')
          .update(<String, dynamic>{
            'daily_calorie_target': targetCalories,
            'dietary_preset': preset.id,
            'title': '${preset.label} Plan',
          })
          .eq('id', planId);

      await client
          .from('meal_plan_items')
          .delete()
          .eq('meal_plan_id', planId)
          .eq('day_index', dayIndex);

      final List<dynamic> inserted = await client
          .from('meal_plan_items')
          .insert(
            picked
                .map(
                  (PlannedMeal m) => <String, dynamic>{
                    'meal_plan_id': planId,
                    'day_index': dayIndex,
                    'slot_type': _slotToDb(m.slotType),
                    'meal_id': m.mealId,
                    'custom_title': m.title,
                    'calories': m.calories,
                    'protein_g': m.proteinGrams,
                    'carbs_g': m.carbsGrams,
                    'fat_g': m.fatGrams,
                    'is_logged_to_diary': false,
                  },
                )
                .toList(growable: false),
          )
          .select();

      return List<PlannedMeal>.generate(picked.length, (int i) {
        if (i < inserted.length && inserted[i] is Map<String, dynamic>) {
          return picked[i].copyWith(id: inserted[i]['id'].toString());
        }
        return picked[i];
      });
    } catch (error) {
      debugPrint('Failed to persist regenerated day: $error');
      return picked;
    }
  }

  /// Resets the active user meal plan and re-seeds all 7 days from `public.meals`.
  static Future<List<MealPlanDay>> resetMealPlanFromCatalog() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client != null && user != null) {
      try {
        await client
            .from('meal_plans')
            .delete()
            .eq('user_id', user.id)
            .eq('is_template', false);
      } catch (error) {
        debugPrint('Reset meal plan error: $error');
      }
    }
    return fetchMealPlanDays();
  }

  /// Logs a [PlannedMeal] into `public.food_logs` and marks `is_logged_to_diary`.
  static Future<void> logPlannedMealToDiary(
    PlannedMeal meal, {
    required bool isAdded,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) return;

    final int? dbId = int.tryParse(meal.id);
    if (dbId != null) {
      await client
          .from('meal_plan_items')
          .update(<String, dynamic>{'is_logged_to_diary': isAdded})
          .eq('id', dbId);
    }

    if (isAdded) {
      await DailyTrackingRepository.addFoodLog(
        LoggedFoodEntry(
          id: meal.id,
          name: meal.title,
          servingText: '1 planned serving',
          servingGrams: 300,
          baseCalories: meal.calories,
          baseProteinGrams: meal.proteinGrams.toDouble(),
          baseCarbsGrams: meal.carbsGrams.toDouble(),
          baseFatGrams: meal.fatGrams.toDouble(),
          mealType: _diarySlotFromPlanner(meal.slotType),
          source: FoodEntrySource.search,
          mealId: meal.mealId,
        ),
      );
    }
  }

  // ─────────────────── Screen 16: Healthy Alternatives ───────────────────

  /// Lightweight computation of healthier swaps backed by today's live
  /// `food_logs` and verified `public.meals` in Supabase.
  static Future<
      ({
        SwapTargetMeal currentTarget,
        List<SwapTargetMeal> switchableTargets,
        List<FoodAlternative> alternatives,
      })> fetchHealthySwapsContext({SwapTargetMeal? overrideTarget}) async {
    final bool isAr = AppLocaleController.isArabic;
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;

    if (client == null || user == null) {
      const SwapTargetMeal fallbackTarget = SwapTargetMeal(
        title: 'Creamy Alfredo Fettuccine Pasta',
        subtitle: 'Standard Serving • High saturated fat',
        calories: 840,
        proteinGrams: 18,
        carbsGrams: 86,
        fatGrams: 48,
      );
      return (
        currentTarget: overrideTarget ?? fallbackTarget,
        switchableTargets: const <SwapTargetMeal>[fallbackTarget],
        alternatives: HealthTrackingMockData.foodAlternatives,
      );
    }

    try {
      final String todayIso = DailyTrackingRepository.isoDate(DateTime.now());
      final List<dynamic> results = await Future.wait<dynamic>(<Future<dynamic>>[
        client
            .from('food_logs')
            .select('meal_name, serving_text, calories, protein_g, carbs_g, fat_g')
            .eq('user_id', user.id)
            .eq('log_date', todayIso)
            .order('calories', ascending: false)
            .limit(10),
        fetchPublicMealsCatalog(),
      ]);

      final List<dynamic> todayRows = results[0] as List<dynamic>;
      final List<Map<String, dynamic>> catalogRows =
          results[1] as List<Map<String, dynamic>>;

      final List<SwapTargetMeal> targets = <SwapTargetMeal>[];
      for (final dynamic raw in todayRows) {
        if (raw is Map<String, dynamic>) {
          final String serving = (raw['serving_text'] as String?) ?? '1 serving';
          targets.add(
            SwapTargetMeal(
              title: (raw['meal_name'] as String?) ?? 'Logged Meal',
              subtitle: isAr
                  ? 'من يومياتك اليوم • $serving'
                  : 'Logged today • $serving',
              calories: _asInt(raw['calories']) ?? 400,
              proteinGrams: (_asDouble(raw['protein_g']) ?? 15).round(),
              carbsGrams: (_asDouble(raw['carbs_g']) ?? 35).round(),
              fatGrams: (_asDouble(raw['fat_g']) ?? 15).round(),
              isFromTodayLog: true,
            ),
          );
        }
      }

      // Add top high-calorie catalog meals as quick comparison targets too.
      final List<Map<String, dynamic>> heavyMeals =
          List<Map<String, dynamic>>.of(catalogRows)
            ..sort((Map<String, dynamic> a, Map<String, dynamic> b) =>
                (_asInt(b['calories']) ?? 0)
                    .compareTo(_asInt(a['calories']) ?? 0));

      for (final Map<String, dynamic> row in heavyMeals.take(5)) {
        final String enTitle = (row['title'] as String?) ?? 'Meal';
        final String arTitle = (row['title_ar'] as String?)?.trim() ?? '';
        final String title = (isAr && arTitle.isNotEmpty) ? arTitle : enTitle;
        if (targets.any((SwapTargetMeal t) => t.title == title)) continue;
        targets.add(
          SwapTargetMeal(
            title: title,
            subtitle: isAr
                ? 'وجبة شائعة • ${_asInt(row['serving_grams']) ?? 250} جم'
                : 'Popular dish • ${_asInt(row['serving_grams']) ?? 250}g serving',
            calories: _asInt(row['calories']) ?? 500,
            proteinGrams: (_asDouble(row['protein_g']) ?? 15).round(),
            carbsGrams: (_asDouble(row['carbs_g']) ?? 50).round(),
            fatGrams: (_asDouble(row['fat_g']) ?? 20).round(),
          ),
        );
      }

      if (targets.isEmpty) {
        targets.add(
          SwapTargetMeal(
            title: isAr ? 'مكرونة بالبشاميل' : 'Macaroni Bechamel',
            subtitle: isAr ? 'حصة قياسية' : 'Standard Serving',
            calories: 620,
            proteinGrams: 26,
            carbsGrams: 62,
            fatGrams: 29,
          ),
        );
      }

      final SwapTargetMeal currentTarget = overrideTarget ?? targets.first;

      // Rank lighter & higher-protein alternatives from real public.meals.
      final List<Map<String, dynamic>> candidates = catalogRows.where(
        (Map<String, dynamic> row) {
          final String enTitle = (row['title'] as String?) ?? '';
          final String arTitle = (row['title_ar'] as String?)?.trim() ?? '';
          final int cal = _asInt(row['calories']) ?? 0;
          if (enTitle == currentTarget.title || arTitle == currentTarget.title) {
            return false;
          }
          if (currentTarget.calories >= 320) {
            return cal < currentTarget.calories;
          }
          return cal <= currentTarget.calories + 120;
        },
      ).toList()
        ..sort((Map<String, dynamic> a, Map<String, dynamic> b) {
          final int calA = _asInt(a['calories']) ?? 400;
          final int calB = _asInt(b['calories']) ?? 400;
          final double protA = _asDouble(a['protein_g']) ?? 0;
          final double protB = _asDouble(b['protein_g']) ?? 0;
          final double scoreA =
              (currentTarget.calories - calA) + (protA - currentTarget.proteinGrams) * 12;
          final double scoreB =
              (currentTarget.calories - calB) + (protB - currentTarget.proteinGrams) * 12;
          return scoreB.compareTo(scoreA);
        });

      final List<FoodAlternative> swaps = <FoodAlternative>[];
      for (int idx = 0; idx < candidates.length && idx < 5; idx++) {
        final Map<String, dynamic> row = candidates[idx];
        final String enTitle = (row['title'] as String?) ?? 'Smart Swap';
        final String arTitle = (row['title_ar'] as String?)?.trim() ?? '';
        final String title = (isAr && arTitle.isNotEmpty) ? arTitle : enTitle;
        final int cal = _asInt(row['calories']) ?? 350;
        final int prot = (_asDouble(row['protein_g']) ?? 20).round();
        final int carbs = (_asDouble(row['carbs_g']) ?? 25).round();
        final int fat = (_asDouble(row['fat_g']) ?? 12).round();

        final int calDiff = cal - currentTarget.calories;
        final int protDiff = prot - currentTarget.proteinGrams;
        final int carbsDiff = carbs - currentTarget.carbsGrams;
        final int fatDiff = fat - currentTarget.fatGrams;
        final int saved = (currentTarget.calories - cal).clamp(0, 1500);
        final int density = cal > 0 ? ((prot * 400) / cal).round() : 0;
        final int matchPct = (84 + (saved ~/ 40) + (protDiff > 0 ? 4 : 0)).clamp(78, 98);

        final String slot = (row['slot_type'] as String?) ?? 'lunch';
        final String insight = isAr
            ? 'يوفر $saved سعرة حرارية مقارنة بـ ${currentTarget.title}${protDiff > 0 ? ' مع +$protDiff جم بروتين إضافي للشبع' : ' مع خفض الدهون والكربوهيدرات'}.'
            : 'Saves $saved kcal vs ${currentTarget.title}${protDiff > 0 ? ' while adding +${protDiff}g lean protein for fullness' : ' with lighter carbs and fats'}.';

        swaps.add(
          FoodAlternative(
            title: title,
            description:
                (row['description'] as String?)?.trim().isNotEmpty == true
                    ? (row['description'] as String).trim()
                    : (isAr ? 'بديل معتمد من SEHATI' : 'Verified SEHATI Meal'),
            imagePath: _imageForCatalogMeal(row, _slotFromDb(slot)),
            calories: cal,
            protein: prot,
            carbs: carbs,
            fat: fat,
            match: matchPct,
            calorieDifference: calDiff,
            proteinDifference: protDiff,
            carbsDifference: carbsDiff,
            fatDifference: fatDiff,
            insight: insight,
            badge: idx == 0
                ? (isAr ? 'أفضل بديل' : 'Top Goal Fit')
                : (prot >= 25
                    ? (isAr ? 'بروتين عالي' : 'High Protein')
                    : (isAr ? 'أقل سعرات' : 'Lighter Choice')),
            proteinDensity: density,
          ),
        );
      }

      return (
        currentTarget: currentTarget,
        switchableTargets: targets,
        alternatives: swaps.isEmpty
            ? HealthTrackingMockData.foodAlternatives
            : swaps,
      );
    } catch (error) {
      debugPrint('Failed to load healthy swaps context: $error');
      const SwapTargetMeal fallbackTarget = SwapTargetMeal(
        title: 'Creamy Alfredo Fettuccine Pasta',
        subtitle: 'Standard Serving • High saturated fat',
        calories: 840,
        proteinGrams: 18,
        carbsGrams: 86,
        fatGrams: 48,
      );
      return (
        currentTarget: overrideTarget ?? fallbackTarget,
        switchableTargets: const <SwapTargetMeal>[fallbackTarget],
        alternatives: HealthTrackingMockData.foodAlternatives,
      );
    }
  }

  /// Fetches ranked healthy alternatives (delegating to [fetchHealthySwapsContext]).
  static Future<List<FoodAlternative>> fetchHealthyAlternatives() async {
    final res = await fetchHealthySwapsContext();
    return res.alternatives;
  }

  /// Logs a chosen [FoodAlternative] into `public.food_logs`.
  static Future<void> logAlternativeToDiary(FoodAlternative item) async {
    await DailyTrackingRepository.addFoodLog(
      LoggedFoodEntry(
        id: 'swap_${DateTime.now().microsecondsSinceEpoch}',
        name: item.title,
        servingText: '1 smart swap serving',
        servingGrams: 320,
        baseCalories: item.calories,
        baseProteinGrams: item.protein.toDouble(),
        baseCarbsGrams: item.carbs.toDouble(),
        baseFatGrams: item.fat.toDouble(),
        mealType: MealType.dinner,
        source: FoodEntrySource.search,
      ),
    );
  }

  // ───────────────────── Screen 18: Weight Prediction ─────────────────────

  /// Runs the on-device ONNX weight prediction model (`weight_model.onnx`) with
  /// live user features (falling back to Edge `weight-predict` or energy-balance)
  /// and persists a snapshot in `public.weight_predictions`.
  static Future<void> recordWeightPredictionSnapshot({
    required double currentWeightKg,
    required double targetWeightKg,
    required int dailyDeficitKcal,
    WeightForecastResult? precomputedForecast,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) return;

    try {
      WeightForecastResult? forecast = precomputedForecast;
      if (forecast == null) {
        final WeightPredictionFeatures features =
            await HealthProgressRepository.fetchWeightPredictionFeatures(
          overrideDeficitKcal: dailyDeficitKcal,
        );
        forecast = await OnDeviceWeightPredictor.predictTrajectory(features);
      }

      double predictedWeight;
      String modelVersion;
      double uncertainty;
      List<dynamic> points;

      if (forecast != null) {
        predictedWeight = forecast.predictedWeightKg;
        modelVersion = forecast.modelVersion;
        uncertainty = forecast.uncertaintyMarginKg;
        points = forecast.trajectoryPoints
            .map((WeightTrajectoryPoint p) => p.toJson())
            .toList(growable: false);
      } else {
        final double weeklyDelta = (dailyDeficitKcal * 7) / 7700.0;
        final double direction = targetWeightKg < currentWeightKg
            ? -1.0
            : (targetWeightKg > currentWeightKg ? 1.0 : 0.0);
        predictedWeight = double.parse(
          (currentWeightKg + direction * weeklyDelta * 4).toStringAsFixed(1),
        );
        modelVersion = 'sehati-energy-balance-v1';
        uncertainty = 0.4;
        points = <Map<String, dynamic>>[
          for (int w = 0; w <= 4; w++)
            <String, dynamic>{
              'week': w,
              'weight_kg': double.parse(
                (currentWeightKg + direction * weeklyDelta * w)
                    .toStringAsFixed(1),
              ),
            },
        ];

        try {
          final FunctionResponse fnResp = await client.functions.invoke(
            'weight-predict',
            body: <String, dynamic>{
              'current_weight_kg': currentWeightKg,
              'target_weight_kg': targetWeightKg,
              'daily_deficit_kcal': dailyDeficitKcal,
            },
          );
          final dynamic data = fnResp.data;
          if (data is Map<String, dynamic> &&
              data['predicted_weight_kg'] != null) {
            predictedWeight =
                _asDouble(data['predicted_weight_kg']) ?? predictedWeight;
            modelVersion =
                (data['model_version'] as String?) ?? modelVersion;
            uncertainty =
                _asDouble(data['uncertainty_margin_kg']) ?? uncertainty;
            if (data['trajectory_points'] is List<dynamic>) {
              points = data['trajectory_points'] as List<dynamic>;
            }
          }
        } catch (error) {
          debugPrint('Edge weight-predict fallback used: $error');
        }
      }

      final DateTime targetDate = DateTime.now().add(const Duration(days: 28));
      await client.from('weight_predictions').insert(<String, dynamic>{
        'user_id': user.id,
        'model_version': modelVersion,
        'horizon_days': 28,
        'start_weight_kg': currentWeightKg,
        'predicted_weight_kg': predictedWeight,
        'uncertainty_margin_kg': uncertainty,
        'daily_deficit_kcal': dailyDeficitKcal,
        'target_date': DailyTrackingRepository.isoDate(targetDate),
        'trajectory_points': points,
      });
    } catch (error) {
      debugPrint('Weight prediction log skipped: $error');
    }
  }

  // ────────────────────── Screen 20: AI Nutrition Coach ──────────────────────

  /// Loads today's live balance context and recent `chat_messages` history.
  static Future<({DailyBalanceContext balance, List<AiChatMessage> messages})>
      fetchCoachSession() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return (
        balance: AiAssistantMockData.initialDailyBalance,
        messages: AiAssistantMockData.initialMessages(),
      );
    }

    try {
      final dash = await DailyTrackingRepository.fetchDashboardState();
      final DailyBalanceContext balance = DailyBalanceContext(
        consumedCalories: dash.caloriesConsumed,
        targetCalories: dash.calorieGoal,
        deficitKcal: dash.caloriesRemaining,
        consumedProteinGrams: dash.proteinConsumedGrams,
        targetProteinGrams: dash.proteinGoalGrams,
        waterLiters: dash.waterLoggedLiters,
        waterGoalLiters: dash.waterGoalLiters,
      );

      final List<dynamic> rows = await client
          .from('chat_messages')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: true)
          .limit(40);

      if (rows.isEmpty) {
        return (
          balance: balance,
          messages: <AiChatMessage>[
            AiChatMessage(
              id: 'welcome_coach',
              sender: ChatSender.coach,
              coachModeBadge: 'SEHATI AI Coach',
              text:
                  'Hi ${dash.userName}! You have ${balance.remainingCalories} kcal and ${balance.remainingProteinGrams}g protein remaining today. Ask me anything about your meals or goals.',
              timestampLabel: 'Now',
            ),
          ],
        );
      }

      final List<AiChatMessage> messages = rows
          .whereType<Map<String, dynamic>>()
          .map((Map<String, dynamic> row) {
        final String senderStr = (row['sender'] as String?) ?? 'assistant';
        final DateTime? created =
            DateTime.tryParse((row['created_at'] as String?) ?? '')?.toLocal();
        return AiChatMessage(
          id: row['id'].toString(),
          sender: senderStr == 'user' ? ChatSender.user : ChatSender.coach,
          text: (row['message_text'] as String?) ?? '',
          timestampLabel: created != null ? _formatTime(created) : 'Recent',
          coachModeBadge:
              senderStr == 'user' ? null : 'SEHATI AI Coach',
          isRead: true,
        );
      }).toList();

      return (balance: balance, messages: messages);
    } catch (error) {
      debugPrint('Failed to load chat history: $error');
      return (
        balance: AiAssistantMockData.initialDailyBalance,
        messages: AiAssistantMockData.initialMessages(),
      );
    }
  }

  /// Sends a user message, persists it to `public.chat_messages`, invokes
  /// `ai-coach` Edge Function (Gemini LLM with calibrated fallback), and saves
  /// the reply.
  static Future<AiChatMessage> sendCoachMessage({
    required String messageText,
    required DailyBalanceContext balance,
    bool isVoice = false,
    List<AiChatMessage> history = const <AiChatMessage>[],
    String language = 'en',
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;

    final Map<String, dynamic> snapshot = <String, dynamic>{
      'consumed_calories': balance.consumedCalories,
      'target_calories': balance.targetCalories,
      'remaining_calories': balance.remainingCalories,
      'consumed_protein_g': balance.consumedProteinGrams,
      'target_protein_g': balance.targetProteinGrams,
      'remaining_protein_g': balance.remainingProteinGrams,
      'water_liters': balance.waterLiters,
      'water_target_liters': balance.waterGoalLiters,
    };

    if (client == null || user == null) {
      return AiAssistantMockData.buildCoachReply(
        userQuery: messageText,
        balance: balance,
      );
    }

    await client.from('chat_messages').insert(<String, dynamic>{
      'user_id': user.id,
      'sender': 'user',
      'input_mode': isVoice ? 'voice' : 'text',
      'message_text': messageText.trim(),
      'context_snapshot': snapshot,
    });

    final List<Map<String, String>> formattedHistory = history
        .where((AiChatMessage m) => m.text.trim().isNotEmpty)
        .take(8)
        .map(
          (AiChatMessage m) => <String, String>{
            'role': m.sender == ChatSender.user ? 'user' : 'model',
            'text': m.text.trim(),
          },
        )
        .toList(growable: false);

    String replyText = '';
    String modeBadge = 'SEHATI AI Coach';
    try {
      final FunctionResponse fnResp = await client.functions.invoke(
        'ai-coach',
        body: <String, dynamic>{
          'action': 'chat',
          'message': messageText.trim(),
          'language': language,
          'history': formattedHistory,
          'context_snapshot': snapshot,
        },
      );
      final dynamic data = fnResp.data;
      if (data is Map<String, dynamic> && data['reply'] != null) {
        replyText = data['reply'].toString();
        if (data['mode'] == 'gemini') {
          modeBadge = 'SEHATI Gemini Coach';
        }
      }
    } catch (error) {
      debugPrint('Edge ai-coach fallback used: $error');
    }

    AiChatMessage? localTemplate;
    if (replyText.trim().isEmpty) {
      localTemplate = AiAssistantMockData.buildCoachReply(
        userQuery: messageText,
        balance: balance,
      );
      replyText = localTemplate.text;
    }

    final Map<String, dynamic> insertedReply = await client
        .from('chat_messages')
        .insert(<String, dynamic>{
          'user_id': user.id,
          'sender': 'assistant',
          'input_mode': 'text',
          'message_text': replyText,
          'context_snapshot': snapshot,
        })
        .select('id')
        .single();

    return AiChatMessage(
      id: insertedReply['id'].toString(),
      sender: ChatSender.coach,
      coachModeBadge: modeBadge,
      text: replyText,
      timestampLabel: 'Just now',
      metabolicBreakdown: localTemplate?.metabolicBreakdown,
      recipeRecommendation: localTemplate?.recipeRecommendation,
    );
  }

  /// Sends recorded WAV/audio bytes to `ai-coach` (`action: 'stt'`) backed by
  /// Deepgram Speech-to-Text. Returns the recognized transcript, or `null`.
  static Future<String?> transcribeVoiceAudio(
    Uint8List audioBytes, {
    String mimeType = 'audio/wav',
    String language = 'en',
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null || audioBytes.isEmpty) return null;

    try {
      final FunctionResponse fnResp = await client.functions.invoke(
        'ai-coach',
        body: <String, dynamic>{
          'action': 'stt',
          'audio_base64': base64Encode(audioBytes),
          'mime_type': mimeType,
          'language': language,
        },
      );
      final dynamic data = fnResp.data;
      if (data is Map<String, dynamic> && data['transcript'] != null) {
        final String text = data['transcript'].toString().trim();
        return text.isEmpty ? null : text;
      }
    } catch (error) {
      debugPrint('Voice STT skipped: $error');
    }
    return null;
  }

  /// Requests Deepgram Aura TTS MP3 audio from `ai-coach` (`action: 'tts'`).
  static Future<Uint8List?> synthesizeCoachSpeech(String text) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null || text.trim().isEmpty) return null;

    try {
      final FunctionResponse fnResp = await client.functions.invoke(
        'ai-coach',
        body: <String, dynamic>{
          'action': 'tts',
          'text': text.trim(),
        },
      );
      final dynamic data = fnResp.data;
      if (data is Map<String, dynamic> && data['audio_base64'] is String) {
        return base64Decode(data['audio_base64'] as String);
      }
    } catch (error) {
      debugPrint('Voice TTS skipped: $error');
    }
    return null;
  }

  /// Logs a coach-recommended recipe to `public.food_logs`.
  static Future<void> logCoachRecipeToDiary(RecipeRecommendation recipe) async {
    await DailyTrackingRepository.addFoodLog(
      LoggedFoodEntry(
        id: recipe.id,
        name: recipe.title,
        servingText: '1 AI Coach recipe',
        servingGrams: 340,
        baseCalories: recipe.calories,
        baseProteinGrams: recipe.proteinGrams.toDouble(),
        baseCarbsGrams: ((recipe.calories * 0.35) / 4).roundToDouble(),
        baseFatGrams: ((recipe.calories * 0.25) / 9).roundToDouble(),
        mealType: MealType.dinner,
        source: FoodEntrySource.search,
      ),
    );
  }

  // ──────────────────────── Screen 21: Notifications ────────────────────────

  /// Fetches live notifications from `public.notifications`, returning starter
  /// notifications synced with the user's current streak/hydration when empty.
  static Future<List<NotificationItem>> fetchNotifications() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return AiAssistantMockData.initialNotifications();
    }

    try {
      final List<dynamic> rows = await client
          .from('notifications')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(20);

      if (rows.isEmpty) {
        final dash = await DailyTrackingRepository.fetchDashboardState();
        return <NotificationItem>[
          NotificationItem(
            id: 'live_hydration',
            title: 'Hydration Reminder',
            timestampLabel: 'Today',
            category: NotificationCategory.hydration,
            waterCurrentLiters: dash.waterLoggedLiters,
            waterGoalLiters: dash.waterGoalLiters,
            badgeLabel: '${dash.waterLoggedLiters.toStringAsFixed(1)}L / ${dash.waterGoalLiters.toStringAsFixed(1)}L',
          ),
          NotificationItem(
            id: 'live_dinner',
            title: 'Log Your Next Meal',
            timestampLabel: 'Today',
            category: NotificationCategory.mealReminder,
            targetKcal: dash.calorieGoal,
            consumedKcal: dash.caloriesConsumed,
            remainingKcal: dash.caloriesRemaining,
            streakDays: dash.streakDays,
            badgeLabel: '${dash.caloriesRemaining} kcal left',
          ),
        ];
      }

      return rows.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
        final String catStr = (row['category'] as String?) ?? 'ai_insight';
        final NotificationCategory category = switch (catStr) {
          'meal_reminder' => NotificationCategory.mealReminder,
          'hydration' => NotificationCategory.hydration,
          _ => NotificationCategory.aiInsight,
        };
        final DateTime? created =
            DateTime.tryParse((row['created_at'] as String?) ?? '')?.toLocal();

        return NotificationItem(
          id: row['id'].toString(),
          title: (row['title'] as String?) ?? 'SEHATI Reminder',
          timestampLabel: created != null ? _formatTime(created) : 'Recent',
          category: category,
          isUnread: !((row['is_read'] as bool?) ?? false),
          isSnoozed: (row['is_snoozed'] as bool?) ?? false,
          insightSummary: row['body'] as String?,
        );
      }).toList();
    } catch (error) {
      debugPrint('Failed to fetch notifications: $error');
      return AiAssistantMockData.initialNotifications();
    }
  }

  /// Deletes the user's conversation history in `public.chat_messages`.
  static Future<void> clearCoachHistory() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) return;
    await client.from('chat_messages').delete().eq('user_id', user.id);
  }

  /// Computes the user's real 7-day logging streak from `user_profiles` and
  /// `daily_nutrition_summaries` for Screen 21.
  static Future<({int streakDays, List<StreakDayStatus> days})>
      fetchWeeklyStreakProgress() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return (
        streakDays: 12,
        days: AiAssistantMockData.weeklyStreakDays,
      );
    }

    try {
      final DateTime now = DateTime.now();
      final DateTime start = DateTime(now.year, now.month, now.day)
          .subtract(const Duration(days: 6));
      final String startIso = DailyTrackingRepository.isoDate(start);

      final List<dynamic> fetched = await Future.wait<dynamic>(<Future<dynamic>>[
        client
            .from('user_profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle(),
        client
            .from('food_logs')
            .select('logged_date, calories')
            .eq('user_id', user.id)
            .gte('logged_date', startIso),
      ]);

      final Map<String, dynamic>? prof = fetched[0] as Map<String, dynamic>?;
      final List<dynamic> logRows = fetched[1] as List<dynamic>;
      final Set<String> loggedDates = <String>{};
      for (final dynamic raw in logRows) {
        if (raw is Map<String, dynamic>) {
          final String? date = raw['logged_date'] as String?;
          final int cal = _asInt(raw['calories']) ?? 0;
          if (date != null && cal > 0) {
            loggedDates.add(date);
          }
        }
      }

      const List<String> initials = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];
      final List<StreakDayStatus> days = List<StreakDayStatus>.generate(7, (int i) {
        final DateTime d = start.add(Duration(days: i));
        final String iso = DailyTrackingRepository.isoDate(d);
        return StreakDayStatus(
          dayLabel: initials[d.weekday - 1],
          isCompleted: loggedDates.contains(iso),
          isToday: i == 6,
        );
      });

      final int storedStreak = _asInt(prof?['streak_days']) ?? 0;
      final int streakDays =
          storedStreak > 0 ? storedStreak : loggedDates.length;

      return (streakDays: streakDays, days: days);
    } catch (error) {
      debugPrint('Failed to load streak momentum: $error');
      return (
        streakDays: 0,
        days: AiAssistantMockData.weeklyStreakDays,
      );
    }
  }

  /// Marks all user notifications as read in `public.notifications`.
  static Future<void> markAllNotificationsRead() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) return;

    await client
        .from('notifications')
        .update(<String, dynamic>{'is_read': true})
        .eq('user_id', user.id)
        .eq('is_read', false);
  }

  /// Updates read / snooze flags for a single `public.notifications` row.
  static Future<void> updateNotificationState(
    String id, {
    bool? isRead,
    bool? isSnoozed,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final int? dbId = int.tryParse(id);
    if (client == null || dbId == null) return;

    await client.from('notifications').update(<String, dynamic>{
      'is_read': ?isRead,
      'is_snoozed': ?isSnoozed,
    }).eq('id', dbId);
  }

  static PlannedMeal _plannedMealFromCatalogRow(Map<String, dynamic> row) {
    final int? mealId = _asInt(row['id']);
    final MealSlotType slot = _slotFromDb(row['slot_type'] as String?);
    final bool isAr = AppLocaleController.isArabic;
    final String enTitle = (row['title'] as String?) ?? 'SEHATI Meal';
    final String arTitle = (row['title_ar'] as String?)?.trim() ?? '';
    final String title = (isAr && arTitle.isNotEmpty) ? arTitle : enTitle;
    final int calories = _asInt(row['calories']) ?? 350;
    final int protein = (_asDouble(row['protein_g']) ?? 15).round();
    final int carbs = (_asDouble(row['carbs_g']) ?? 30).round();
    final int fat = (_asDouble(row['fat_g']) ?? 12).round();
    final int prepMins = _asInt(row['prep_time_minutes']) ?? 15;
    final int servingG = _asInt(row['serving_grams']) ?? 250;
    final String desc = (row['description'] as String?)?.trim() ?? '';

    final bool isHighProtein = protein >= 25;
    final String badge = isHighProtein
        ? (isAr ? 'بروتين عالي' : 'High Protein')
        : (calories <= 350
            ? (isAr ? 'خفيف' : 'Light')
            : (isAr ? 'متوازن' : 'Balanced'));

    return PlannedMeal(
      id: 'meal_${mealId ?? enTitle.hashCode}',
      mealId: mealId,
      slotType: slot,
      slotLabel: _slotLabel(slot),
      timeLabel: switch (slot) {
        MealSlotType.breakfast => '8:00 AM',
        MealSlotType.lunch => '1:30 PM',
        MealSlotType.snack => '4:30 PM',
        MealSlotType.dinner => '8:00 PM',
      },
      title: title,
      ingredientsSummary: desc.isNotEmpty
          ? desc
          : '${servingG}g • ${protein}g P • ${carbs}g C • ${fat}g F',
      calories: calories,
      proteinGrams: protein,
      carbsGrams: carbs,
      fatGrams: fat,
      badgeLabel: badge,
      badgeTone:
          isHighProtein ? MealBadgeTone.primary : MealBadgeTone.secondary,
      imagePath: _imageForCatalogMeal(row, slot),
      prepTime: '$prepMins min',
      detailedIngredients: <String>[
        '$title ($servingG g)',
        'Protein: ${protein}g • Carbs: ${carbs}g • Fat: ${fat}g',
      ],
    );
  }

  static List<MealPlanDay> _buildRollingWeekScaffold() {
    final List<MealPlanDay> template =
        NutritionPlannerMockData.createInitialMealPlanDays();
    final DateTime now = DateTime.now();
    const List<String> shortDays = <String>[
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];
    const List<String> fullDays = <String>[
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return List<MealPlanDay>.generate(7, (int i) {
      final DateTime day = now.add(Duration(days: i - 2));
      final String dayShort = shortDays[day.weekday - 1];
      final String fullDay = fullDays[day.weekday - 1];
      final String month = months[day.month - 1];
      final String meta = i == 2
          ? 'Today, $month ${day.day} • $fullDay'
          : '$month ${day.day} • $fullDay';
      return MealPlanDay(
        id: '${day.year}_${day.month}_${day.day}',
        dayShort: dayShort,
        dayNumber: '${day.day}',
        weekDayMeta: meta,
        planTitle: template[i % template.length].planTitle,
        targetCalories: template[i % template.length].targetCalories,
        carbsPercent: template[i % template.length].carbsPercent,
        proteinPercent: template[i % template.length].proteinPercent,
        fatPercent: template[i % template.length].fatPercent,
        targetCarbsGrams: template[i % template.length].targetCarbsGrams,
        targetProteinGrams: template[i % template.length].targetProteinGrams,
        targetFatGrams: template[i % template.length].targetFatGrams,
        meals: template[i % template.length].meals,
      );
    });
  }

  static List<PlannedMeal> _pickBalancedMealsForDay({
    required Map<MealSlotType, List<PlannedMeal>> bySlot,
    required int dayIndex,
    required int targetCalories,
    required String presetId,
  }) {
    const Map<MealSlotType, double> slotRatio = <MealSlotType, double>{
      MealSlotType.breakfast: 0.25,
      MealSlotType.lunch: 0.35,
      MealSlotType.snack: 0.15,
      MealSlotType.dinner: 0.25,
    };

    final List<PlannedMeal> chosen = <PlannedMeal>[];
    for (final MealSlotType slot in MealSlotType.values) {
      final List<PlannedMeal> pool = List<PlannedMeal>.of(
        bySlot[slot] ?? const <PlannedMeal>[],
      );
      if (pool.isEmpty) continue;
      final int slotTarget = (targetCalories * (slotRatio[slot] ?? 0.25)).round();

      pool.sort((PlannedMeal a, PlannedMeal b) {
        if (presetId == 'high_protein') {
          final int protDiff = b.proteinGrams.compareTo(a.proteinGrams);
          if (protDiff != 0) return protDiff;
        } else if (presetId == 'low_carb') {
          final int carbDiff = a.carbsGrams.compareTo(b.carbsGrams);
          if (carbDiff != 0) return carbDiff;
        }
        return (a.calories - slotTarget).abs().compareTo(
              (b.calories - slotTarget).abs(),
            );
      });

      final int pickIdx = dayIndex % (pool.length.clamp(1, 3));
      chosen.add(pool[pickIdx].copyWith(isAddedToDiary: false));
    }
    return chosen;
  }

  static String _imageForCatalogMeal(
    Map<String, dynamic> row,
    MealSlotType slot,
  ) {
    final String? dbImageUrl = (row['image_url'] as String?)?.trim();
    if (dbImageUrl != null && dbImageUrl.isNotEmpty) {
      return dbImageUrl;
    }

    final String label =
        ((row['model_label'] as String?) ?? '').trim().toLowerCase();
    final String title = ((row['title'] as String?) ?? '').trim().toLowerCase();
    final String key = '$label $title';

    if (key.contains('shakshuka')) {
      return 'assets/images/nutrition_planner/shakshuka.jpg';
    }
    if (key.contains('feteer')) {
      return 'assets/images/nutrition_planner/feteer_meshaltet.jpg';
    }
    if (key.contains('ful_medames') || key.contains('ful medames')) {
      return 'assets/images/ai_assistant/dinner_bowl_thumb.jpg';
    }
    if (key.contains('taameya') || key.contains('falafel')) {
      return 'assets/images/food_diary/hass_avocado.jpg';
    }
    if (key.contains('oatmeal') || key.contains('chia')) {
      return 'assets/images/dashboard/meal_oatmeal_bowl.jpg';
    }
    if (key.contains('avocado') || key.contains('poached egg')) {
      return NutritionPlannerMockData.avocadoEggToastImage;
    }
    if (key.contains('hamam') || key.contains('pigeon')) {
      return 'assets/images/nutrition_planner/hamam_mahshi.jpg';
    }
    if (key.contains('kofta')) {
      return 'assets/images/nutrition_planner/kofta.jpg';
    }
    if (key.contains('shorbet_ads') || key.contains('lentil')) {
      return 'assets/images/nutrition_planner/shorbet_ads.jpg';
    }
    if (key.contains('kebda') || key.contains('liver')) {
      return 'assets/images/food_diary/grilled_chicken_breast.jpg';
    }
    if (key.contains('samak') || key.contains('fish') || key.contains('renga')) {
      return 'assets/images/health_tracking/grilled_salmon.jpg';
    }
    if (key.contains('mediterranean salmon')) {
      return NutritionPlannerMockData.mediterraneanSalmonImage;
    }
    if (key.contains('salmon')) {
      return NutritionPlannerMockData.searedSalmonBowlImage;
    }
    if (key.contains('koshari')) {
      return 'assets/images/nutrition_planner/koshari.jpg';
    }
    if (key.contains('molokhia')) {
      return 'assets/images/nutrition_planner/seared_salmon_bowl.jpg';
    }
    if (key.contains('macaroni') || key.contains('bechamel')) {
      return 'assets/images/health_tracking/chicken_spaghetti.jpg';
    }
    if (key.contains('bamia') || key.contains('okra')) {
      return 'assets/images/dashboard/meal_quinoa_chicken.jpg';
    }
    if (key.contains('fatta')) {
      return 'assets/images/food_scanner/grilled_chicken_quinoa_bowl.jpg';
    }
    if (key.contains('hawawshi')) {
      return 'assets/images/food_diary/steamed_jasmine_rice.jpg';
    }
    if (key.contains('mahshi_koromb') || key.contains('cabbage')) {
      return 'assets/images/food_scanner/mediterranean_salmon_salad.jpg';
    }
    if (key.contains('warak') || key.contains('grape')) {
      return 'assets/images/ai_assistant/lemon_herb_salmon.jpg';
    }
    if (key.contains('moussaka')) {
      return 'assets/images/food_diary/chicken_quinoa_bowl.jpg';
    }
    if (key.contains('chicken')) {
      return NutritionPlannerMockData.herbChickenBroccoliImage;
    }
    if (key.contains('basbousa')) {
      return 'assets/images/nutrition_planner/basbousa.jpg';
    }
    if (key.contains('hommos') || key.contains('chickpea')) {
      return 'assets/images/nutrition_planner/shorbet_ads.jpg';
    }
    if (key.contains('roz_be_laban') || key.contains('rice pudding')) {
      return 'assets/images/food_diary/greek_yogurt.jpg';
    }
    if (key.contains('qatayef')) {
      return 'assets/images/dashboard/meal_greek_yogurt.jpg';
    }
    if (key.contains('zalabia')) {
      return 'assets/images/nutrition_planner/feteer_meshaltet.jpg';
    }
    if (key.contains('yogurt') || key.contains('walnut')) {
      return 'assets/images/food_diary/greek_yogurt_walnuts.jpg';
    }
    if (key.contains('berries') || key.contains('skyr')) {
      return NutritionPlannerMockData.mixedBerriesSkyrImage;
    }
    return _imageForSlot(slot);
  }

  static String _imageForSlot(MealSlotType slot) => switch (slot) {
        MealSlotType.breakfast => NutritionPlannerMockData.avocadoEggToastImage,
        MealSlotType.lunch => NutritionPlannerMockData.herbChickenBroccoliImage,
        MealSlotType.snack => NutritionPlannerMockData.mixedBerriesSkyrImage,
        MealSlotType.dinner => NutritionPlannerMockData.mediterraneanSalmonImage,
      };

  static PlannedMeal _templateMealFor(MealSlotType slot) {
    final List<PlannedMeal> dayMeals =
        NutritionPlannerMockData.createInitialMealPlanDays().first.meals;
    for (final PlannedMeal meal in dayMeals) {
      if (meal.slotType == slot) return meal;
    }
    return dayMeals.first;
  }

  static String _slotToDb(MealSlotType slot) => switch (slot) {
        MealSlotType.breakfast => 'breakfast',
        MealSlotType.lunch => 'lunch',
        MealSlotType.snack => 'snack',
        MealSlotType.dinner => 'dinner',
      };

  static MealSlotType _slotFromDb(String? value) => switch (value) {
        'breakfast' => MealSlotType.breakfast,
        'snack' => MealSlotType.snack,
        'dinner' => MealSlotType.dinner,
        _ => MealSlotType.lunch,
      };

  static String _slotLabel(MealSlotType slot) => switch (slot) {
        MealSlotType.breakfast => 'Breakfast',
        MealSlotType.lunch => 'Lunch',
        MealSlotType.snack => 'Snack',
        MealSlotType.dinner => 'Dinner',
      };

  static MealType _diarySlotFromPlanner(MealSlotType slot) => switch (slot) {
        MealSlotType.breakfast => MealType.breakfast,
        MealSlotType.lunch => MealType.lunch,
        MealSlotType.snack => MealType.snack,
        MealSlotType.dinner => MealType.dinner,
      };

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static String _formatTime(DateTime dt) {
    final int h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final String m = dt.minute.toString().padLeft(2, '0');
    final String suffix = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $suffix';
  }
}
