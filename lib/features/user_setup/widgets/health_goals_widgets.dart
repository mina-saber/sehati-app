import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/user_setup_mock_data.dart';
import '../data/user_setup_models.dart';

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
class TargetWeightCard extends StatefulWidget {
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
  State<TargetWeightCard> createState() => _TargetWeightCardState();
}

class _TargetWeightCardState extends State<TargetWeightCard> {
  final FocusNode _focusNode = FocusNode();
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (mounted) {
      setState(() => _hasFocus = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isWarning = widget.paceSummary.isWarning;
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
                'Current: ${widget.currentWeightDisplay}',
                style: AppTextStyles.labelChip.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space8),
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
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _hasFocus
                          ? AppColors.surface
                          : AppColors.surfaceVariant.withValues(alpha: 0.65),
                      borderRadius: AppRadius.thumbnailBorderRadius,
                      border: Border.all(
                        color: hasError
                            ? AppColors.error
                            : (_hasFocus
                                ? AppColors.primary
                                : Colors.transparent),
                        width: hasError || _hasFocus ? 1.4 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.monitor_weight_outlined,
                          color: AppColors.textSecondary,
                          size: 22,
                        ),
                        const SizedBox(width: AppSpacing.space12),
                        Expanded(
                          child: TextField(
                            controller: widget.controller,
                            focusNode: _focusNode,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d{0,1}'),
                              ),
                            ],
                            onChanged: (String value) {
                              fieldState.didChange(value);
                              widget.onChanged(value);
                            },
                            style: AppTextStyles.tabular(
                              AppTextStyles.displayMedium.copyWith(
                                fontSize: 26,
                                height: 32 / 26,
                              ),
                            ),
                            decoration: const InputDecoration(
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
                        Material(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                          child: InkWell(
                            onTap: widget.onToggleUnit,
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.xs),
                                boxShadow: AppShadows.level1,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    widget.unitLabel,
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
                              widget.paceSummary.title,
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
                            widget.paceSummary.rateLabel,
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
                        widget.paceSummary.subtitle,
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

/// Shared pill chip used for dietary preferences and allergy exclusions.
class SelectablePillChip extends StatelessWidget {
  const SelectablePillChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    super.key,
    this.icon,
    this.selectedBackgroundColor = AppColors.primary,
    this.selectedForegroundColor = AppColors.onPrimary,
    this.unselectedBackgroundColor = AppColors.surfaceVariant,
    this.unselectedForegroundColor = AppColors.textSecondary,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color selectedBackgroundColor;
  final Color selectedForegroundColor;
  final Color unselectedBackgroundColor;
  final Color unselectedForegroundColor;

  @override
  Widget build(BuildContext context) {
    final Color bg =
        isSelected ? selectedBackgroundColor : unselectedBackgroundColor;
    final Color fg =
        isSelected ? selectedForegroundColor : unselectedForegroundColor;

    return AnimatedContainer(
      duration: AppConstants.shortAnimation,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pillBorderRadius,
        boxShadow: isSelected ? AppShadows.level1 : AppShadows.level0,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.pillBorderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.pillBorderRadius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: 16, color: fg),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: AppTextStyles.labelButton.copyWith(
                    color: fg,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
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

/// Modal bottom sheet allowing users to add custom allergy/exclusion tags.
Future<String?> showAddCustomAllergySheet(
  BuildContext context, {
  required List<String> existingLabels,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: AppRadius.bottomSheetBorderRadius,
    ),
    builder: (BuildContext sheetContext) {
      return _AddCustomAllergySheetContent(existingLabels: existingLabels);
    },
  );
}

class _AddCustomAllergySheetContent extends StatefulWidget {
  const _AddCustomAllergySheetContent({required this.existingLabels});

  final List<String> existingLabels;

  @override
  State<_AddCustomAllergySheetContent> createState() =>
      _AddCustomAllergySheetContentState();
}

class _AddCustomAllergySheetContentState
    extends State<_AddCustomAllergySheetContent> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();

  static const List<String> _quickSuggestions = <String>[
    'Soy-Free',
    'Egg-Free',
    'Sesame',
    'Lactose-Free',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit([String? preset]) {
    if (preset != null) {
      Navigator.of(context).pop(preset);
      return;
    }
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final Set<String> existingLower =
        widget.existingLabels.map((String e) => e.toLowerCase()).toSet();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenMargin,
        AppSpacing.space16,
        AppSpacing.screenMargin,
        AppSpacing.space24 + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: AppRadius.pillBorderRadius,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space16),
            const Text(
              'Add Allergy or Exclusion',
              style: AppTextStyles.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.space4),
            const Text(
              'We will filter out matching ingredients from meal plans.',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.space16),
            CustomTextField(
              controller: _controller,
              label: 'Ingredient or Exclusion',
              hintText: 'e.g. Peanuts, Sesame, Soy-Free',
              prefixIcon: const Icon(Icons.shield_outlined),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: (String? value) {
                final String trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) {
                  return 'Please enter an allergy or exclusion';
                }
                if (trimmed.length < 2) {
                  return 'Enter at least 2 characters';
                }
                if (existingLower.contains(trimmed.toLowerCase())) {
                  return '"$trimmed" is already in your list';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.space12),
            Wrap(
              spacing: AppSpacing.space8,
              runSpacing: AppSpacing.space8,
              children: _quickSuggestions
                  .where((String s) => !existingLower.contains(s.toLowerCase()))
                  .map(
                    (String suggestion) => ActionChip(
                      label: Text('+ $suggestion'),
                      onPressed: () => _submit(suggestion),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.space20),
            CustomButton(
              text: 'Add Exclusion',
              onPressed: () => _submit(),
            ),
          ],
        ),
      ),
    );
  }
}

/// 2x2 Daily Meal Cadence selector card.
class MealCadenceCardGrid extends StatelessWidget {
  const MealCadenceCardGrid({
    required this.options,
    required this.selectedId,
    required this.onSelected,
    super.key,
  });

  final List<MealCadenceOption> options;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SehatiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Daily Meal Cadence',
                      style: AppTextStyles.titleSmall,
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Helps distribute energy & hunger cues',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: AppColors.surfaceVariant,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.restaurant_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          for (int rowIndex = 0; rowIndex < options.length; rowIndex += 2) ...<Widget>[
            if (rowIndex > 0) const SizedBox(height: AppSpacing.space8),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: _CadenceTile(
                      option: options[rowIndex],
                      isSelected: options[rowIndex].id == selectedId,
                      onTap: () => onSelected(options[rowIndex].id),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Expanded(
                    child: rowIndex + 1 < options.length
                        ? _CadenceTile(
                            option: options[rowIndex + 1],
                            isSelected: options[rowIndex + 1].id == selectedId,
                            onTap: () => onSelected(options[rowIndex + 1].id),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CadenceTile extends StatelessWidget {
  const _CadenceTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final MealCadenceOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppConstants.shortAnimation,
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primary
            : AppColors.surfaceVariant.withValues(alpha: 0.65),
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
            padding: const EdgeInsets.all(AppSpacing.space12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        option.title,
                        style: AppTextStyles.labelChip.copyWith(
                          color: isSelected
                              ? AppColors.onPrimary
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: AppColors.onPrimary,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  option.subtitle,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: isSelected
                        ? AppColors.onPrimary.withValues(alpha: 0.85)
                        : AppColors.textSecondary,
                    letterSpacing: 0,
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
