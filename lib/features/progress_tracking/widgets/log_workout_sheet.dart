import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../data/progress_mock_data.dart';

/// Bottom sheet used both for presets (minutes only) and for the custom
/// workout (name + minutes + kcal). Pops a [WorkoutEntry] on success.
class LogWorkoutSheet extends StatefulWidget {
  const LogWorkoutSheet({super.key, this.preset});

  final ActivityPreset? preset;

  @override
  State<LogWorkoutSheet> createState() => _LogWorkoutSheetState();
}

class _LogWorkoutSheetState extends State<LogWorkoutSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _minutesCtrl = TextEditingController(text: '30');
  final TextEditingController _kcalCtrl = TextEditingController();

  bool get _isCustom => widget.preset == null;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _minutesCtrl.dispose();
    _kcalCtrl.dispose();
    super.dispose();
  }

  String? _intValidator(
    BuildContext context,
    String? v,
    String field,
    int min,
    int max,
  ) {
    if (v == null || v.trim().isEmpty) {
      return context.tr('$field is required', '$field مطلوب');
    }
    final int? n = int.tryParse(v.trim());
    if (n == null) return context.tr('Enter a valid number', 'أدخل رقماً صحيحاً');
    if (n < min || n > max) {
      return context.tr(
        '$field must be between $min and $max',
        'يجب أن يكون $field بين $min و$max',
      );
    }
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final int minutes = int.parse(_minutesCtrl.text.trim());
    final String time = formatTime(TimeOfDay.now());
    final String id = DateTime.now().microsecondsSinceEpoch.toString();
    final ActivityPreset? p = widget.preset;

    if (p != null) {
      final int kcal = (minutes * p.kcalPerMin).round();
      final int steps = minutes * p.stepsPerMin;
      final String detail = steps > 0
          ? '$minutes mins • ${formatNumber(steps)} steps • $time'
          : '$minutes mins • ${p.effort} • $time';
      Navigator.of(context).pop(
        WorkoutEntry(
          id: id,
          title: p.name,
          detail: detail,
          kcal: kcal,
          minutes: minutes,
          steps: steps,
          icon: p.icon,
        ),
      );
    } else {
      Navigator.of(context).pop(
        WorkoutEntry(
          id: id,
          title: _nameCtrl.text.trim(),
          detail: '$minutes mins • Custom • $time',
          kcal: int.parse(_kcalCtrl.text.trim()),
          minutes: minutes,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final ActivityPreset? p = widget.preset;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenMargin,
          AppSpacing.space12,
          AppSpacing.screenMargin,
          AppSpacing.space20,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadius.bottomSheetBorderRadius,
        ),
        child: SafeArea(
          top: false,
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
                      color: colors.outline,
                      borderRadius: AppRadius.pillBorderRadius,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space16),
                Text(
                  p == null
                      ? context.tr('Log Custom Workout', 'تسجيل تمرين مخصص')
                      : context.tr('Log ${p.name}', 'تسجيل ${p.name}'),
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space16),
                if (_isCustom) ...<Widget>[
                  CustomTextField(
                    controller: _nameCtrl,
                    label: context.tr('Workout name', 'اسم التمرين'),
                    hintText: context.tr('e.g. Evening Jog', 'مثال: جري مسائي'),
                    fillColor: colors.surfaceContainerHighest,
                    validator: (String? v) {
                      final String t = v?.trim() ?? '';
                      if (t.isEmpty) {
                        return context.tr(
                          'Workout name is required',
                          'اسم التمرين مطلوب',
                        );
                      }
                      if (t.length > 40) {
                        return context.tr('Max 40 characters', 'بحد أقصى ٤٠ حرفاً');
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.space12),
                ],
                CustomTextField(
                  controller: _minutesCtrl,
                  label: context.tr('Duration (mins)', 'المدة (بالدقائق)'),
                  hintText: '30',
                  keyboardType: TextInputType.number,
                  fillColor: colors.surfaceContainerHighest,
                  validator: (String? v) => _intValidator(
                    context,
                    v,
                    context.tr('Duration', 'المدة'),
                    1,
                    600,
                  ),
                ),
                if (_isCustom) ...<Widget>[
                  const SizedBox(height: AppSpacing.space12),
                  CustomTextField(
                    controller: _kcalCtrl,
                    label: context.tr('Calories burned (kcal)', 'السعرات المحروقة'),
                    hintText: '220',
                    keyboardType: TextInputType.number,
                    fillColor: colors.surfaceContainerHighest,
                    validator: (String? v) => _intValidator(
                      context,
                      v,
                      context.tr('Calories', 'السعرات'),
                      1,
                      5000,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.space20),
                CustomButton(
                  text: context.tr('Log Workout', 'تسجيل التمرين'),
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
