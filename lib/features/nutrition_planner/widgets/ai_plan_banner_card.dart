import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/nutrition_planner_models.dart';
import 'nutrition_planner_formatters.dart';

/// AI Tailored Nutrition banner card displaying daily targets and macro split bar.
class AiPlanBannerCard extends StatelessWidget {
  const AiPlanBannerCard({
    required this.day,
    super.key,
  });

  final MealPlanDay day;

  @override
  Widget build(BuildContext context) {
    const Color carbsColor = AppColors.primary;
    const Color proteinColor = Color(0xFF5EEAD4);
    const Color fatsColor = AppColors.accentAI;

    return SehatiCard(
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            right: -30,
            bottom: -30,
            child: IgnorePointer(
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.05),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            size: 16,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space8),
                        Flexible(
                          child: Text(
                            'AI TAILORED NUTRITION',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelChip.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: AppRadius.pillBorderRadius,
                    ),
                    child: Text(
                      day.weekDayMeta,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space12),
              Text(
                day.planTitle,
                style: AppTextStyles.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              RichText(
                text: TextSpan(
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  children: <InlineSpan>[
                    const TextSpan(text: 'Target: '),
                    TextSpan(
                      text:
                          '${NutritionPlannerFormatters.formatNumber(day.targetCalories)} kcal',
                      style: AppTextStyles.tabular(
                        AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextSpan(
                      text:
                          ' · Balanced ${day.carbsPercent}% Carb / ${day.proteinPercent}% Protein / ${day.fatPercent}% Fat',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space12),
              ClipRRect(
                borderRadius: AppRadius.pillBorderRadius,
                child: SizedBox(
                  height: 8,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        flex: day.carbsPercent,
                        child: Container(color: carbsColor),
                      ),
                      Expanded(
                        flex: day.proteinPercent,
                        child: Container(color: proteinColor),
                      ),
                      Expanded(
                        flex: day.fatPercent,
                        child: Container(color: fatsColor),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space8),
              Wrap(
                spacing: AppSpacing.space16,
                runSpacing: AppSpacing.space4,
                children: <Widget>[
                  _MacroLegendItem(
                    color: carbsColor,
                    label: 'Carbs ${day.targetCarbsGrams}g',
                  ),
                  _MacroLegendItem(
                    color: proteinColor,
                    label: 'Protein ${day.targetProteinGrams}g',
                  ),
                  _MacroLegendItem(
                    color: fatsColor,
                    label: 'Healthy Fats ${day.targetFatGrams}g',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroLegendItem extends StatelessWidget {
  const _MacroLegendItem({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyles.tabular(
            AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
