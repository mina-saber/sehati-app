import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../data/nutrition_planner_mock_data.dart';
import '../data/nutrition_planner_models.dart';
import '../widgets/ai_plan_banner_card.dart';
import '../widgets/day_selector_strip.dart';
import '../widgets/meal_planner_bottom_bar.dart';
import '../widgets/nutrition_planner_header.dart';
import '../widgets/nutrition_planner_sheets.dart';
import '../widgets/planned_meal_card.dart';

/// Screen 15: Meal Planner.
///
/// Displays the weekly day strip, AI-tailored macro split banner,
/// daily meal cards with swap & diary logging actions, and a pinned
/// bottom summary bar with `Regenerate` and `Add All to Diary`.
class Screen15MealPlanner extends StatefulWidget {
  const Screen15MealPlanner({
    super.key,
    this.onBack,
    this.onProfileTap,
    this.onOpenNutritionDetails,
    this.onAddMealToDiary,
    this.onAddAllToDiary,
  });

  final VoidCallback? onBack;
  final VoidCallback? onProfileTap;
  final VoidCallback? onOpenNutritionDetails;
  final ValueChanged<PlannedMeal>? onAddMealToDiary;
  final ValueChanged<List<PlannedMeal>>? onAddAllToDiary;

  @override
  State<Screen15MealPlanner> createState() => _Screen15MealPlannerState();
}

class _Screen15MealPlannerState extends State<Screen15MealPlanner> {
  late List<MealPlanDay> _days;
  int _selectedDayIndex = 2; // Wed 24 by default.

  @override
  void initState() {
    super.initState();
    _days = NutritionPlannerMockData.createInitialMealPlanDays();
  }

  MealPlanDay get _currentDay => _days[_selectedDayIndex];

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleSwapMeal(int mealIndex) async {
    final PlannedMeal currentMeal = _currentDay.meals[mealIndex];
    final List<PlannedMeal> alternatives =
        NutritionPlannerMockData.swapAlternativesBySlot[currentMeal.slotType] ??
            <PlannedMeal>[currentMeal];

    final PlannedMeal? chosen = await NutritionPlannerSheets.showSwapMealSheet(
      context: context,
      currentMeal: currentMeal,
      alternatives: alternatives,
    );

    if (chosen == null || chosen.id == currentMeal.id) return;

    setState(() {
      final List<PlannedMeal> updatedMeals =
          List<PlannedMeal>.of(_currentDay.meals);
      updatedMeals[mealIndex] = chosen.copyWith(isAddedToDiary: false);
      _days[_selectedDayIndex] = _currentDay.copyWith(meals: updatedMeals);
    });

    _showSnackBar('Swapped ${currentMeal.slotLabel} to ${chosen.title}.');
  }

  void _handleToggleMealDiary(int mealIndex) {
    final PlannedMeal currentMeal = _currentDay.meals[mealIndex];
    final bool nextAdded = !currentMeal.isAddedToDiary;

    setState(() {
      final List<PlannedMeal> updatedMeals =
          List<PlannedMeal>.of(_currentDay.meals);
      updatedMeals[mealIndex] = currentMeal.copyWith(isAddedToDiary: nextAdded);
      _days[_selectedDayIndex] = _currentDay.copyWith(meals: updatedMeals);
    });

    if (nextAdded) {
      widget.onAddMealToDiary?.call(_currentDay.meals[mealIndex]);
      _showSnackBar('${currentMeal.title} added to Food Diary.');
    } else {
      _showSnackBar('${currentMeal.title} removed from diary selection.');
    }
  }

  void _handleAddAllToDiary() {
    setState(() {
      final List<PlannedMeal> updatedMeals = _currentDay.meals
          .map((PlannedMeal m) => m.copyWith(isAddedToDiary: true))
          .toList();
      _days[_selectedDayIndex] = _currentDay.copyWith(meals: updatedMeals);
    });

    widget.onAddAllToDiary?.call(_currentDay.meals);
    _showSnackBar(
      'All ${_currentDay.meals.length} meals (${_currentDay.plannedCalories} kcal) added to Food Diary.',
    );
  }

