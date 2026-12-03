import 'package:flutter/material.dart';

import '../data/progress_mock_data.dart';
import 'pt_colors.dart';

/// Bottom sheet used both for presets (minutes only) and for the custom
/// workout (name + minutes + kcal). Pops a [WorkoutEntry] on success.
class LogWorkoutSheet extends StatefulWidget {
  const LogWorkoutSheet({super.key, this.preset});

  final ActivityPreset? preset;

  @override
  State<LogWorkoutSheet> createState() => _LogWorkoutSheetState();
}

class _LogWorkoutSheetState extends State<LogWorkoutSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _minutesCtrl = TextEditingController(text: '30');
  final _kcalCtrl = TextEditingController();

  bool get _isCustom => widget.preset == null;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _minutesCtrl.dispose();
    _kcalCtrl.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String label, {String? suffix}) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c, width: 1.2),
        );
    return InputDecoration(
      labelText: label,
      suffixText: suffix,
      filled: true,
      fillColor: PtColors.lavenderSoft,
      border: border(Colors.transparent),
      enabledBorder: border(Colors.transparent),
      focusedBorder: border(PtColors.primary),
      errorBorder: border(Colors.redAccent),
      focusedErrorBorder: border(Colors.redAccent),
    );
  }

  String? _intValidator(String? v, String field, int min, int max) {
    if (v == null || v.trim().isEmpty) return '$field is required';
    final n = int.tryParse(v.trim());
    if (n == null) return 'Enter a valid number';
    if (n < min || n > max) return '$field must be between $min and $max';
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final minutes = int.parse(_minutesCtrl.text.trim());
    final time = formatTime(TimeOfDay.now());
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final p = widget.preset;

    if (p != null) {
      final kcal = (minutes * p.kcalPerMin).round();
      final steps = minutes * p.stepsPerMin;
      final detail = steps > 0
          ? '$minutes mins • ${formatNumber(steps)} steps • $time'
          : '$minutes mins • ${p.effort} • $time';
      Navigator.of(context).pop(WorkoutEntry(
        id: id,
        title: p.name,
        detail: detail,
        kcal: kcal,
        minutes: minutes,
        steps: steps,
        icon: p.icon,
      ));
    } else {
      Navigator.of(context).pop(WorkoutEntry(
        id: id,
        title: _nameCtrl.text.trim(),
        detail: '$minutes mins • Custom • $time',
        kcal: int.parse(_kcalCtrl.text.trim()),
        minutes: minutes,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.preset;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: PtColors.grid,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  p == null ? 'Log Custom Workout' : 'Log ${p.name}',
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: PtColors.ink),
                ),
                const SizedBox(height: 16),
                if (_isCustom) ...[
                  TextFormField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: _decoration('Workout name'),
                    validator: (v) {
                      final t = v?.trim() ?? '';
                      if (t.isEmpty) return 'Workout name is required';
                      if (t.length > 40) return 'Max 40 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _minutesCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _decoration('Duration', suffix: 'mins'),
                  validator: (v) => _intValidator(v, 'Duration', 1, 600),
                ),
                if (_isCustom) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _kcalCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _decoration('Calories burned', suffix: 'kcal'),
                    validator: (v) => _intValidator(v, 'Calories', 1, 5000),
                  ),
                ],
                const SizedBox(height: 20),
                Material(
                  color: PtColors.primary,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _submit,
                    child: const SizedBox(
                      height: 48,
                      width: double.infinity,
                      child: Center(
                        child: Text('Log Workout',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.white)),
                      ),
                    ),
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
