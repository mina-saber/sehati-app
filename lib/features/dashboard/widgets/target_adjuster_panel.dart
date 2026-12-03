import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/dashboard_mock_data.dart';

/// Expandable target adjuster panel shown when tapping "Customize Targets" on Screen 08.
class TargetAdjusterPanel extends StatelessWidget {
  const TargetAdjusterPanel({
    required this.plan,
    required this.onDecreaseDeficit,
    required this.onIncreaseDeficit,
    required this.onProteinPriorityChanged,
    required this.onClose,
    super.key,
  });

  final PersonalizedPlanModel plan;
  final VoidCallback? onDecreaseDeficit;
  final VoidCallback? onIncreaseDeficit;
  final ValueChanged<ProteinPriority> onProteinPriorityChanged;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Text('Target Adjuster', style: AppTextStyles.titleSmall),
              InkWell(
                onTap: onClose,
                borderRadius: AppRadius.pillBorderRadius,
                child: const Padding(
                  padding: EdgeInsets.all(AppSpacing.space4),
                  child: Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          // Calorie Deficit Stepper Row
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space16,
              vertical: AppSpacing.space8,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Calorie Deficit',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Row(
                  children: <Widget>[
                    _StepIconButton(
                      icon: Icons.remove_rounded,
                      onTap: onDecreaseDeficit,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space12,
                      ),
                      child: Text(
                        '${plan.calorieDeficitKcal} kcal',
                        style: AppTextStyles.tabular(
                          AppTextStyles.labelButton.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    _StepIconButton(
                      icon: Icons.add_rounded,
                      onTap: onIncreaseDeficit,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          // Protein Priority Selector Row
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space16,
              vertical: AppSpacing.space12,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Protein Priority',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Wrap(
                  spacing: 6,
                  children: ProteinPriority.values.map((ProteinPriority option) {
                    final bool isSelected = option == plan.proteinPriority;
                    return ChoiceChip(
                      label: Text(
                        option == plan.proteinPriority
                            ? '${option.label} (${plan.proteinGrams}g)'
                            : option.label,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: isSelected
                              ? AppColors.primaryDark
                              : AppColors.textSecondary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                      selected: isSelected,
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onSelected: (_) => onProteinPriorityChanged(option),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepIconButton extends StatelessWidget {
  const _StepIconButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.pillBorderRadius,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: enabled ? AppColors.surfaceVariant : AppColors.background,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? AppColors.textPrimary : AppColors.textMuted,
        ),
      ),
    );
  }
}
