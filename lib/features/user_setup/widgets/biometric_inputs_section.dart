import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/user_setup_models.dart';
import 'numeric_metric_input_box.dart';

/// Segmented control switching between Metric (kg / cm) and Imperial (lbs / ft-in).
class UnitSystemToggle extends StatelessWidget {
  const UnitSystemToggle({
    required this.selectedUnit,
    required this.onChanged,
    super.key,
  });

  final MeasurementUnit selectedUnit;
  final ValueChanged<MeasurementUnit> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: AppRadius.thumbnailBorderRadius,
        border: Border.all(color: AppColors.border, width: 0.8),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _UnitSegmentButton(
              label: 'Metric (kg / cm)',
              isSelected: selectedUnit == MeasurementUnit.metric,
              onTap: () => onChanged(MeasurementUnit.metric),
            ),
          ),
          Expanded(
            child: _UnitSegmentButton(
              label: 'Imperial (lbs / ft-in)',
              isSelected: selectedUnit == MeasurementUnit.imperial,
              onTap: () => onChanged(MeasurementUnit.imperial),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnitSegmentButton extends StatelessWidget {
  const _UnitSegmentButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppConstants.shortAnimation,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        boxShadow: isSelected ? AppShadows.level1 : AppShadows.level0,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 9,
              horizontal: AppSpacing.space8,
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelButton.copyWith(
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two-option pill selector for biological sex used in BMR calculations.
class BiologicalSexSelector extends StatelessWidget {
  const BiologicalSexSelector({
    required this.selectedSex,
    required this.onChanged,
    super.key,
  });

  final BiologicalSex selectedSex;
  final ValueChanged<BiologicalSex> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          'Biological Sex (for metabolic formula)',
          style: AppTextStyles.titleSmall,
        ),
        const SizedBox(height: AppSpacing.space8),
        Row(
          children: BiologicalSex.values.map((BiologicalSex sex) {
            final bool isSelected = sex == selectedSex;
            final bool isLast = sex == BiologicalSex.values.last;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: isLast ? 0 : AppSpacing.space8),
                child: AnimatedContainer(
                  duration: AppConstants.shortAnimation,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryContainer
                        : AppColors.surfaceVariant,
                    borderRadius: AppRadius.pillBorderRadius,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.35)
                          : AppColors.border,
                      width: 1,
                    ),
                    boxShadow: isSelected ? AppShadows.level1 : AppShadows.level0,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: AppRadius.pillBorderRadius,
                    child: InkWell(
                      onTap: () => onChanged(sex),
                      borderRadius: AppRadius.pillBorderRadius,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 11,
                          horizontal: AppSpacing.space8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              sex.icon,
                              size: 18,
                              color: isSelected
                                  ? AppColors.primaryDark
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                sex.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.labelButton.copyWith(
                                  color: isSelected
                                      ? AppColors.primaryDark
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

/// Numeric biometric input field styled for Age, Height, and Weight rows.
class BiometricMetricField extends StatelessWidget {
  const BiometricMetricField({
    required this.label,
    required this.unitSubtitle,
    required this.icon,
    required this.controller,
    required this.unitDisplay,
    required this.validator,
    super.key,
    this.hintText,
    this.useUnitPillBadge = true,
    this.allowDecimal = true,
    this.onChanged,
  });

  final String label;
  final String unitSubtitle;
  final IconData icon;
  final TextEditingController controller;
  final String unitDisplay;
  final FormFieldValidator<String> validator;
  final String? hintText;
  final bool useUnitPillBadge;
  final bool allowDecimal;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final Widget trailing = useUnitPillBadge
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Text(
              unitDisplay,
              style: AppTextStyles.labelButton.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          )
        : Text(
            unitDisplay,
            style: AppTextStyles.labelButton.copyWith(
              color: AppColors.textSecondary,
            ),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(label, style: AppTextStyles.titleSmall),
            Text(
              unitSubtitle,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        NumericMetricInputBox(
          controller: controller,
          leadingIcon: icon,
          trailing: trailing,
          validator: validator,
          hintText: hintText,
          allowDecimal: allowDecimal,
          onChanged: onChanged,
          textStyle: AppTextStyles.tabular(
            AppTextStyles.headlineMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
