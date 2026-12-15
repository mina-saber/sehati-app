import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/food_diary_models.dart';
import 'food_diary_formatters.dart';

/// Daily energy budget and macronutrient progress card for [FoodDiaryScreen].
class MacroSummaryCard extends StatelessWidget {
  const MacroSummaryCard({
    required this.dayData,
    this.onTap,
    super.key,
  });

  final DayDiaryData dayData;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final int remaining = dayData.remainingCalories;
    final int consumed = dayData.consumedCalories;
    final int budget = dayData.calorieBudget;
    final double calorieRatio =
        budget > 0 ? (consumed / budget).clamp(0.0, 1.0) : 0.0;
    final bool isOverBudget = remaining < 0;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isDark = colorScheme.brightness == Brightness.dark;
    final Color secondaryText = isDark
        ? colorScheme.onSurfaceVariant
        : AppColors.textSecondary;
    final Color trackBg = isDark
        ? colorScheme.surfaceContainerHighest
        : AppColors.surfaceVariant;

    return SehatiCard(
      padding: AppSpacing.cardPadding,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        isOverBudget
                            ? context.tr('OVER BUDGET', 'تجاوز الميزانية')
                            : context.tr('REMAINING ENERGY', 'الطاقة المتبقية'),
                        style: AppTextStyles.labelSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: secondaryText,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          Text(
                            FoodDiaryFormatters.formatCommaInt(remaining.abs()),
                            style: AppTextStyles.displayLarge.copyWith(
                              color: isOverBudget
                                  ? AppColors.error
                                  : AppColors.primary,
                              fontFeatures:
                                  AppTextStyles.metricDisplay.fontFeatures,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            context.tr('kcal', 'سعرة'),
                            style: AppTextStyles.bodySmall.copyWith(
                              fontWeight: FontWeight.w500,
                              color: secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        context.tr('DAILY BUDGET', 'الميزانية اليومية'),
                        style: AppTextStyles.labelSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: secondaryText,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          Text(
                            FoodDiaryFormatters.formatCommaInt(consumed),
                            style: AppTextStyles.tabular(
                              AppTextStyles.titleSmall.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                          Text(
                            ' / ${FoodDiaryFormatters.formatCommaInt(budget)} ${context.tr('kcal', 'سعرة')}',
                            style: AppTextStyles.tabular(
                              AppTextStyles.bodySmall.copyWith(
                                color: secondaryText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          ClipRRect(
            borderRadius: AppRadius.pillBorderRadius,
            child: Container(
              height: 10,
              width: double.infinity,
              color: trackBg,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: AnimatedFractionallySizedBox(
                  duration: AppConstants.mediumAnimation,
                  curve: Curves.easeOutCubic,
                  widthFactor: calorieRatio,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isOverBudget ? AppColors.error : AppColors.primary,
                      borderRadius: AppRadius.pillBorderRadius,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space16),
          Row(
            children: <Widget>[
              Expanded(
                child: _MacroTile(
                  label: context.tr('Protein', 'البروتين'),
                  consumed: dayData.consumedProtein,
                  goal: dayData.proteinGoal,
                  dotColor: AppColors.accentAI,
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: _MacroTile(
                  label: context.tr('Carbs', 'الكربوهيدرات'),
                  consumed: dayData.consumedCarbs,
                  goal: dayData.carbsGoal,
                  dotColor: AppColors.secondary,
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: _MacroTile(
                  label: context.tr('Fats', 'الدهون'),
                  consumed: dayData.consumedFat,
                  goal: dayData.fatGoal,
                  dotColor: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroTile extends StatelessWidget {
  const _MacroTile({
    required this.label,
    required this.consumed,
    required this.goal,
    required this.dotColor,
  });

  final String label;
  final double consumed;
  final int goal;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    final double ratio = goal > 0 ? (consumed / goal).clamp(0.0, 1.0) : 0.0;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isDark = colorScheme.brightness == Brightness.dark;
    final Color tileBg = isDark
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.45)
        : AppColors.background;
    final Color secondaryText = isDark
        ? colorScheme.onSurfaceVariant
        : AppColors.textSecondary;
    final Color trackBg = isDark
        ? colorScheme.surfaceContainerHighest
        : AppColors.surfaceVariant;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: tileBg,
        borderRadius: AppRadius.thumbnailBorderRadius,
      ),
      child: Column(
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w500,
                    color: secondaryText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: RichText(
              text: TextSpan(
                style: AppTextStyles.tabular(
                  AppTextStyles.bodyMediumStrong.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                children: <InlineSpan>[
                  TextSpan(text: FoodDiaryFormatters.formatMacro(consumed)),
                  TextSpan(
                    text: ' / $goal${context.tr('g', 'جم')}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: secondaryText,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          ClipRRect(
            borderRadius: AppRadius.pillBorderRadius,
            child: Container(
              height: 6,
              width: double.infinity,
              color: trackBg,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: AnimatedFractionallySizedBox(
                  duration: AppConstants.mediumAnimation,
                  curve: Curves.easeOutCubic,
                  widthFactor: ratio,
                  child: Container(
                    decoration: BoxDecoration(
                      color: dotColor,
                      borderRadius: AppRadius.pillBorderRadius,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
