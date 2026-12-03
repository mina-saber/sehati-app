import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../data/food_diary_mock_data.dart';
import '../data/food_diary_models.dart';
import 'food_diary_formatters.dart';

/// Selected food preview, portion multiplier selector, intake impact bar,
/// and commit CTA tray used in [AddFoodManuallyScreen].
class AddFoodPreviewTray extends StatelessWidget {
  const AddFoodPreviewTray({
    required this.selectedFood,
    required this.portionFactor,
    required this.targetMeal,
    required this.currentDailyCalories,
    required this.dailyCalorieBudget,
    required this.justLogged,
    required this.onPortionChanged,
    required this.onCommitPressed,
    super.key,
  });

  final FoodCatalogItem selectedFood;
  final double portionFactor;
  final MealType targetMeal;
  final int currentDailyCalories;
  final int dailyCalorieBudget;
  final bool justLogged;
  final ValueChanged<double> onPortionChanged;
  final VoidCallback onCommitPressed;

  @override
  Widget build(BuildContext context) {
    final int calcCalories = (selectedFood.calories * portionFactor).round();
    final int calcGrams = (selectedFood.servingGrams * portionFactor).round();
    final double calcProtein = selectedFood.proteinGrams * portionFactor;
    final double calcCarbs = selectedFood.carbsGrams * portionFactor;
    final double calcFat = selectedFood.fatGrams * portionFactor;

    final double safeBudget =
        dailyCalorieBudget > 0 ? dailyCalorieBudget.toDouble() : 1750.0;
    final double impactPct = (calcCalories / safeBudget) * 100.0;
    final double existingFraction =
        (currentDailyCalories / safeBudget).clamp(0.0, 1.0);
    final double addedFraction =
        (calcCalories / safeBudget).clamp(0.0, (1.0 - existingFraction));

    final String breakdown = calcCarbs > 0 && selectedFood.id != 'chicken_breast'
        ? '${calcGrams}g • ${FoodDiaryFormatters.formatMacro(calcProtein)}g P '
            '• ${FoodDiaryFormatters.formatMacro(calcCarbs)}g C '
            '• ${FoodDiaryFormatters.formatMacro(calcFat)}g F'
        : '${calcGrams}g • ${FoodDiaryFormatters.formatMacro(calcProtein)}g Protein '
            '• ${FoodDiaryFormatters.formatMacro(calcFat)}g Fat';

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: AppColors.border, width: 1.0),
        boxShadow: AppShadows.level2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withValues(alpha: 0.55),
                  borderRadius: AppRadius.thumbnailBorderRadius,
                ),
                alignment: Alignment.center,
                child: Text(
                  selectedFood.emoji,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      selectedFood.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      breakdown,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.tabular(
                        AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    '$calcCalories',
                    style: AppTextStyles.tabular(
                      AppTextStyles.headlineMedium.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    'kcal',
                    style: AppTextStyles.labelChip.copyWith(
                      color: AppColors.primary,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space12,
              vertical: AppSpacing.space8,
            ),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: AppRadius.thumbnailBorderRadius,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Portion Factor:',
                  style: AppTextStyles.labelChip.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: FoodDiaryMockData.portionFactors.map((
                        double factor,
                      ) {
                        final bool isSelected =
                            (factor - portionFactor).abs() < 0.01;
                        return Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: InkWell(
                            onTap: () => onPortionChanged(factor),
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                            child: AnimatedContainer(
                              duration: AppConstants.shortAnimation,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.xs,
                                ),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.border,
                                  width: 1.0,
                                ),
                              ),
                              child: Text(
                                '${factor}x',
                                style: AppTextStyles.tabular(
                                  AppTextStyles.labelChip.copyWith(
                                    color: isSelected
                                        ? AppColors.onPrimary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Text(
                  '${targetMeal.shortLabel} intake impact',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Flexible(
                child: Text(
                  '${impactPct.toStringAsFixed(1)}% of daily limit',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.tabular(
                    AppTextStyles.labelChip.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: AppRadius.pillBorderRadius,
            child: Container(
              height: 8,
              width: double.infinity,
              color: AppColors.surfaceVariant,
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double existingWidth =
                      constraints.maxWidth * existingFraction;
                  final double addedWidth =
                      constraints.maxWidth * addedFraction;
                  return Row(
                    children: <Widget>[
                      AnimatedContainer(
                        duration: AppConstants.shortAnimation,
                        width: existingWidth,
                        height: 8,
                        color: AppColors.primaryDark,
                      ),
                      AnimatedContainer(
                        duration: AppConstants.shortAnimation,
                        width: addedWidth,
                        height: 8,
                        color: AppColors.primary,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space16),
          CustomButton(
            text: justLogged
                ? 'Logged Successfully!'
                : 'Add to Food Diary (+$calcCalories kcal)',
            leadingIcon: Icon(
              justLogged
                  ? Icons.check_circle_rounded
                  : Icons.add_circle_outline_rounded,
            ),
            onPressed: onCommitPressed,
          ),
        ],
      ),
    );
  }
}