  Future<void> _handleRegeneratePlan() async {
    final ({int targetCalories, DietaryPlanPreset preset})? result =
        await NutritionPlannerSheets.showRegeneratePlanSheet(
      context: context,
      initialCalories: _currentDay.targetCalories,
      presets: NutritionPlannerMockData.dietaryPresets,
    );

    if (result == null) return;

    final int target = result.targetCalories;
    final DietaryPlanPreset preset = result.preset;
    final int carbsGrams = ((target * preset.carbsPercent / 100) / 4).round();
    final int proteinGrams =
        ((target * preset.proteinPercent / 100) / 4).round();
    final int fatGrams = ((target * preset.fatPercent / 100) / 9).round();

    setState(() {
      final List<PlannedMeal> rotatedMeals = _currentDay.meals.map((
        PlannedMeal meal,
      ) {
        final List<PlannedMeal> options =
            NutritionPlannerMockData.swapAlternativesBySlot[meal.slotType] ??
                <PlannedMeal>[meal];
        final PlannedMeal nextOption = options.firstWhere(
          (PlannedMeal opt) => opt.id != meal.id,
          orElse: () => meal,
        );
        return nextOption.copyWith(isAddedToDiary: false);
      }).toList();

      _days[_selectedDayIndex] = _currentDay.copyWith(
        planTitle: '${preset.label} Plan',
        targetCalories: target,
        carbsPercent: preset.carbsPercent,
        proteinPercent: preset.proteinPercent,
        fatPercent: preset.fatPercent,
        targetCarbsGrams: carbsGrams,
        targetProteinGrams: proteinGrams,
        targetFatGrams: fatGrams,
        meals: rotatedMeals,
      );
    });

    _showSnackBar(
      'Regenerated ${_currentDay.dayShort} ${_currentDay.dayNumber} plan (${preset.label} • $target kcal).',
    );
  }

  void _openOptionsSheet() {
    NutritionPlannerSheets.showPlannerOptionsSheet(
      context: context,
      onAdjustTargets: _handleRegeneratePlan,
      onOpenNutritionDetails: () {
        if (widget.onOpenNutritionDetails != null) {
          widget.onOpenNutritionDetails!();
        } else {
          _showSnackBar('Opening Nutrition Details...');
        }
      },
      onResetPlan: () {
        setState(() {
          _days = NutritionPlannerMockData.createInitialMealPlanDays();
        });
        _showSnackBar('Meal planner restored to default AI plan.');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final MealPlanDay currentDay = _currentDay;
    final bool allAdded =
        currentDay.meals.every((PlannedMeal meal) => meal.isAddedToDiary);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            NutritionPlannerHeader(
              title: 'Meal Planner',
              onBack: widget.onBack,
              actions: <Widget>[
                IconButton(
                  onPressed: _openOptionsSheet,
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    size: 22,
                    color: AppColors.textSecondary,
                  ),
                  tooltip: 'Planner options',
                ),
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.space8),
                  child: GestureDetector(
                    onTap: () {
                      if (widget.onProfileTap != null) {
                        widget.onProfileTap!();
                      } else {
                        _showSnackBar('Profile shortcut tapped.');
                      }
                    },
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_outline_rounded,
                        color: AppColors.onPrimary,
                        size: 19,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: CustomScrollView(
                slivers: <Widget>[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.space8),
                      child: DaySelectorStrip(
                        days: _days,
                        selectedIndex: _selectedDayIndex,
                        onSelectDay: (int index) {
                          setState(() => _selectedDayIndex = index);
                        },
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenMargin,
                      AppSpacing.space8,
                      AppSpacing.screenMargin,
                      AppSpacing.space16,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: AiPlanBannerCard(day: currentDay),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenMargin,
                      0,
                      AppSpacing.screenMargin,
                      AppSpacing.space24,
                    ),
                    sliver: SliverList.separated(
                      itemCount: currentDay.meals.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const SizedBox(height: AppSpacing.space16),
                      itemBuilder: (BuildContext context, int index) {
                        final PlannedMeal meal = currentDay.meals[index];
                        return PlannedMealCard(
                          meal: meal,
                          onSwapTap: () => _handleSwapMeal(index),
                          onAddToDiaryTap: () => _handleToggleMealDiary(index),
                          onCardTap: () {
                            NutritionPlannerSheets.showMealDetailSheet(
                              context: context,
                              title: meal.title,
                              subtitle: '${meal.slotLabel} · ${meal.timeLabel}',
                              imagePath: meal.imagePath,
                              calories: meal.calories,
                              proteinGrams: meal.proteinGrams,
                              carbsGrams: meal.carbsGrams,
                              fatGrams: meal.fatGrams,
                              prepTime: meal.prepTime,
                              ingredients: meal.detailedIngredients,
                              primaryActionLabel: meal.isAddedToDiary
                                  ? 'Remove from Diary'
                                  : 'Add to Diary',
                              onPrimaryAction: () =>
                                  _handleToggleMealDiary(index),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            MealPlannerBottomBar(
              day: currentDay,
              allAdded: allAdded,
              onRegenerateTap: _handleRegeneratePlan,
              onAddAllTap: _handleAddAllToDiary,
            ),
          ],
        ),
      ),
    );
  }
}
