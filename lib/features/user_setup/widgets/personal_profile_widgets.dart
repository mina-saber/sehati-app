import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/user_setup_models.dart';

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

/// Three-option pill selector for biological sex used in BMR calculations.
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
class BiometricMetricField extends StatefulWidget {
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
  State<BiometricMetricField> createState() => _BiometricMetricFieldState();
}

class _BiometricMetricFieldState extends State<BiometricMetricField> {
  final FocusNode _focusNode = FocusNode();
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() => _hasFocus = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(widget.label, style: AppTextStyles.titleSmall),
            Text(
              widget.unitSubtitle,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        FormField<String>(
          initialValue: widget.controller.text,
          validator: (_) => widget.validator(widget.controller.text),
          builder: (FormFieldState<String> fieldState) {
            final bool hasError = fieldState.hasError;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AnimatedContainer(
                  duration: AppConstants.shortAnimation,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space16,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: _hasFocus
                        ? AppColors.surface
                        : AppColors.surfaceVariant.withValues(alpha: 0.72),
                    borderRadius: AppRadius.thumbnailBorderRadius,
                    border: Border.all(
                      color: hasError
                          ? AppColors.error
                          : (_hasFocus
                              ? AppColors.primary
                              : Colors.transparent),
                      width: hasError || _hasFocus ? 1.4 : 1.0,
                    ),
                    boxShadow: _hasFocus ? AppShadows.level1 : AppShadows.level0,
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(widget.icon, size: 20, color: AppColors.primary),
                      const SizedBox(width: AppSpacing.space12),
                      Expanded(
                        child: TextField(
                          controller: widget.controller,
                          focusNode: _focusNode,
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: widget.allowDecimal,
                          ),
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.allow(
                              widget.allowDecimal
                                  ? RegExp(r'^\d*\.?\d{0,1}')
                                  : RegExp(r'^\d*'),
                            ),
                          ],
                          onChanged: (String value) {
                            fieldState.didChange(value);
                            widget.onChanged?.call(value);
                          },
                          style: AppTextStyles.tabular(
                            AppTextStyles.headlineMedium.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          decoration: InputDecoration(
                            hintText: widget.hintText,
                            hintStyle: AppTextStyles.headlineMedium.copyWith(
                              color: AppColors.textMuted,
                            ),
                            isDense: true,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space8),
                      if (widget.useUnitPillBadge)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                          ),
                          child: Text(
                            widget.unitDisplay,
                            style: AppTextStyles.labelButton.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        )
                      else
                        Text(
                          widget.unitDisplay,
                          style: AppTextStyles.labelButton.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (hasError) ...<Widget>[
                  const SizedBox(height: 5),
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      fieldState.errorText!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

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
