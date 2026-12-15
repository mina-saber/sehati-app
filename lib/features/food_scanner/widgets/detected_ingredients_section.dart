import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/food_analysis_mock_data.dart';

/// Displays the detected meal ingredients and an "Adjust" trigger.
class DetectedIngredientsSection extends StatelessWidget {
  const DetectedIngredientsSection({
    required this.ingredients,
    required this.onAdjustPressed,
    this.onIngredientTap,
    super.key,
  });

  final List<DetectedIngredient> ingredients;
  final VoidCallback onAdjustPressed;
  final ValueChanged<DetectedIngredient>? onIngredientTap;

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
    final int count = ingredients.length;
    final String itemCountLabel = context.tr(
      '$count ${count == 1 ? 'item' : 'items'}',
      '$count ${count == 1 ? 'مكون' : 'مكونات'}',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        context.tr(
                          'Detected Ingredients',
                          'المكونات المكتشفة',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleSmall.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space8,
                        vertical: 2.0,
                      ),
                      decoration: BoxDecoration(
                        color: chipBg,
                        borderRadius: AppRadius.pillBorderRadius,
                      ),
                      child: Text(
                        itemCountLabel,
                        style: AppTextStyles.labelChip.copyWith(
                          color: secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onAdjustPressed,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.accentAI,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space8,
                    vertical: AppSpacing.space4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.tune_rounded, size: 16.0),
                label: Text(
                  context.tr('Adjust', 'تعديل'),
                  style: AppTextStyles.labelChip.copyWith(
                    color: AppColors.accentAI,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space8),
        if (ingredients.isEmpty)
          SehatiCard(
            padding: AppSpacing.cardPadding,
            borderRadius: AppRadius.sm,
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.restaurant_outlined,
                  color: secondaryText,
                ),
                const SizedBox(width: AppSpacing.space12),
                Expanded(
                  child: Text(
                    context.tr(
                      'No ingredients listed. Tap Adjust to add items manually.',
                      'لا توجد مكونات مسجلة. اضغط تعديل لإضافة المكونات يدوياً.',
                    ),
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: secondaryText,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: ingredients.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSpacing.space8),
            itemBuilder: (BuildContext context, int i) {
              return _IngredientTile(
                ingredient: ingredients[i],
                onTap: onIngredientTap != null
                    ? () => onIngredientTap!(ingredients[i])
                    : onAdjustPressed,
              );
            },
          ),
      ],
    );
  }
}

class _IngredientTile extends StatelessWidget {
  const _IngredientTile({
    required this.ingredient,
    required this.onTap,
  });

  final DetectedIngredient ingredient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isDark = colorScheme.brightness == Brightness.dark;
    final Color secondaryText = isDark
        ? colorScheme.onSurfaceVariant
        : AppColors.textSecondary;

    return SehatiCard(
      padding: AppSpacing.cardPadding,
      borderRadius: AppRadius.sm,
      elevation: SehatiElevationLevel.level1,
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Container(
            width: 40.0,
            height: 40.0,
            decoration: BoxDecoration(
              color: ingredient.iconBackgroundColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              ingredient.icon,
              size: 20.0,
              color: ingredient.iconColor,
            ),
          ),
          const SizedBox(width: AppSpacing.space16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  ingredient.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelButton.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2.0),
                RichText(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: AppTextStyles.bodySmall.copyWith(color: secondaryText),
                    children: <InlineSpan>[
                      TextSpan(
                        text: '${ingredient.grams}${context.tr('g', 'جم')}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: secondaryText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text:
                            ' • ${ingredient.proteinGrams}${context.tr('g P', 'جم ب')} | '
                            '${ingredient.carbsGrams}${context.tr('g C', 'جم ك')} | '
                            '${ingredient.fatGrams}${context.tr('g F', 'جم د')}',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                '${ingredient.calories}',
                style: AppTextStyles.tabular(
                  AppTextStyles.titleSmall.copyWith(color: colorScheme.onSurface),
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
        ],
      ),
    );
  }
}
