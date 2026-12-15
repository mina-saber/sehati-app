import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/food_diary_models.dart';
import 'food_diary_formatters.dart';
import 'food_thumbnail.dart';

/// Meal group card (`Breakfast`, `Lunch`, `Afternoon Snack`, `Dinner`).
class MealSectionCard extends StatelessWidget {
  const MealSectionCard({
    required this.mealType,
    required this.entries,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    required this.onAddPressed,
    required this.onEditEntry,
    required this.onDeleteEntry,
    super.key,
  });

  final MealType mealType;
  final List<LoggedFoodEntry> entries;
  final int totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final VoidCallback onAddPressed;
  final ValueChanged<LoggedFoodEntry> onEditEntry;
  final ValueChanged<LoggedFoodEntry> onDeleteEntry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isDark = colorScheme.brightness == Brightness.dark;
    final Color innerBg = isDark
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.45)
        : AppColors.background;
    final Color chipNeutralBg = isDark
        ? colorScheme.surfaceContainerHighest
        : AppColors.surfaceVariant;
    final Color subtleBorder = isDark ? colorScheme.outline : AppColors.border;
    final Color secondaryText = isDark
        ? colorScheme.onSurfaceVariant
        : AppColors.textSecondary;

    return SehatiCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: mealType.iconBackgroundColor,
                  borderRadius: AppRadius.thumbnailBorderRadius,
                ),
                child: Icon(
                  mealType.icon,
                  color: mealType.iconForegroundColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            mealType.localizedLabel(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodyMediumStrong.copyWith(
                              fontFamily: AppTextStyles.headingFontFamily,
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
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
                            color: totalCalories > 0
                                ? AppColors.primaryContainer
                                : chipNeutralBg,
                            borderRadius: AppRadius.pillBorderRadius,
                          ),
                          child: Text(
                            '$totalCalories ${context.tr('kcal', 'سعرة')}',
                            style: AppTextStyles.tabular(
                              AppTextStyles.labelChip.copyWith(
                                color: totalCalories > 0
                                    ? AppColors.primaryDark
                                    : secondaryText,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${FoodDiaryFormatters.formatMacro(totalProtein)}${context.tr('g P', 'جم ب')} · '
                      '${FoodDiaryFormatters.formatMacro(totalCarbs)}${context.tr('g C', 'جم ك')} · '
                      '${FoodDiaryFormatters.formatMacro(totalFat)}${context.tr('g F', 'جم د')}',
                      style: AppTextStyles.tabular(
                        AppTextStyles.bodySmall.copyWith(
                          color: secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Material(
                color: innerBg,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: onAddPressed,
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 32,
                    height: 32,
                    child: Icon(
                      Icons.add_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          if (entries.isEmpty)
            InkWell(
              onTap: onAddPressed,
              borderRadius: AppRadius.thumbnailBorderRadius,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space12,
                  vertical: AppSpacing.space12,
                ),
                decoration: BoxDecoration(
                  color: innerBg,
                  borderRadius: AppRadius.thumbnailBorderRadius,
                  border: Border.all(
                    color: subtleBorder,
                    width: 1.0,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.restaurant_menu_rounded,
                      size: 18,
                      color: secondaryText,
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Expanded(
                      child: Text(
                        mealType.localizedEmptyStateHint(context),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: secondaryText,
                        ),
                      ),
                    ),
                    Text(
                      context.tr('Add', 'إضافة'),
                      style: AppTextStyles.labelChip.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: <Widget>[
                for (int i = 0; i < entries.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: AppSpacing.space8),
                  _LoggedFoodRow(
                    entry: entries[i],
                    onEdit: () => onEditEntry(entries[i]),
                    onDelete: () => onDeleteEntry(entries[i]),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _LoggedFoodRow extends StatelessWidget {
  const _LoggedFoodRow({
    required this.entry,
    required this.onEdit,
    required this.onDelete,
  });

  final LoggedFoodEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isDark = colorScheme.brightness == Brightness.dark;
    final Color innerBg = isDark
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.45)
        : AppColors.background;
    final Color secondaryText = isDark
        ? colorScheme.onSurfaceVariant
        : AppColors.textSecondary;
    final bool isAiScan = entry.source == FoodEntrySource.aiScan;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.space12),
      decoration: BoxDecoration(
        color: innerBg,
        borderRadius: AppRadius.thumbnailBorderRadius,
      ),
      child: Row(
        children: <Widget>[
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              FoodThumbnail(
                imageAssetPath: entry.imageAssetPath,
                emoji: entry.emoji,
                size: 48,
                borderRadius: AppRadius.sm,
              ),
              if (isAiScan)
                Positioned(
                  right: -3,
                  bottom: -3,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: AppColors.accentAI,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.surface,
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      size: 10,
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMediumStrong.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                if (isAiScan)
                  Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentAIContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.document_scanner_outlined,
                                size: 11,
                                color: AppColors.accentAI,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                context.tr('AI Scan', 'فحص AI'),
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: AppColors.accentAI,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Text(
                        entry.displayServing,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.tabular(
                          AppTextStyles.bodySmall.copyWith(
                            color: secondaryText,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    entry.displayServing,
                    maxLines: 2,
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
          const SizedBox(width: AppSpacing.space8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                '${entry.calories}',
                style: AppTextStyles.tabular(
                  AppTextStyles.bodyMediumStrong.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              Text(
                context.tr('kcal', 'سعرة'),
                style: AppTextStyles.labelSmall.copyWith(
                  color: secondaryText,
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: onEdit,
            tooltip: context.tr('Edit food item', 'تعديل الصنف'),
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            padding: EdgeInsets.zero,
            icon: Icon(
              Icons.edit_outlined,
              size: 18,
              color: secondaryText,
            ),
          ),
          IconButton(
            onPressed: onDelete,
            tooltip: context.tr('Remove food item', 'حذف الصنف'),
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            padding: EdgeInsets.zero,
            icon: Icon(
              Icons.delete_outline_rounded,
              size: 18,
              color: secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
