import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/profile_mock_data.dart';

/// Displays the user's biological objective, daily macro allowances,
/// biometrics, and dietary restrictions for Screen 22.
class BiologicalBlueprintCard extends StatelessWidget {
  const BiologicalBlueprintCard({
    required this.profile,
    required this.onEditTargetTap,
    super.key,
  });

  final ProfileOverviewData profile;
  final VoidCallback onEditTargetTap;

  @override
  Widget build(BuildContext context) {
    final bool isMetric = profile.unitSystem == MeasurementUnitSystem.metric;
    final String weightTransition = isMetric
        ? '${profile.currentWeightKg.toStringAsFixed(1)} → '
            '${profile.targetWeightKg.toStringAsFixed(1)} kg'
        : '${(profile.currentWeightKg * 2.20462).toStringAsFixed(1)} → '
            '${(profile.targetWeightKg * 2.20462).toStringAsFixed(1)} lbs';

    final String heightDisplay = isMetric
        ? '${profile.heightCm} cm'
        : _formatFeetInches(profile.heightCm);

    final List<MacroAllowanceItem> allowances = <MacroAllowanceItem>[
      MacroAllowanceItem(
        label: 'Energy',
        value: _formatCalories(profile.dailyCalories),
        unitOrShare: 'kcal',
        labelColor: AppColors.textSecondary,
      ),
      MacroAllowanceItem(
        label: 'Protein',
        value: '${profile.proteinGrams}g',
        unitOrShare: '${profile.proteinPercent}%',
        labelColor: AppColors.secondary,
      ),
      MacroAllowanceItem(
        label: 'Carbs',
        value: '${profile.carbsGrams}g',
        unitOrShare: '${profile.carbsPercent}%',
        labelColor: AppColors.accentAI,
      ),
      MacroAllowanceItem(
        label: 'Fats',
        value: '${profile.fatsGrams}g',
        unitOrShare: '${profile.fatsPercent}%',
        labelColor: AppColors.textSecondary,
      ),
    ];

    return SehatiCard(
      padding: AppSpacing.heroCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.monitor_heart_rounded,
                color: AppColors.primary,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: Text(
                  'Biological Blueprint',
                  style: AppTextStyles.titleLarge,
                ),
              ),
              TextButton.icon(
                onPressed: onEditTargetTap,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space8,
                    vertical: AppSpacing.space4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(
                  Icons.edit_note_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                label: Text(
                  'Edit Target',
                  style: AppTextStyles.labelChip.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          Container(
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Primary Objective',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      'Progress: ${profile.progressPercent}%',
                      style: AppTextStyles.labelChip.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        profile.primaryObjective,
                        style: AppTextStyles.titleSmall,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Text(
                      weightTransition,
                      style: AppTextStyles.tabular(
                        AppTextStyles.labelButton.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space8),
                ClipRRect(
                  borderRadius: AppRadius.pillBorderRadius,
                  child: LinearProgressIndicator(
                    value: (profile.progressPercent.clamp(0, 100)) / 100.0,
                    minHeight: AppConstants.macroProgressBarHeight,
                    backgroundColor: AppColors.border,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space16),
          Text(
            'DAILY TARGET ALLOWANCES',
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          Row(
            children: List<Widget>.generate(allowances.length, (int index) {
              final MacroAllowanceItem item = allowances[index];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index < allowances.length - 1 ? AppSpacing.space8 : 0,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelChip.copyWith(
                            color: item.labelColor,
                            fontSize: 11.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.tabular(AppTextStyles.titleSmall),
                        ),
                        Text(
                          item.unitOrShare,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.space12),
          Row(
            children: <Widget>[
              Expanded(
                child: _BiometricMiniBox(
                  icon: Icons.person_outline_rounded,
                  label: 'Age & Height',
                  value: '${profile.ageYears} yrs • $heightDisplay',
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: _BiometricMiniBox(
                  icon: Icons.directions_run_rounded,
                  label: 'Activity Tier',
                  value: profile.activityTier,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.space12),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.restaurant_menu_rounded,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(width: AppSpacing.space8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Dietary Style & Allergens',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: <Widget>[
                          ...profile.dietaryTags.map(
                            (String tag) => _DietaryTagChip(
                              label: tag,
                              backgroundColor: AppColors.border.withValues(
                                alpha: 0.7,
                              ),
                              textColor: AppColors.textPrimary,
                            ),
                          ),
                          ...profile.allergenTags.map(
                            (String tag) => _DietaryTagChip(
                              label: tag,
                              backgroundColor: AppColors.errorContainer,
                              textColor: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatCalories(int calories) {
    final String raw = calories.toString();
    if (raw.length <= 3) return raw;
    return '${raw.substring(0, raw.length - 3)},${raw.substring(raw.length - 3)}';
  }

  static String _formatFeetInches(int cm) {
    final int totalInches = (cm / 2.54).round();
    final int feet = totalInches ~/ 12;
    final int inches = totalInches % 12;
    return "$feet'$inches\"";
  }
}

class _BiometricMiniBox extends StatelessWidget {
  const _BiometricMiniBox({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: AppColors.textMuted),
          const SizedBox(width: AppSpacing.space8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelButton,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DietaryTagChip extends StatelessWidget {
  const _DietaryTagChip({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelChip.copyWith(
          color: textColor,
          fontSize: 11.5,
        ),
      ),
    );
  }
}
