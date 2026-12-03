import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/sehati_card.dart';

/// Custom manual nutrition entry form with input validation for Screen 12.
class AddFoodCustomTab extends StatelessWidget {
  const AddFoodCustomTab({
    required this.formKey,
    required this.nameController,
    required this.servingController,
    required this.caloriesController,
    required this.proteinController,
    required this.carbsController,
    required this.fatController,
    required this.onApplyCustomFood,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController servingController;
  final TextEditingController caloriesController;
  final TextEditingController proteinController;
  final TextEditingController carbsController;
  final TextEditingController fatController;
  final VoidCallback onApplyCustomFood;

  @override
  Widget build(BuildContext context) {
    return SehatiCard(
      padding: AppSpacing.cardPadding,
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CustomTextField(
              label: 'Food / Recipe Name',
              hintText: "e.g. Grandma's Lentil Soup",
              controller: nameController,
              fillColor: AppColors.background,
              textInputAction: TextInputAction.next,
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a food or recipe name';
                }
                if (value.trim().length < 2) {
                  return 'Name must be at least 2 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.space12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: CustomTextField(
                    label: 'Serving (g/ml)',
                    hintText: '100',
                    controller: servingController,
                    fillColor: AppColors.background,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    validator: (String? value) => _validatePositiveNumber(
                      value,
                      fieldName: 'Serving',
                      allowZero: false,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.space12),
                Expanded(
                  child: CustomTextField(
                    label: 'Energy (kcal)',
                    hintText: '150',
                    controller: caloriesController,
                    fillColor: AppColors.background,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    validator: (String? value) => _validatePositiveNumber(
                      value,
                      fieldName: 'Calories',
                      allowZero: true,
                      maxValue: 5000,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: _MacroInputField(
                    label: 'Protein (g)',
                    labelColor: AppColors.primary,
                    hint: '12',
                    controller: proteinController,
                  ),
                ),
                const SizedBox(width: AppSpacing.space8),
                Expanded(
                  child: _MacroInputField(
                    label: 'Carbs (g)',
                    labelColor: AppColors.secondary,
                    hint: '20',
                    controller: carbsController,
                  ),
                ),
                const SizedBox(width: AppSpacing.space8),
                Expanded(
                  child: _MacroInputField(
                    label: 'Fat (g)',
                    labelColor: AppColors.textSecondary,
                    hint: '4',
                    controller: fatController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space16),
            CustomButton(
              text: 'Set Manual Macros',
              height: 46,
              leadingIcon: const Icon(Icons.done_all_rounded, size: 18),
              onPressed: onApplyCustomFood,
            ),
          ],
        ),
      ),
    );
  }

  static String? _validatePositiveNumber(
    String? value, {
    required String fieldName,
    required bool allowZero,
    double maxValue = 5000,
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }
    final double? parsed = double.tryParse(value.trim());
    if (parsed == null) {
      return 'Invalid';
    }
    if (allowZero ? parsed < 0 : parsed <= 0) {
      return allowZero ? 'Min 0' : 'Must be > 0';
    }
    if (parsed > maxValue) {
      return 'Max ${maxValue.toInt()}';
    }
    return null;
  }
}

class _MacroInputField extends StatelessWidget {
  const _MacroInputField({
    required this.label,
    required this.labelColor,
    required this.hint,
    required this.controller,
  });

  final String label;
  final Color labelColor;
  final String hint;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: AppTextStyles.labelChip.copyWith(color: labelColor),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          textAlign: TextAlign.center,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
          ],
          style: AppTextStyles.tabular(
            AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
          ),
          decoration: InputDecoration(
            hintText: hint,
            fillColor: AppColors.background,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space8,
              vertical: 10,
            ),
          ),
          validator: (String? value) {
            if (value == null || value.trim().isEmpty) return null;
            final double? parsed = double.tryParse(value.trim());
            if (parsed == null || parsed < 0 || parsed > 1000) {
              return 'Invalid';
            }
            return null;
          },
        ),
      ],
    );
  }
}
