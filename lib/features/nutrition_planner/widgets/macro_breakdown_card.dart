import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/nutrition_planner_models.dart';

/// Macronutrient progress card for Protein, Carbohydrates, or Healthy Fats.
class MacroBreakdownCard extends StatelessWidget {
  const MacroBreakdownCard({
    required this.macro,
    required this.accentColor,
    required this.badgeBackground,
    required this.helperIcon,
    this.onTap,
    super.key,
  });

  final MacroDetail macro;
  final Color accentColor;
  final Color badgeBackground;
  final IconData helperIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SehatiCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: accentColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Text(
                    macro.name,
                    style: AppTextStyles.titleSmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: <Widget>[
                  Text(
                    '${macro.currentGrams}g',
                    style: AppTextStyles.tabular(
                      AppTextStyles.titleLarge.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '/ ${macro.targetGrams}g',
                    style: AppTextStyles.tabular(
                      AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBackground,
                      borderRadius: AppRadius.pillBorderRadius,
                    ),
                    child: Text(
                      '${macro.percentage}%',
                      style: AppTextStyles.tabular(
                        AppTextStyles.labelChip.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          ClipRRect(
            borderRadius: AppRadius.pillBorderRadius,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: macro.ratio),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double value, Widget? _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 10,
                  backgroundColor: AppColors.surfaceVariant,
                  valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(helperIcon, size: 16, color: accentColor),
              ),
              const SizedBox(width: AppSpacing.space4),
              Expanded(
                child: Text(
                  macro.helperText,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
