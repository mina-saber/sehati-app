import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/nutrition_planner_models.dart';

/// Meal card displayed in the daily meal planner list on Screen 15.
class PlannedMealCard extends StatelessWidget {
  const PlannedMealCard({
    required this.meal,
    required this.onSwapTap,
    required this.onAddToDiaryTap,
    this.onCardTap,
    super.key,
  });

  final PlannedMeal meal;
  final VoidCallback onSwapTap;
  final VoidCallback onAddToDiaryTap;
  final VoidCallback? onCardTap;

  IconData _slotIcon(MealSlotType slot) {
    return switch (slot) {
      MealSlotType.breakfast => Icons.wb_twilight_rounded,
      MealSlotType.lunch => Icons.light_mode_rounded,
      MealSlotType.snack => Icons.energy_savings_leaf_rounded,
      MealSlotType.dinner => Icons.dark_mode_rounded,
    };
  }

  (Color bg, Color fg) _badgeColors(MealBadgeTone tone) {
    return switch (tone) {
      MealBadgeTone.primary => (
          AppColors.primaryContainer,
          AppColors.primaryDark,
        ),
      MealBadgeTone.secondary => (
          AppColors.secondaryContainer,
          AppColors.secondary,
        ),
      MealBadgeTone.neutral => (
          AppColors.surfaceVariant,
          AppColors.textSecondary,
        ),
    };
  }

  String _localizedSlotLabel(BuildContext context) {
    return switch (meal.slotType) {
      MealSlotType.breakfast => context.tr('Breakfast', 'الإفطار'),
      MealSlotType.lunch => context.tr('Lunch', 'الغداء'),
      MealSlotType.snack => context.tr('Snack', 'سناك'),
      MealSlotType.dinner => context.tr('Dinner', 'العشاء'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isDark = colorScheme.brightness == Brightness.dark;
    final Color secondaryText = isDark
        ? colorScheme.onSurfaceVariant
        : AppColors.textSecondary;
    final Color subtleBorder = isDark ? colorScheme.outline : AppColors.border;
    final Color neutralBg = isDark
        ? colorScheme.surfaceContainerHighest
        : AppColors.surfaceVariant;
    final Color footerBg = isDark
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.45)
        : AppColors.background;
    final (Color badgeBg, Color badgeFg) = _badgeColors(meal.badgeTone);

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: subtleBorder, width: 1.0),
        boxShadow: isDark ? null : AppShadows.level1,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          InkWell(
            onTap: onCardTap,
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: neutralBg,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _slotIcon(meal.slotType),
                                size: 15,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.space8),
                            Flexible(
                              child: Text(
                                _localizedSlotLabel(context),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.labelButton.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '· ${meal.timeLabel}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          Text(
                            '${meal.calories}',
                            style: AppTextStyles.tabular(
                              AppTextStyles.titleSmall.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            context.tr('kcal', 'سعرة'),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ClipRRect(
                        borderRadius: AppRadius.thumbnailBorderRadius,
                        child: SizedBox(
                          width: 80,
                          height: 80,
                          child: (meal.imagePath.startsWith('http://') ||
                                  meal.imagePath.startsWith('https://'))
                              ? Image.network(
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
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                )
                              : Image.asset(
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
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              meal.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleSmall.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              meal.ingredientsSummary,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: secondaryText,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.space8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: badgeBg,
                                    borderRadius: AppRadius.pillBorderRadius,
                                  ),
                                  child: Text(
                                    meal.badgeLabel,
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: badgeFg,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${meal.proteinGrams}${context.tr('g P', 'جم ب')} · '
                                  '${meal.carbsGrams}${context.tr('g C', 'جم ك')} · '
                                  '${meal.fatGrams}${context.tr('g F', 'جم د')}',
                                  style: AppTextStyles.tabular(
                                    AppTextStyles.bodySmall.copyWith(
                                      color: secondaryText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space16,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: footerBg,
              border: Border(
                top: BorderSide(color: subtleBorder, width: 0.7),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                InkWell(
                  onTap: onSwapTap,
                  borderRadius: AppRadius.pillBorderRadius,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.cached_rounded,
                          size: 16,
                          color: secondaryText,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          context.tr('Swap', 'تبديل'),
                          style: AppTextStyles.labelChip.copyWith(
                            color: secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                InkWell(
                  onTap: onAddToDiaryTap,
                  borderRadius: AppRadius.pillBorderRadius,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          meal.isAddedToDiary
                              ? Icons.check_circle_rounded
                              : Icons.add_circle_outline_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          meal.isAddedToDiary
                              ? context.tr('Added to Diary', 'تمت الإضافة لليوميات')
                              : context.tr('Add to Diary', 'إضافة لليوميات'),
                          style: AppTextStyles.labelChip.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
