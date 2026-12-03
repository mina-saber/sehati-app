import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/food_scanner_mock_data.dart';

/// Two-column Demo Preset Meals selector shown below the scanner viewfinder.
class ScannerPresetSelector extends StatelessWidget {
  const ScannerPresetSelector({
    required this.presets,
    required this.selectedMealId,
    required this.onSelectPreset,
    super.key,
  });

  final List<ScannerPresetMeal> presets;
  final String selectedMealId;
  final ValueChanged<ScannerPresetMeal> onSelectPreset;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              'DEMO PRESET MEALS',
              style: AppTextStyles.labelChip.copyWith(
                color: AppColors.textSecondary,
                letterSpacing: 0.7,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.auto_awesome_rounded,
                  size: 14.0,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 4.0),
                Text(
                  'Instant Mode',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space8),
        Row(
          children: <Widget>[
            for (int i = 0; i < presets.length; i++) ...<Widget>[
              Expanded(
                child: _PresetMealCard(
                  meal: presets[i],
                  isSelected: presets[i].id == selectedMealId,
                  onTap: () => onSelectPreset(presets[i]),
                ),
              ),
              if (i < presets.length - 1)
                const SizedBox(width: AppSpacing.space8),
            ],
          ],
        ),
      ],
    );
  }
}

class _PresetMealCard extends StatelessWidget {
  const _PresetMealCard({
    required this.meal,
    required this.isSelected,
    required this.onTap,
  });

  final ScannerPresetMeal meal;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(AppRadius.md);

    return AnimatedContainer(
      duration: AppConstants.shortAnimation,
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.secondaryContainer.withValues(alpha: 0.5)
            : AppColors.surface,
        borderRadius: radius,
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 2.0 : 1.0,
        ),
        boxShadow: AppShadows.level1,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space8),
            child: Row(
              children: <Widget>[
                ClipRRect(
                  borderRadius: AppRadius.thumbnailBorderRadius,
                  child: SizedBox(
                    width: 46.0,
                    height: 46.0,
                    child: Image.asset(
                      meal.imageAssetPath,
                      fit: BoxFit.cover,
                      errorBuilder: (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                      ) {
                        return Container(
                          color: AppColors.surfaceVariant,
                          child: const Icon(
                            Icons.restaurant_rounded,
                            size: 20.0,
                            color: AppColors.primary,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.space8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        meal.shortTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelChip.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        meal.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
