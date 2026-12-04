import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/nutrition_planner_models.dart';

/// Horizontal day selector strip displayed at the top of Screen 15.
class DaySelectorStrip extends StatelessWidget {
  const DaySelectorStrip({
    required this.days,
    required this.selectedIndex,
    required this.onSelectDay,
    super.key,
  });

  final List<MealPlanDay> days;
  final int selectedIndex;
  final ValueChanged<int> onSelectDay;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenMargin,
          vertical: AppSpacing.space4,
        ),
        itemCount: days.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final MealPlanDay day = days[index];
          final bool isSelected = index == selectedIndex;
          return GestureDetector(
            onTap: () => onSelectDay(index),
            child: AnimatedContainer(
              duration: AppConstants.shortAnimation,
              curve: Curves.easeOutCubic,
              width: isSelected ? 56 : 50,
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.space8,
                horizontal: 6,
              ),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
                borderRadius: AppRadius.thumbnailBorderRadius,
                boxShadow: isSelected
                    ? const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x33059669),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    day.dayShort,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: isSelected
                          ? AppColors.onPrimary.withValues(alpha: 0.9)
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    day.dayNumber,
                    style: AppTextStyles.tabular(
                      AppTextStyles.titleSmall.copyWith(
                        color: isSelected
                            ? AppColors.onPrimary
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (isSelected) ...<Widget>[
                    const SizedBox(height: 4),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
