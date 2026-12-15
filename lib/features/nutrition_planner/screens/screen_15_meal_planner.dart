import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/planner_and_assistant_repository.dart';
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
  Map<MealSlotType, List<PlannedMeal>> _catalogBySlot =
      NutritionPlannerMockData.swapAlternativesBySlot;
  int _selectedDayIndex = 2; // Today by default.
  int _regenRotation = 0;
  late bool _isInitialLoading;

  @override
  void initState() {
    super.initState();
    _days = NutritionPlannerMockData.createInitialMealPlanDays();
    _isInitialLoading =
        SupabaseService.isInitialized && AuthRepository.currentUser != null;
    _loadLivePlan();
  }

  Future<void> _loadLivePlan() async {
    if (!SupabaseService.isInitialized || AuthRepository.currentUser == null) {
      if (_isInitialLoading && mounted) {
        setState(() => _isInitialLoading = false);
      }
      return;
    }
    try {
      final List<dynamic> loaded = await Future.wait<dynamic>(<Future<dynamic>>[
        PlannerAndAssistantRepository.fetchMealPlanDays(),
        PlannerAndAssistantRepository.fetchPublicMealsBySlot(),
      ]);
      final List<MealPlanDay> liveDays = loaded[0] as List<MealPlanDay>;
      final Map<MealSlotType, List<PlannedMeal>> liveCatalog =
          loaded[1] as Map<MealSlotType, List<PlannedMeal>>;
      if (!mounted) return;
      setState(() {
        if (liveDays.isNotEmpty) {
          _days = liveDays;
          if (_selectedDayIndex >= _days.length) {
            _selectedDayIndex = _days.length - 1;
          }
        }
        _catalogBySlot = liveCatalog;
        _isInitialLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isInitialLoading = false);
    }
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
        _catalogBySlot[currentMeal.slotType] ??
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
      updatedMeals[mealIndex] = chosen.copyWith(
        id: currentMeal.id,
        isAddedToDiary: false,
      );
      _days[_selectedDayIndex] = _currentDay.copyWith(meals: updatedMeals);
    });

    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
      await PlannerAndAssistantRepository.swapMealPlanItem(
        itemId: currentMeal.id,
        chosen: chosen,
      );
    }

    if (!mounted) return;
    _showSnackBar('Swapped ${currentMeal.slotLabel} to ${chosen.title}.');
  }

  Future<void> _handleToggleMealDiary(int mealIndex) async {
    final PlannedMeal currentMeal = _currentDay.meals[mealIndex];
    final bool nextAdded = !currentMeal.isAddedToDiary;

    setState(() {
      final List<PlannedMeal> updatedMeals =
          List<PlannedMeal>.of(_currentDay.meals);
      updatedMeals[mealIndex] = currentMeal.copyWith(isAddedToDiary: nextAdded);
      _days[_selectedDayIndex] = _currentDay.copyWith(meals: updatedMeals);
    });

    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
      try {
        await PlannerAndAssistantRepository.logPlannedMealToDiary(
          currentMeal,
          isAdded: nextAdded,
        );
      } catch (error) {
        if (!mounted) return;
        _showSnackBar(AuthRepository.friendlyErrorMessage(error));
        return;
      }
    }

    if (!mounted) return;
    if (nextAdded) {
      widget.onAddMealToDiary?.call(_currentDay.meals[mealIndex]);
      _showSnackBar('${currentMeal.title} added to Food Diary.');
    } else {
      _showSnackBar('${currentMeal.title} removed from diary selection.');
    }
  }

  Future<void> _handleAddAllToDiary() async {
    final List<PlannedMeal> toAdd = _currentDay.meals
        .where((PlannedMeal m) => !m.isAddedToDiary)
        .toList();
    setState(() {
      final List<PlannedMeal> updatedMeals = _currentDay.meals
          .map((PlannedMeal m) => m.copyWith(isAddedToDiary: true))
          .toList();
      _days[_selectedDayIndex] = _currentDay.copyWith(meals: updatedMeals);
    });

    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
      for (final PlannedMeal meal in toAdd) {
        await PlannerAndAssistantRepository.logPlannedMealToDiary(
          meal,
          isAdded: true,
        );
      }
    }

    if (!mounted) return;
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

    _regenRotation++;
    final List<PlannedMeal> rotatedMeals =
        await PlannerAndAssistantRepository.regenerateMealPlanDay(
      dayIndex: _selectedDayIndex,
      targetCalories: target,
      preset: preset,
      rotationSeed: _regenRotation,
    );
    if (!mounted) return;

    setState(() {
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
      context.tr(
        'Regenerated ${_currentDay.dayShort} ${_currentDay.dayNumber} plan (${preset.label} • $target kcal).',
        'تم توليد خطة ${_currentDay.dayShort} ${_currentDay.dayNumber} (${preset.label} • $target سعرة).',
      ),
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
          _showSnackBar(
            context.tr('Opening Nutrition Details...', 'جاري فتح تفاصيل التغذية...'),
          );
        }
      },
      onResetPlan: () async {
        final List<MealPlanDay> freshDays =
            await PlannerAndAssistantRepository.resetMealPlanFromCatalog();
        if (!mounted) return;
        setState(() {
          _days = freshDays;
        });
        _showSnackBar(
          context.tr(
            'Meal planner regenerated from verified SEHATI meals.',
            'تمت إعادة ضبط مخطط الوجبات من قاعدة وجبات SEHATI.',
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final MealPlanDay currentDay = _currentDay;
    final bool allAdded =
        currentDay.meals.every((PlannedMeal meal) => meal.isAddedToDiary);

    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            NutritionPlannerHeader(
              title: context.tr('Meal Planner', 'مخطط الوجبات'),
              onBack: widget.onBack,
              actions: <Widget>[
                IconButton(
                  onPressed: _openOptionsSheet,
                  icon: Icon(
                    Icons.more_vert_rounded,
                    size: 22,
                    color: colors.onSurfaceVariant,
                  ),
                  tooltip: context.tr('Planner options', 'خيارات المخطط'),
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
              child: _isInitialLoading
                  ? const Center(child: CircularProgressIndicator())
                  : CustomScrollView(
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
                                  ? context.tr('Remove from Diary', 'إزالة من اليوميات')
                                  : context.tr('Add to Diary', 'إضافة لليوميات'),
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
