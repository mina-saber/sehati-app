import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import 'food_diary_formatters.dart';

/// Daily hydration tracker card with quick `+ 250ml` action.
class HydrationCard extends StatelessWidget {
  const HydrationCard({
    required this.hydrationMl,
    required this.goalMl,
    required this.onAddWater,
    this.onTapCard,
    super.key,
  });

  final int hydrationMl;
  final int goalMl;
  final VoidCallback onAddWater;
  final VoidCallback? onTapCard;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isDark = colorScheme.brightness == Brightness.dark;
    final Color secondaryText = isDark
        ? colorScheme.onSurfaceVariant
        : AppColors.textSecondary;
    final Color chipBg = isDark
        ? colorScheme.surfaceContainerHighest
        : AppColors.surfaceVariant;
    final Color innerBg = isDark
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.45)
        : AppColors.background;
    final Color subtleBorder = isDark ? colorScheme.outline : AppColors.border;
    final int percent =
        goalMl > 0 ? ((hydrationMl / goalMl) * 100).round().clamp(0, 200) : 0;

    return SehatiCard(
      padding: AppSpacing.cardPadding,
      onTap: onTapCard,
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.secondaryContainer.withValues(alpha: 0.55),
              borderRadius: AppRadius.thumbnailBorderRadius,
            ),
            child: const Icon(
              Icons.water_drop_outlined,
              color: AppColors.secondary,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        context.tr('Daily Hydration', 'ترطيب الجسم اليومي'),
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
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: chipBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '$percent%',
                        style: AppTextStyles.tabular(
                          AppTextStyles.labelSmall.copyWith(
                            color: secondaryText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  context.tr(
                    '${FoodDiaryFormatters.formatCommaInt(hydrationMl)} ml of '
                        '${FoodDiaryFormatters.formatCommaInt(goalMl)} ml goal',
                    '${FoodDiaryFormatters.formatCommaInt(hydrationMl)} مل من أصل '
                        '${FoodDiaryFormatters.formatCommaInt(goalMl)} مل',
                  ),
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
            borderRadius: AppRadius.thumbnailBorderRadius,
            child: InkWell(
              onTap: onAddWater,
              borderRadius: AppRadius.thumbnailBorderRadius,
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space12),
                decoration: BoxDecoration(
                  borderRadius: AppRadius.thumbnailBorderRadius,
                  border: Border.all(color: subtleBorder, width: 1.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.add_rounded,
                      size: 16,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      context.tr('250ml', '250 مل'),
                      style: AppTextStyles.tabular(
                        AppTextStyles.labelChip.copyWith(
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
