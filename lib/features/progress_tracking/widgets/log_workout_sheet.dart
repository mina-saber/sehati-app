import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../data/progress_mock_data.dart';

/// Bottom sheet used both for presets (with quick duration chips up to 2+ hrs
/// and editable calories) and for custom workouts. Pops a [WorkoutEntry].
class LogWorkoutSheet extends StatefulWidget {
  const LogWorkoutSheet({super.key, this.preset});

  final ActivityPreset? preset;

  @override
  State<LogWorkoutSheet> createState() => _LogWorkoutSheetState();
}

class _LogWorkoutSheetState extends State<LogWorkoutSheet> {
  static const List<int> _quickDurations = <int>[15, 30, 45, 60, 90, 120];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _minutesCtrl = TextEditingController(text: '30');
  late final TextEditingController _kcalCtrl;
  bool _kcalManuallyEdited = false;

  bool get _isCustom => widget.preset == null;

  @override
  void initState() {
    super.initState();
    final ActivityPreset? p = widget.preset;
    final int initialKcal = p != null ? (30 * p.kcalPerMin).round() : 220;
    _kcalCtrl = TextEditingController(text: '$initialKcal');
    _minutesCtrl.addListener(_onMinutesChanged);
  }

  void _onMinutesChanged() {
    if (_kcalManuallyEdited) return;
    final int? mins = int.tryParse(_minutesCtrl.text.trim());
    if (mins == null || mins <= 0) return;
    final double rate = widget.preset?.kcalPerMin ?? 5.5;
    final int estimated = (mins * rate).round();
    _kcalCtrl.text = '$estimated';
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _minutesCtrl.removeListener(_onMinutesChanged);
    _nameCtrl.dispose();
    _minutesCtrl.dispose();
    _kcalCtrl.dispose();
    super.dispose();
  }

  String _durationChipLabel(BuildContext context, int mins) {
    if (!context.isArabic) {
      return switch (mins) {
        60 => '1 hr',
        90 => '1.5 hrs',
        120 => '2 hrs',
        _ => '${mins}m',
      };
    }
    return switch (mins) {
      60 => 'ساعة',
      90 => 'ساعة ونص',
      120 => 'ساعتين',
      _ => '$mins د',
    };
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
    if (n == null) {
      return context.tr('Enter a valid number', 'أدخل رقماً صحيحاً');
    }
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
    final int kcal = int.parse(_kcalCtrl.text.trim());
    final String time = formatTime(TimeOfDay.now());
    final String id = DateTime.now().microsecondsSinceEpoch.toString();
    final ActivityPreset? p = widget.preset;

    if (p != null) {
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
          kcal: kcal,
          minutes: minutes,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final ActivityPreset? p = widget.preset;
    final int currentMins = int.tryParse(_minutesCtrl.text.trim()) ?? 0;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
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
                      hintText: context.tr(
                        'e.g. Gym Push Day',
                        'مثال: تمرين جيم أو جري',
                      ),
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
                          return context.tr(
                            'Max 40 characters',
                            'بحد أقصى ٤٠ حرفاً',
                          );
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.space12),
                  ],
                  Text(
                    context.tr('Quick Duration', 'مدة سريعة'),
                    style: AppTextStyles.labelButton.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  Wrap(
                    spacing: AppSpacing.space8,
                    runSpacing: AppSpacing.space8,
                    children: _quickDurations.map((int mins) {
                      final bool selected = currentMins == mins;
                      return ChoiceChip(
                        label: Text(_durationChipLabel(context, mins)),
                        selected: selected,
                        selectedColor: AppColors.primaryContainer,
                        onSelected: (_) {
                          _kcalManuallyEdited = false;
                          _minutesCtrl.text = '$mins';
                          setState(() {});
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: CustomTextField(
                          controller: _minutesCtrl,
                          label: context.tr(
                            'Duration (mins)',
                            'المدة (بالدقائق)',
                          ),
                          hintText: '60',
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
                      ),
                      const SizedBox(width: AppSpacing.space12),
                      Expanded(
                        child: CustomTextField(
                          controller: _kcalCtrl,
                          label: context.tr(
                            'Calories (kcal)',
                            'السعرات (سعرة)',
                          ),
                          hintText: '220',
                          keyboardType: TextInputType.number,
                          fillColor: colors.surfaceContainerHighest,
                          onChanged: (_) => _kcalManuallyEdited = true,
                          validator: (String? v) => _intValidator(
                            context,
                            v,
                            context.tr('Calories', 'السعرات'),
                            1,
                            5000,
                          ),
                        ),
                      ),
                    ],
                  ),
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
      ),
    );
  }
}
