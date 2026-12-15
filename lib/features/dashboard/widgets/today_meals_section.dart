import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/dashboard_mock_data.dart';

String _localizedMealType(BuildContext context, String raw) {
  if (!context.isArabic) return raw;
  switch (raw.trim().toLowerCase()) {
    case 'breakfast':
      return 'الإفطار';
    case 'lunch':
      return 'الغداء';
    case 'dinner':
      return 'العشاء';
    case 'snack':
      return 'سناك';
    default:
      return raw;
  }
}

/// Today's Meals timeline section on Screen 09 (Home Dashboard).
class TodayMealsSection extends StatelessWidget {
  const TodayMealsSection({
    required this.meals,
    required this.remainingCalories,
    required this.remainingProteinGrams,
    required this.hasDinnerLogged,
    required this.onViewFullDiaryTap,
    required this.onLogDinnerTap,
    this.onMealTap,
    super.key,
  });

  final List<DashboardMealEntry> meals;
  final int remainingCalories;
  final int remainingProteinGrams;
  final bool hasDinnerLogged;
  final VoidCallback onViewFullDiaryTap;
  final VoidCallback onLogDinnerTap;
  final ValueChanged<DashboardMealEntry>? onMealTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  context.tr("Today's Meals", 'وجبات اليوم'),
                  style: AppTextStyles.titleMedium.copyWith(color: colors.onSurface),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${meals.length}',
                    style: AppTextStyles.tabular(
                      AppTextStyles.labelSmall.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            InkWell(
              onTap: onViewFullDiaryTap,
              borderRadius: AppRadius.pillBorderRadius,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 2,
                ),
                child: Text(
                  context.tr('View Full Diary', 'عرض اليوميات بالكامل'),
                  style: AppTextStyles.labelChip.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space8),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: meals.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.space8),
          itemBuilder: (BuildContext context, int index) {
            final DashboardMealEntry meal = meals[index];
            return _LoggedMealCard(
              meal: meal,
              onTap: onMealTap == null ? null : () => onMealTap!(meal),
            );
          },
        ),
        if (!hasDinnerLogged) ...<Widget>[
          if (meals.isNotEmpty) const SizedBox(height: AppSpacing.space8),
          _UpcomingDinnerCard(
            remainingCalories: remainingCalories,
            remainingProteinGrams: remainingProteinGrams,
            onLogDinnerTap: onLogDinnerTap,
          ),
        ],
      ],
    );
  }
}

class _LoggedMealCard extends StatelessWidget {
  const _LoggedMealCard({
    required this.meal,
    this.onTap,
  });

  final DashboardMealEntry meal;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return SehatiCard(
      padding: const EdgeInsets.all(AppSpacing.space12),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xs),
            child: SizedBox(
              width: 48,
              height: 48,
              child: meal.imageAssetPath != null
                  ? Image.asset(
                      meal.imageAssetPath!,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: colors.surfaceContainerHighest,
                      child: const Icon(
                        Icons.restaurant_rounded,
                        color: AppColors.primary,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 5,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      _localizedMealType(context, meal.mealType),
                      style: AppTextStyles.labelChip.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    if (meal.isAiScanned)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentAI.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          context.tr('AI SCAN', 'فحص AI'),
                          style: AppTextStyles.labelSmall.copyWith(
                            fontSize: 10,
                            color: AppColors.accentAI,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  meal.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${meal.timeLabel} • ${meal.proteinGrams}g ${context.tr('P', 'ب')} • ${meal.carbsGrams}g ${context.tr('C', 'ك')}',
                  style: AppTextStyles.tabular(
                    AppTextStyles.labelSmall.copyWith(
                      color: colors.onSurfaceVariant,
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
                '${meal.calories}',
                style: AppTextStyles.tabular(
                  AppTextStyles.labelButton.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                context.tr('kcal', 'سعرة'),
                style: AppTextStyles.labelSmall.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UpcomingDinnerCard extends StatelessWidget {
  const _UpcomingDinnerCard({
    required this.remainingCalories,
    required this.remainingProteinGrams,
    required this.onLogDinnerTap,
  });

  final int remainingCalories;
  final int remainingProteinGrams;
  final VoidCallback onLogDinnerTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return SehatiCard(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: SehatiElevationLevel.level0,
      padding: const EdgeInsets.all(AppSpacing.space12),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Icon(
              Icons.dinner_dining_rounded,
              size: 24,
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.tr('Dinner', 'العشاء'),
                  style: AppTextStyles.labelChip.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.tr(
                    'Budget: $remainingCalories kcal remaining',
                    'المتبقي: $remainingCalories سعرة',
                  ),
                  style: AppTextStyles.tabular(
                    AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  context.tr(
                    'Need ~${remainingProteinGrams}g Protein',
                    'تحتاج ~$remainingProteinGrams جم بروتين',
                  ),
                  style: AppTextStyles.tabular(
                    AppTextStyles.labelSmall.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.space8),
          ElevatedButton.icon(
            onPressed: onLogDinnerTap,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: Text(context.tr('Log Dinner', 'سجّل العشاء')),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space12,
                vertical: 6,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.xs),
              ),
              textStyle: AppTextStyles.labelChip,
            ),
          ),
        ],
      ),
    );
  }
}
