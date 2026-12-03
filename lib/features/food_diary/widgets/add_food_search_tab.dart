import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/food_diary_models.dart';
import 'food_diary_formatters.dart';
import 'food_thumbnail.dart';

/// Search input, macro filter chips, and food results list for Screen 12.
class AddFoodSearchTab extends StatelessWidget {
  const AddFoodSearchTab({
    required this.searchController,
    required this.activeFilter,
    required this.results,
    required this.selectedFoodId,
    required this.onQueryChanged,
    required this.onClearSearch,
    required this.onFilterToggled,
    required this.onSelectFood,
    required this.onQuickAddFood,
    super.key,
  });

  final TextEditingController searchController;
  final FoodFilterChip? activeFilter;
  final List<FoodCatalogItem> results;
  final String selectedFoodId;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<FoodFilterChip> onFilterToggled;
  final ValueChanged<FoodCatalogItem> onSelectFood;
  final ValueChanged<FoodCatalogItem> onQuickAddFood;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          height: AppConstants.searchFieldHeight,
          child: TextField(
            controller: searchController,
            onChanged: onQueryChanged,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Search food, brands, or recipes...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      onPressed: onClearSearch,
                      tooltip: 'Clear query',
                      icon: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: AppColors.surfaceVariant,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space12),
        SizedBox(
          height: AppConstants.filterChipHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: FoodFilterChip.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.space8),
            itemBuilder: (BuildContext context, int index) {
              final FoodFilterChip chip = FoodFilterChip.values[index];
              final bool isSelected = activeFilter == chip;
              return InkWell(
                onTap: () => onFilterToggled(chip),
                borderRadius: AppRadius.pillBorderRadius,
                child: AnimatedContainer(
                  duration: AppConstants.shortAnimation,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space12,
                    vertical: AppSpacing.space8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryContainer
                        : AppColors.surfaceVariant,
                    borderRadius: AppRadius.pillBorderRadius,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (chip == FoodFilterChip.highProtein) ...<Widget>[
                        Icon(
                          Icons.tune_rounded,
                          size: 14,
                          color: isSelected
                              ? AppColors.primaryDark
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 5),
                      ],
                      Text(
                        chip.label,
                        style: AppTextStyles.labelChip.copyWith(
                          color: isSelected
                              ? AppColors.primaryDark
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.space16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Text(
                  'Matching Verified Foods',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelChip.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Text(
                '${results.length} found',
                style: AppTextStyles.tabular(AppTextStyles.bodySmall),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space8),
        if (results.isEmpty)
          SehatiCard(
            padding: AppSpacing.cardPadding,
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.search_off_rounded,
                  color: AppColors.textMuted,
                  size: 24,
                ),
                const SizedBox(width: AppSpacing.space12),
                Expanded(
                  child: Text(
                    'No matching foods found. Try another keyword or switch to the Custom tab.',
                    style: AppTextStyles.bodyMedium,
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: <Widget>[
              for (int i = 0; i < results.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: 10),
                _FoodResultCard(
                  item: results[i],
                  isSelected: results[i].id == selectedFoodId,
                  onTap: () => onSelectFood(results[i]),
                  onQuickAdd: () => onQuickAddFood(results[i]),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

class _FoodResultCard extends StatelessWidget {
  const _FoodResultCard({
    required this.item,
    required this.isSelected,
    required this.onTap,
    required this.onQuickAdd,
  });

  final FoodCatalogItem item;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final String fatText = item.fatLabelOverride ??
        '${FoodDiaryFormatters.formatMacro(item.fatGrams)}g F';

    return SehatiCard(
      onTap: onTap,
      padding: AppSpacing.cardPadding,
      borderColor: isSelected ? AppColors.primary : AppColors.border,
      child: Row(
        children: <Widget>[
          FoodThumbnail(
            imageAssetPath: item.imageAssetPath,
            emoji: item.emoji,
            size: 48,
            borderRadius: AppRadius.sm,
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
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleSmall,
                      ),
                    ),
                    if (item.isVerified) ...<Widget>[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.verified_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  item.servingDescription,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    _MacroValueText(
                      text:
                          '${FoodDiaryFormatters.formatMacro(item.proteinGrams)}g P',
                      highlighted:
                          item.macroHighlight == MacroHighlight.protein,
                      highlightColor: AppColors.primary,
                    ),
                    const Text(
                      '•',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 10),
                    ),
                    _MacroValueText(
                      text:
                          '${FoodDiaryFormatters.formatMacro(item.carbsGrams)}g C',
                      highlighted: item.macroHighlight == MacroHighlight.carbs,
                      highlightColor: AppColors.secondary,
                    ),
                    const Text(
                      '•',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 10),
                    ),
                    _MacroValueText(
                      text: fatText,
                      highlighted: item.macroHighlight == MacroHighlight.fat,
                      highlightColor: AppColors.secondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.space8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                '${item.calories} kcal',
                style: AppTextStyles.tabular(AppTextStyles.titleSmall),
              ),
              const SizedBox(height: AppSpacing.space4),
              Material(
                color: isSelected
                    ? AppColors.primaryContainer
                    : AppColors.surfaceVariant,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: onQuickAdd,
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 32,
                    height: 32,
                    child: Icon(
                      Icons.add_rounded,
                      size: 18,
                      color: isSelected
                          ? AppColors.primaryDark
                          : AppColors.textSecondary,
                    ),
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

class _MacroValueText extends StatelessWidget {
  const _MacroValueText({
    required this.text,
    required this.highlighted,
    required this.highlightColor,
  });

  final String text;
  final bool highlighted;
  final Color highlightColor;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.tabular(
        highlighted
            ? AppTextStyles.labelChip.copyWith(color: highlightColor)
            : AppTextStyles.bodySmall,
      ),
    );
  }
}
