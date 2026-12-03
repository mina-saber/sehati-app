import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/user_setup_mock_data.dart';
import '../data/user_setup_models.dart';
import 'numeric_metric_input_box.dart';

/// Selectable primary health focus card (Lose / Maintain / Gain).
class GoalFocusCard extends StatelessWidget {
  const GoalFocusCard({
    required this.goal,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final HealthGoalFocus goal;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SehatiCard(
      onTap: onTap,
      backgroundColor: isSelected
          ? AppColors.surface
          : AppColors.surfaceVariant.withValues(alpha: 0.45),
      borderColor: isSelected
          ? AppColors.primary.withValues(alpha: 0.35)
          : AppColors.border,
      elevation:
          isSelected ? SehatiElevationLevel.level1 : SehatiElevationLevel.level0,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primaryContainer
                  : AppColors.surfaceVariant,
              borderRadius: AppRadius.thumbnailBorderRadius,
            ),
            child: Icon(
              goal.icon,
              size: 22,
              color:
                  isSelected ? AppColors.primaryDark : AppColors.textSecondary,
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
                        goal.title,
                        style: AppTextStyles.titleSmall.copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 22,
                      color:
                          isSelected ? AppColors.primary : AppColors.textMuted,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  goal.description,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (goal.badgeLabel != null && isSelected) ...<Widget>[
                  const SizedBox(height: AppSpacing.space8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: AppRadius.pillBorderRadius,
                        ),
                        child: Text(
                          goal.badgeLabel!,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (goal.badgeNote != null)
                        Text(
                          goal.badgeNote!,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Target weight input card paired with a dynamic weekly pace summary.
class TargetWeightCard extends StatelessWidget {
  const TargetWeightCard({
    required this.controller,
    required this.currentWeightDisplay,
    required this.unitLabel,
    required this.paceSummary,
    required this.validator,
    required this.onChanged,
    required this.onToggleUnit,
    super.key,
  });

  final TextEditingController controller;
  final String currentWeightDisplay;
  final String unitLabel;
  final WeightPaceSummary paceSummary;
  final FormFieldValidator<String> validator;
  final ValueChanged<String> onChanged;
  final VoidCallback onToggleUnit;

  @override
  Widget build(BuildContext context) {
    final bool isWarning = paceSummary.isWarning;
    final Color paceCircleBg =
        isWarning ? AppColors.warningContainer : AppColors.secondaryContainer;
    final Color paceIconColor =
        isWarning ? AppColors.warning : AppColors.secondary;
    final Color paceRateColor =
        isWarning ? AppColors.warning : AppColors.primary;

    return SehatiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Flexible(
                child: Text(
                  'Target Weight Goal',
                  style: AppTextStyles.titleSmall,
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Text(
                'Current: $currentWeightDisplay',
                style: AppTextStyles.labelChip.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space8),
          NumericMetricInputBox(
            controller: controller,
            leadingIcon: Icons.monitor_weight_outlined,
            leadingIconColor: AppColors.textSecondary,
            verticalPadding: 10,
            validator: validator,
            onChanged: onChanged,
            textStyle: AppTextStyles.tabular(
              AppTextStyles.displayMedium.copyWith(
                fontSize: 26,
                height: 32 / 26,
              ),
            ),
            trailing: Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.xs),
              child: InkWell(
                onTap: onToggleUnit,
                borderRadius: BorderRadius.circular(AppRadius.xs),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    boxShadow: AppShadows.level1,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        unitLabel,
                        style: AppTextStyles.labelButton.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.unfold_more_rounded,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          Container(
            padding: const EdgeInsets.all(AppSpacing.space12),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: paceCircleBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isWarning
                        ? Icons.warning_amber_rounded
                        : Icons.speed_rounded,
                    size: 18,
                    color: paceIconColor,
                  ),
                ),
                const SizedBox(width: AppSpacing.space8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              paceSummary.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelChip.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.space8),
                          Text(
                            paceSummary.rateLabel,
                            style: AppTextStyles.tabular(
                              AppTextStyles.labelChip.copyWith(
                                color: paceRateColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        paceSummary.subtitle,
                        maxLines: 2,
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
        ],
      ),
    );
  }
}

/// Visual culinary banner anchoring the meal customization section.
class LifestyleMealBanner extends StatelessWidget {
  const LifestyleMealBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 128,
      decoration: BoxDecoration(
        borderRadius: AppRadius.thumbnailBorderRadius,
        boxShadow: AppShadows.level1,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.thumbnailBorderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Image.asset(
              UserSetupMockData.healthyMealBannerAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: AppColors.primaryContainer,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.restaurant_menu_rounded,
                  size: 40,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: <Color>[
                    AppColors.textPrimary.withValues(alpha: 0.82),
                    AppColors.textPrimary.withValues(alpha: 0.30),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Padding(
              padding: AppSpacing.cardPadding,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Precision Macro Crafting',
                    style: AppTextStyles.labelChip.copyWith(
                      color: AppColors.onPrimary.withValues(alpha: 0.92),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Every meal tailored to your body's rhythm",
                    style: AppTextStyles.titleSmall.copyWith(
                      color: AppColors.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
