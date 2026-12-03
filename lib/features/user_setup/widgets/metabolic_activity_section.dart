import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/user_setup_models.dart';

/// Live-updating Basal Metabolic Rate summary banner.
class BmrEstimateBanner extends StatelessWidget {
  const BmrEstimateBanner({required this.formattedBmr, super.key});

  final String formattedBmr;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space16,
        vertical: AppSpacing.space12,
      ),
      decoration: BoxDecoration(
        color: AppColors.accentAIContainer,
        borderRadius: AppRadius.thumbnailBorderRadius,
        border: Border.all(
          color: AppColors.accentAI.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.accentAI.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bolt_rounded,
              size: 19,
              color: AppColors.accentAI,
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Estimated Basal Metabolic Rate',
                  style: AppTextStyles.labelChip.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$formattedBmr kcal / day',
                  style: AppTextStyles.tabular(
                    AppTextStyles.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Text(
            'BMR',
            style: AppTextStyles.labelChip.copyWith(
              color: AppColors.accentAI,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Selectable activity level card with TDEE multiplier badge.
class ActivityLevelCard extends StatelessWidget {
  const ActivityLevelCard({
    required this.level,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final ActivityLevel level;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SehatiCard(
      onTap: onTap,
      backgroundColor: isSelected ? AppColors.primary : AppColors.surface,
      borderColor: isSelected ? AppColors.primaryDark : AppColors.border,
      elevation:
          isSelected ? SehatiElevationLevel.level2 : SehatiElevationLevel.level1,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color:
                  isSelected ? AppColors.primaryDark : AppColors.surfaceVariant,
              borderRadius: AppRadius.thumbnailBorderRadius,
            ),
            child: Icon(
              level.icon,
              size: 22,
              color: isSelected ? AppColors.onPrimary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.space16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        level.title,
                        style: AppTextStyles.titleSmall.copyWith(
                          color: isSelected
                              ? AppColors.onPrimary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    if (isSelected)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: AppRadius.pillBorderRadius,
                        ),
                        child: Text(
                          '${level.multiplierLabel} • Active',
                          style: AppTextStyles.labelChip.copyWith(
                            color: AppColors.primaryDark,
                            fontSize: 11,
                          ),
                        ),
                      )
                    else
                      Text(
                        level.multiplierLabel,
                        style: AppTextStyles.labelChip.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  level.description,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isSelected
                        ? AppColors.onPrimary.withValues(alpha: 0.9)
                        : AppColors.textSecondary,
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

/// Informational footnote citing the Mifflin-St Jeor equation.
class MifflinEquationNote extends StatelessWidget {
  const MifflinEquationNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: AppRadius.thumbnailBorderRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.science_rounded,
            size: 22,
            color: AppColors.secondary,
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
                children: <InlineSpan>[
                  const TextSpan(text: 'Calculations adhere to the '),
                  TextSpan(
                    text: 'Mifflin-St Jeor equation',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const TextSpan(
                    text:
                        ', endorsed by the Academy of Nutrition and Dietetics.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
