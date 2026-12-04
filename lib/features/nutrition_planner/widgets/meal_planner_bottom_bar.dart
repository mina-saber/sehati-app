import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../data/nutrition_planner_models.dart';
import 'nutrition_planner_formatters.dart';

/// Pinned bottom summary and action bar on Screen 15 (Meal Planner).
class MealPlannerBottomBar extends StatelessWidget {
  const MealPlannerBottomBar({
    required this.day,
    required this.allAdded,
    required this.onRegenerateTap,
    required this.onAddAllTap,
    super.key,
  });

  final MealPlanDay day;
  final bool allAdded;
  final VoidCallback onRegenerateTap;
  final VoidCallback onAddAllTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.96),
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 1.0),
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 24,
            offset: Offset(0, -8),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenMargin,
        AppSpacing.space12,
        AppSpacing.screenMargin,
        AppSpacing.space12 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Planned Intake',
                    style: AppTextStyles.labelChip.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Text(
                        NutritionPlannerFormatters.formatNumber(
                          day.plannedCalories,
                        ),
                        style: AppTextStyles.tabular(
                          AppTextStyles.titleLarge.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '/ ${NutritionPlannerFormatters.formatNumber(day.targetCalories)} kcal',
                        style: AppTextStyles.tabular(
                          AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        '${day.matchPercentage}% Match',
                        style: AppTextStyles.tabular(
                          AppTextStyles.labelChip.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        day.marginLabel,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.textSecondary,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${day.matchPercentage}%',
                        style: AppTextStyles.tabular(
                          AppTextStyles.labelChip.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          Row(
            children: <Widget>[
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: Material(
                    color: AppColors.accentAIContainer,
                    borderRadius: AppRadius.buttonBorderRadius,
                    child: InkWell(
                      onTap: onRegenerateTap,
                      borderRadius: AppRadius.buttonBorderRadius,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          const Icon(
                            Icons.tune_rounded,
                            size: 18,
                            color: AppColors.accentAI,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Regenerate',
                            style: AppTextStyles.labelButton.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: CustomButton(
                  text: allAdded ? 'All Added' : 'Add All to Diary',
                  height: 46,
                  leadingIcon: Icon(
                    allAdded ? Icons.check_circle_rounded : Icons.done_all_rounded,
                    size: 18,
                  ),
                  onPressed: onAddAllTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
