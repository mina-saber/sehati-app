import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/nutrition_planner_models.dart';

/// Visual meal anchor card showing the recommended dinner on Screen 14.
class RecommendedMealBanner extends StatelessWidget {
  const RecommendedMealBanner({
    required this.meal,
    this.onTap,
    super.key,
  });

  final RecommendedMealPreview meal;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 148,
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardBorderRadius,
        boxShadow: AppShadows.level1,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: AppColors.surfaceVariant,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Image.asset(
                meal.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stackTrace,
                ) =>
                    Container(
                  color: AppColors.surfaceVariant,
                  child: const Icon(
                    Icons.restaurant_rounded,
                    size: 40,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: <Color>[
                      Color(0xCC0F172A),
                      Color(0x550F172A),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              Positioned(
                left: AppSpacing.space16,
                right: AppSpacing.space16,
                bottom: AppSpacing.space16,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            meal.badgeLabel,
                            style: AppTextStyles.labelSmall.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF6EE7B7),
                              letterSpacing: 0.7,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            meal.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleSmall.copyWith(
                              color: AppColors.onPrimary,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: AppRadius.pillBorderRadius,
                      ),
                      child: Text(
                        '${meal.calories} kcal • ${meal.proteinGrams}g P',
                        style: AppTextStyles.tabular(
                          AppTextStyles.labelChip.copyWith(
                            color: AppColors.onPrimary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
