import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/user_setup_models.dart';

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
          for (int rowIndex = 0;
              rowIndex < options.length;
              rowIndex += 2) ...<Widget>[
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
