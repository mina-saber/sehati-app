import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/nutrition_planner_models.dart';

/// Collection of interactive modal bottom sheets for Nutrition Planner screens.
abstract final class NutritionPlannerSheets {
  /// Lets the user switch between mock daily nutrition summaries.
  static Future<int?> showDatePickerSheet({
    required BuildContext context,
    required List<NutritionDaySummary> summaries,
    required int selectedIndex,
  }) {
    return showModalBottomSheet<int>(
      context: context,
      builder: (BuildContext sheetContext) {
        final ColorScheme colorScheme = Theme.of(sheetContext).colorScheme;
        final bool isDark = colorScheme.brightness == Brightness.dark;
        final Color secondaryText = isDark
            ? colorScheme.onSurfaceVariant
            : AppColors.textSecondary;
        final Color subtleBorder = isDark
            ? colorScheme.outline
            : AppColors.border;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.space12,
              AppSpacing.screenMargin,
              AppSpacing.space24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const _SheetHandle(),
                const SizedBox(height: AppSpacing.space16),
                Text(
                  sheetContext.tr('Select Date', 'اختر التاريخ'),
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  sheetContext.tr(
                    'Inspect your daily caloric budget and nutrient breakdown.',
                    'راجع ميزانية السعرات اليومية وتفاصيل المغذيات.',
                  ),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: secondaryText,
                  ),
                ),
                const SizedBox(height: AppSpacing.space16),
                for (int i = 0; i < summaries.length; i++) ...<Widget>[
                  SehatiCard(
                    onTap: () => Navigator.of(sheetContext).pop(i),
                    backgroundColor: i == selectedIndex
                        ? AppColors.primaryContainer.withValues(alpha: 0.45)
                        : colorScheme.surface,
                    borderColor: i == selectedIndex
                        ? AppColors.primary
                        : subtleBorder,
                    elevation: SehatiElevationLevel.level0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space16,
                      vertical: AppSpacing.space12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              summaries[i].dateLabel,
                              style: AppTextStyles.titleSmall.copyWith(
                                color: colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${summaries[i].consumedCalories} / ${summaries[i].targetCalories} ${sheetContext.tr('kcal', 'سعرة')} • ${summaries[i].paceStatus}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: secondaryText,
                              ),
                            ),
                          ],
                        ),
                        Icon(
                          i == selectedIndex
                              ? Icons.check_circle_rounded
                              : Icons.chevron_right_rounded,
                          color: i == selectedIndex
                              ? AppColors.primary
                              : secondaryText,
                        ),
                      ],
                    ),
                  ),
                  if (i < summaries.length - 1)
                    const SizedBox(height: AppSpacing.space8),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  /// Displays a shareable daily nutrition summary with copy action.
  static Future<void> showShareSummarySheet({
    required BuildContext context,
    required NutritionDaySummary summary,
  }) {
    final String shareText = context.tr(
      'SEHATI Nutrition Summary (${summary.dateLabel})\n'
          'Calories: ${summary.consumedCalories} / ${summary.targetCalories} kcal (${summary.caloriePercentage}%)\n'
          'Protein: ${summary.macros[0].currentGrams}g / ${summary.macros[0].targetGrams}g\n'
          'Carbs: ${summary.macros[1].currentGrams}g / ${summary.macros[1].targetGrams}g\n'
          'Fats: ${summary.macros[2].currentGrams}g / ${summary.macros[2].targetGrams}g\n'
          'Hydration: ${summary.waterLiters.toStringAsFixed(1)}L / ${summary.waterTargetLiters.toStringAsFixed(1)}L',
      'ملخص تغذية SEHATI (${summary.dateLabel})\n'
          'السعرات: ${summary.consumedCalories} / ${summary.targetCalories} سعرة (${summary.caloriePercentage}%)\n'
          'البروتين: ${summary.macros[0].currentGrams}جم / ${summary.macros[0].targetGrams}جم\n'
          'الكربوهيدرات: ${summary.macros[1].currentGrams}جم / ${summary.macros[1].targetGrams}جم\n'
          'الدهون: ${summary.macros[2].currentGrams}جم / ${summary.macros[2].targetGrams}جم\n'
          'الماء: ${summary.waterLiters.toStringAsFixed(1)} لتر / ${summary.waterTargetLiters.toStringAsFixed(1)} لتر',
    );

    return showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        final ColorScheme colorScheme = Theme.of(sheetContext).colorScheme;
        final bool isDark = colorScheme.brightness == Brightness.dark;
        final Color summaryBg = isDark
            ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.45)
            : AppColors.background;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.space12,
              AppSpacing.screenMargin,
              AppSpacing.space24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const _SheetHandle(),
                const SizedBox(height: AppSpacing.space16),
                Text(
                  sheetContext.tr('Share Nutrition Summary', 'مشاركة ملخص التغذية'),
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space12),
                SehatiCard(
                  backgroundColor: summaryBg,
                  elevation: SehatiElevationLevel.level0,
                  child: Text(
                    shareText,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: colorScheme.onSurface,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space16),
                CustomButton(
                  text: sheetContext.tr('Copy Summary', 'نسخ الملخص'),
                  leadingIcon: const Icon(Icons.copy_rounded, size: 18),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: shareText));
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              context.tr(
                                'Nutrition summary copied to clipboard.',
                                'تم نسخ ملخص التغذية إلى الحافظة.',
                              ),
                            ),
                          ),
                        );
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Displays top food sources for a tapped macronutrient card.
  static Future<void> showMacroSourcesSheet({
    required BuildContext context,
    required MacroDetail macro,
    required Color accentColor,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        final ColorScheme colorScheme = Theme.of(sheetContext).colorScheme;
        final bool isDark = colorScheme.brightness == Brightness.dark;
        final Color secondaryText = isDark
            ? colorScheme.onSurfaceVariant
            : AppColors.textSecondary;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.space12,
              AppSpacing.screenMargin,
              AppSpacing.space24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const _SheetHandle(),
                const SizedBox(height: AppSpacing.space16),
                Row(
                  children: <Widget>[
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Text(
                      sheetContext.tr(
                        '${macro.name} Breakdown',
                        'تفاصيل ${macro.name}',
                      ),
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  sheetContext.tr(
                    '${macro.currentGrams}g consumed of ${macro.targetGrams}g target (${macro.remainingGrams}g remaining)',
                    'تم تناول ${macro.currentGrams} جم من أصل ${macro.targetGrams} جم (${macro.remainingGrams} جم متبقٍ)',
                  ),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: secondaryText,
                  ),
                ),
                const SizedBox(height: AppSpacing.space16),
                for (final String source in macro.topSources)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.space8),
                    child: SehatiCard(
                      elevation: SehatiElevationLevel.level0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space16,
                        vertical: AppSpacing.space12,
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.restaurant_menu_rounded,
                            size: 18,
                            color: accentColor,
                          ),
                          const SizedBox(width: AppSpacing.space12),
                          Expanded(
                            child: Text(
                              source,
                              style: AppTextStyles.bodyMediumStrong,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Displays meal ingredients, nutrition macros, and a primary action.
  static Future<void> showMealDetailSheet({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String imagePath,
    required int calories,
    required int proteinGrams,
    required int carbsGrams,
    required int fatGrams,
    required String prepTime,
    required List<String> ingredients,
    required String primaryActionLabel,
    required VoidCallback onPrimaryAction,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.space12,
              AppSpacing.screenMargin,
              AppSpacing.space24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const _SheetHandle(),
                const SizedBox(height: AppSpacing.space16),
                ClipRRect(
                  borderRadius: AppRadius.cardBorderRadius,
                  child: SizedBox(
                    height: 150,
                    width: double.infinity,
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                      ) =>
                          Container(
                        color: AppColors.surfaceVariant,
                        child: const Icon(Icons.restaurant_rounded, size: 40),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space16),
                Text(
                  subtitle,
                  style: AppTextStyles.labelChip.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: Theme.of(sheetContext).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space8),
                Wrap(
                  spacing: AppSpacing.space8,
                  runSpacing: AppSpacing.space8,
                  children: <Widget>[
                    _InfoPill(
                      label: '$calories ${sheetContext.tr('kcal', 'سعرة')}',
                      highlight: true,
                    ),
                    _InfoPill(
                      label: '$proteinGrams ${sheetContext.tr('g Protein', 'جم بروتين')}',
                    ),
                    _InfoPill(
                      label: '$carbsGrams ${sheetContext.tr('g Carbs', 'جم كربوهيدرات')}',
                    ),
                    _InfoPill(
                      label: '$fatGrams ${sheetContext.tr('g Fat', 'جم دهون')}',
                    ),
                    _InfoPill(
                      label: sheetContext.tr('Prep: $prepTime', 'التحضير: $prepTime'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space16),
                Text(
                  sheetContext.tr('Ingredients', 'المكونات'),
                  style: AppTextStyles.titleSmall.copyWith(
                    color: Theme.of(sheetContext).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space8),
                for (final String ingredient in ingredients)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppSpacing.space8),
                        Expanded(
                          child: Text(
                            ingredient,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: Theme.of(sheetContext).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.space16),
                CustomButton(
                  text: primaryActionLabel,
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    onPrimaryAction();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Displays swap alternatives for a specific meal slot on Screen 15.
  static Future<PlannedMeal?> showSwapMealSheet({
    required BuildContext context,
    required PlannedMeal currentMeal,
    required List<PlannedMeal> alternatives,
  }) {
    return showModalBottomSheet<PlannedMeal>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) {
        final ColorScheme colorScheme = Theme.of(sheetContext).colorScheme;
        final bool isDark = colorScheme.brightness == Brightness.dark;
        final Color secondaryText = isDark
            ? colorScheme.onSurfaceVariant
            : AppColors.textSecondary;
        final Color subtleBorder = isDark
            ? colorScheme.outline
            : AppColors.border;
        final String slotLabel = switch (currentMeal.slotType) {
          MealSlotType.breakfast => sheetContext.tr('Breakfast', 'الإفطار'),
          MealSlotType.lunch => sheetContext.tr('Lunch', 'الغداء'),
          MealSlotType.snack => sheetContext.tr('Snack', 'سناك'),
          MealSlotType.dinner => sheetContext.tr('Dinner', 'العشاء'),
        };

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.78,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenMargin,
                AppSpacing.space12,
                AppSpacing.screenMargin,
                AppSpacing.space24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const _SheetHandle(),
                  const SizedBox(height: AppSpacing.space16),
                  Text(
                    sheetContext.tr('Swap $slotLabel', 'تبديل $slotLabel'),
                    style: AppTextStyles.headlineMedium.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    sheetContext.tr(
                      'Choose an AI-matched option for ${currentMeal.timeLabel}.',
                      'اختر بديلاً مقترحاً لـ ${currentMeal.timeLabel}.',
                    ),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: secondaryText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: alternatives.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.space8),
                      itemBuilder: (_, int index) {
                        final PlannedMeal option = alternatives[index];
                        final bool isCurrent = option.id == currentMeal.id ||
                            (option.mealId != null &&
                                option.mealId == currentMeal.mealId) ||
                            option.title == currentMeal.title;
                        return SehatiCard(
                          onTap: () => Navigator.of(sheetContext).pop(option),
                          backgroundColor: isCurrent
                              ? AppColors.primaryContainer.withValues(alpha: 0.45)
                              : colorScheme.surface,
                          borderColor:
                              isCurrent ? AppColors.primary : subtleBorder,
                          elevation: SehatiElevationLevel.level0,
                          padding: const EdgeInsets.all(AppSpacing.space12),
                          child: Row(
                            children: <Widget>[
                              ClipRRect(
                                borderRadius: AppRadius.thumbnailBorderRadius,
                                child: SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: (option.imagePath.startsWith('http://') ||
                                          option.imagePath.startsWith('https://'))
                                      ? Image.network(
                                          option.imagePath,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.asset(
                                          option.imagePath,
                                          fit: BoxFit.cover,
                                        ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.space12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      option.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.titleSmall.copyWith(
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${option.calories} ${sheetContext.tr('kcal', 'سعرة')} • '
                                      '${option.proteinGrams}${sheetContext.tr('g P', 'جم ب')} · '
                                      '${option.carbsGrams}${sheetContext.tr('g C', 'جم ك')} · '
                                      '${option.fatGrams}${sheetContext.tr('g F', 'جم د')}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.tabular(
                                        AppTextStyles.bodySmall.copyWith(
                                          color: secondaryText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                isCurrent
                                    ? Icons.check_circle_rounded
                                    : Icons.swap_horiz_rounded,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Displays the Meal Planner contextual options menu on Screen 15.
  static Future<void> showPlannerOptionsSheet({
    required BuildContext context,
    required VoidCallback onAdjustTargets,
    required VoidCallback onOpenNutritionDetails,
    required VoidCallback onResetPlan,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.space12,
              AppSpacing.screenMargin,
              AppSpacing.space24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const _SheetHandle(),
                const SizedBox(height: AppSpacing.space16),
                Text(
                  sheetContext.tr('Meal Planner Options', 'خيارات مخطط الوجبات'),
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: Theme.of(sheetContext).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.tune_rounded,
                    color: AppColors.accentAI,
                  ),
                  title: Text(
                    sheetContext.tr('Adjust Target & Macros', 'تعديل الهدف والماكروز'),
                  ),
                  subtitle: Text(
                    sheetContext.tr(
                      'Customize daily kcal and split',
                      'تخصيص السعرات اليومية ونسب المغذيات',
                    ),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onAdjustTargets();
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.analytics_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    sheetContext.tr('View Nutrition Details', 'عرض تفاصيل التغذية'),
                  ),
                  subtitle: Text(
                    sheetContext.tr(
                      'Inspect caloric budget & hydration',
                      'مراجعة ميزانية السعرات وترطيب الجسم',
                    ),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onOpenNutritionDetails();
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.restart_alt_rounded,
                    color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                  ),
                  title: Text(
                    sheetContext.tr('Reset Weekly Plan', 'إعادة ضبط الخطة الأسبوعية'),
                  ),
                  subtitle: Text(
                    sheetContext.tr(
                      'Restore default AI meal recommendations',
                      'استعادة توصيات الوجبات الافتراضية بالذكاء الاصطناعي',
                    ),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onResetPlan();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Displays a form-validated Regenerate Plan sheet on Screen 15.
  static Future<({int targetCalories, DietaryPlanPreset preset})?>
      showRegeneratePlanSheet({
    required BuildContext context,
    required int initialCalories,
    required List<DietaryPlanPreset> presets,
  }) {
    return showModalBottomSheet<
        ({int targetCalories, DietaryPlanPreset preset})>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return _RegeneratePlanSheetContent(
          initialCalories: initialCalories,
          presets: presets,
        );
      },
    );
  }
}

class _RegeneratePlanSheetContent extends StatefulWidget {
  const _RegeneratePlanSheetContent({
    required this.initialCalories,
    required this.presets,
  });

  final int initialCalories;
  final List<DietaryPlanPreset> presets;

  @override
  State<_RegeneratePlanSheetContent> createState() =>
      _RegeneratePlanSheetContentState();
}

class _RegeneratePlanSheetContentState
    extends State<_RegeneratePlanSheetContent> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _caloriesController;
  int _selectedPresetIndex = 0;

  @override
  void initState() {
    super.initState();
    _caloriesController = TextEditingController(
      text: widget.initialCalories.toString(),
    );
  }

  @override
  void dispose() {
    _caloriesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final int parsedCalories = int.parse(_caloriesController.text.trim());
    Navigator.of(context).pop((
      targetCalories: parsedCalories,
      preset: widget.presets[_selectedPresetIndex],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenMargin,
          AppSpacing.space12,
          AppSpacing.screenMargin,
          AppSpacing.space24 + bottomInset,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const _SheetHandle(),
                const SizedBox(height: AppSpacing.space16),
                Text(
                  context.tr('Regenerate Meal Plan', 'إعادة إنشاء خطة الوجبات'),
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr(
                    'Adjust your daily calorie target or macro distribution.',
                    'عدّل هدف السعرات اليومية أو توزيع الماكروز.',
                  ),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.space16),
                CustomTextField(
                  label: context.tr(
                    'Daily Calorie Target (kcal)',
                    'هدف السعرات اليومية (سعرة)',
                  ),
                  hintText: context.tr('e.g. 1750', 'مثال: 1750'),
                  controller: _caloriesController,
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  prefixIcon: const Icon(Icons.local_fire_department_outlined),
                  validator: (String? value) {
                    final String trimmed = (value ?? '').trim();
                    if (trimmed.isEmpty) {
                      return context.tr(
                        'Please enter a daily calorie target',
                        'يرجى إدخال هدف السعرات اليومية',
                      );
                    }
                    final int? calories = int.tryParse(trimmed);
                    if (calories == null || calories < 1200 || calories > 3500) {
                      return context.tr(
                        'Enter a healthy target between 1,200 and 3,500 kcal',
                        'أدخل هدفاً صحياً بين 1,200 و 3,500 سعرة',
                      );
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.space16),
                Text(
                  context.tr('Macro Strategy', 'استراتيجية الماكروز'),
                  style: AppTextStyles.titleSmall.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space8),
                Wrap(
                  spacing: AppSpacing.space8,
                  runSpacing: AppSpacing.space8,
                  children: List<Widget>.generate(
                    widget.presets.length,
                    (int index) {
                      final DietaryPlanPreset preset = widget.presets[index];
                      final bool selected = index == _selectedPresetIndex;
                      return ChoiceChip(
                        label: Text(preset.label),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _selectedPresetIndex = index),
                        selectedColor: AppColors.primaryContainer,
                        labelStyle: AppTextStyles.labelChip.copyWith(
                          color: selected
                              ? AppColors.primaryDark
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.space8),
                Text(
                  widget.presets[_selectedPresetIndex].description,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.space24),
                CustomButton(
                  text: context.tr(
                    'Apply & Regenerate Plan',
                    'تطبيق وإعادة إنشاء الخطة',
                  ),
                  variant: CustomButtonVariant.ai,
                  leadingIcon: const Icon(Icons.auto_awesome_rounded, size: 18),
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: AppRadius.pillBorderRadius,
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.label,
    this.highlight = false,
  });

  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isDark = colorScheme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.primaryContainer
            : (isDark
                ? colorScheme.surfaceContainerHighest
                : AppColors.surfaceVariant),
        borderRadius: AppRadius.pillBorderRadius,
      ),
      child: Text(
        label,
        style: AppTextStyles.tabular(
          AppTextStyles.labelChip.copyWith(
            color: highlight
                ? AppColors.primaryDark
                : (isDark
                    ? colorScheme.onSurfaceVariant
                    : AppColors.textSecondary),
          ),
        ),
      ),
    );
  }
}
