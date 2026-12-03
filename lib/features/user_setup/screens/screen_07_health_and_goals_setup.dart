import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/user_setup_mock_data.dart';
import '../data/user_setup_models.dart';
import '../widgets/dietary_and_cadence_section.dart';
import '../widgets/goal_and_target_section.dart';
import '../widgets/setup_step_header.dart';

/// Screen 07: Health and Goals Setup (Step 2 of 3).
///
/// Captures primary health focus, target weight goal, dietary preference,
/// allergies/exclusions, and daily meal cadence.
class HealthAndGoalsSetupScreen extends StatefulWidget {
  const HealthAndGoalsSetupScreen({
    super.key,
    this.profileData,
    this.initialData,
    this.onBack,
    this.onGeneratePlan,
  });

  final UserProfileSetupData? profileData;
  final HealthGoalsSetupData? initialData;
  final VoidCallback? onBack;
  final ValueChanged<HealthGoalsSetupData>? onGeneratePlan;

  @override
  State<HealthAndGoalsSetupScreen> createState() =>
      _HealthAndGoalsSetupScreenState();
}

class _HealthAndGoalsSetupScreenState extends State<HealthAndGoalsSetupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _targetWeightController;

  late HealthGoalFocus _goalFocus;
  late MeasurementUnit _unitSystem;
  late double _currentWeightKg;
  late String _selectedDietId;
  late List<AllergyOption> _allergyOptions;
  late Set<String> _selectedAllergyIds;
  late String _selectedCadenceId;

  @override
  void initState() {
    super.initState();
    final HealthGoalsSetupData? initial = widget.initialData;

    _goalFocus = initial?.goalFocus ?? HealthGoalFocus.lose;
    _unitSystem = initial?.unitSystem ??
        widget.profileData?.unitSystem ??
        MeasurementUnit.metric;
    _currentWeightKg = initial?.currentWeightKg ??
        widget.profileData?.weightKg ??
        UserSetupMockData.defaultWeightKg;
    _selectedDietId =
        initial?.dietaryPreferenceId ?? UserSetupMockData.dietaryOptions.first.id;
    _selectedCadenceId = initial?.mealCadenceId ?? '3m1s';

    _allergyOptions = List<AllergyOption>.from(
      UserSetupMockData.defaultAllergies,
    );
    _selectedAllergyIds = Set<String>.from(
      initial?.selectedAllergies ?? const <String>[],
    );

    final double initialTargetKg = initial?.targetWeightKg ??
        _suggestedTargetWeightKg(_goalFocus, _currentWeightKg);
    _targetWeightController = TextEditingController(
      text: _formatWeightForUnit(initialTargetKg, _unitSystem),
    );
  }

  @override
  void dispose() {
    _targetWeightController.dispose();
    super.dispose();
  }

  double _suggestedTargetWeightKg(HealthGoalFocus goal, double currentKg) {
    return switch (goal) {
      HealthGoalFocus.lose => (currentKg - 6.5).clamp(35.0, 290.0),
      HealthGoalFocus.maintain => currentKg,
      HealthGoalFocus.gain => (currentKg + 4.5).clamp(35.0, 290.0),
    };
  }

  String _formatWeightForUnit(double kg, MeasurementUnit unit) {
    final double display =
        unit == MeasurementUnit.metric ? kg : UserSetupMockData.kgToLbs(kg);
    return display.toStringAsFixed(1);
  }

  double get _targetWeightKg {
    final double? parsed = double.tryParse(_targetWeightController.text.trim());
    if (parsed == null) return _currentWeightKg;
    return _unitSystem == MeasurementUnit.metric
        ? parsed
        : UserSetupMockData.lbsToKg(parsed);
  }

  WeightPaceSummary get _paceSummary => UserSetupMockData.computePaceSummary(
        goal: _goalFocus,
        currentWeightKg: _currentWeightKg,
        targetWeightKg: _targetWeightKg,
        unitSystem: _unitSystem,
      );

  void _handleGoalSelected(HealthGoalFocus goal) {
    if (goal == _goalFocus) return;
    setState(() {
      _goalFocus = goal;
      final double suggestedKg =
          _suggestedTargetWeightKg(goal, _currentWeightKg);
      _targetWeightController.text =
          _formatWeightForUnit(suggestedKg, _unitSystem);
    });
  }

  void _handleToggleUnit() {
    final double targetKg = _targetWeightKg;
    setState(() {
      _unitSystem = _unitSystem == MeasurementUnit.metric
          ? MeasurementUnit.imperial
          : MeasurementUnit.metric;
      _targetWeightController.text =
          _formatWeightForUnit(targetKg, _unitSystem);
    });
  }

  void _handleToggleAllergy(String id) {
    setState(() {
      if (_selectedAllergyIds.contains(id)) {
        _selectedAllergyIds.remove(id);
      } else {
        _selectedAllergyIds.add(id);
      }
    });
  }

  Future<void> _handleAddCustomAllergy() async {
    final String? customLabel = await showAddCustomAllergySheet(
      context,
      existingLabels:
          _allergyOptions.map((AllergyOption o) => o.label).toList(),
    );
    if (!mounted || customLabel == null || customLabel.trim().isEmpty) {
      return;
    }

    final String trimmed = customLabel.trim();
    final String id = 'custom_${trimmed.toLowerCase().replaceAll(' ', '_')}';

    setState(() {
      _allergyOptions.add(
        AllergyOption(
          id: id,
          label: trimmed,
          icon: Icons.label_outline_rounded,
          isCustom: true,
        ),
      );
      _selectedAllergyIds.add(id);
    });
  }

  String? _validateTargetWeight(String? value) {
    final double? parsed = double.tryParse(value?.trim() ?? '');
    if (parsed == null) return 'Enter your target weight';
    if (_unitSystem == MeasurementUnit.metric) {
      if (parsed < 30 || parsed > 300) {
        return 'Target weight must be 30–300 kg';
      }
    } else {
      if (parsed < 66 || parsed > 661) {
        return 'Target weight must be 66–661 lbs';
      }
    }
    return null;
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _handleGeneratePlan() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final List<String> selectedAllergyLabels = _allergyOptions
        .where((AllergyOption opt) => _selectedAllergyIds.contains(opt.id))
        .map((AllergyOption opt) => opt.label)
        .toList();

    final HealthGoalsSetupData data = HealthGoalsSetupData(
      goalFocus: _goalFocus,
      unitSystem: _unitSystem,
      currentWeightKg: double.parse(_currentWeightKg.toStringAsFixed(1)),
      targetWeightKg: double.parse(_targetWeightKg.toStringAsFixed(1)),
      dietaryPreferenceId: _selectedDietId,
      selectedAllergies: selectedAllergyLabels,
      mealCadenceId: _selectedCadenceId,
      paceSummary: _paceSummary,
    );

    if (widget.onGeneratePlan != null) {
      widget.onGeneratePlan!(data);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Generating AI plan for "${data.goalFocus.title}" (${data.paceSummary.rateLabel})',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMetric = _unitSystem == MeasurementUnit.metric;
    final String unitLabel = isMetric ? 'kg' : 'lbs';
    final String currentWeightDisplay =
        '${_formatWeightForUnit(_currentWeightKg, _unitSystem)} $unitLabel';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.space4,
              AppSpacing.screenMargin,
              AppSpacing.space32,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SetupStepHeader(
                    stepNumber: 2,
                    totalSteps: 3,
                    progress: 0.66,
                    percentLabel: '66%',
                    compactCenteredBar: true,
                    onBackPressed: _handleBack,
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  const SetupContextBadge(
                    icon: Icons.psychology_outlined,
                    label: 'Bio-Adaptive Profiling',
                    backgroundColor: AppColors.surfaceVariant,
                    foregroundColor: AppColors.primary,
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  const Text(
                    'Your Health Goals',
                    style: AppTextStyles.headlineLarge,
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  const Text(
                    'Personalize your journey. SEHATI tailors daily calorie deficits and macro ratios to your target.',
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.space24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Text(
                        'Primary Focus',
                        style: AppTextStyles.titleSmall,
                      ),
                      Text(
                        'Choose one',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  for (final HealthGoalFocus goal
                      in HealthGoalFocus.values) ...<Widget>[
                    GoalFocusCard(
                      goal: goal,
                      isSelected: goal == _goalFocus,
                      onTap: () => _handleGoalSelected(goal),
                    ),
                    if (goal != HealthGoalFocus.values.last)
                      const SizedBox(height: AppSpacing.space8),
                  ],
                  const SizedBox(height: AppSpacing.space24),
                  TargetWeightCard(
                    controller: _targetWeightController,
                    currentWeightDisplay: currentWeightDisplay,
                    unitLabel: unitLabel,
                    paceSummary: _paceSummary,
                    validator: _validateTargetWeight,
                    onChanged: (_) => setState(() {}),
                    onToggleUnit: _handleToggleUnit,
                  ),
                  const SizedBox(height: AppSpacing.space24),
                  const LifestyleMealBanner(),
                  const SizedBox(height: AppSpacing.space24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Text(
                        'Dietary Preference',
                        style: AppTextStyles.titleSmall,
                      ),
                      Text(
                        'Select main style',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  Wrap(
                    spacing: AppSpacing.space8,
                    runSpacing: AppSpacing.space8,
                    children: UserSetupMockData.dietaryOptions.map((
                      DietaryOption option,
                    ) {
                      return SelectablePillChip(
                        label: option.label,
                        isSelected: option.id == _selectedDietId,
                        onTap: () {
                          setState(() => _selectedDietId = option.id);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.space24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.shield_outlined,
                            size: 18,
                            color: AppColors.error,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Allergies & Exclusions',
                            style: AppTextStyles.titleSmall,
                          ),
                        ],
                      ),
                      Text(
                        'Multi-select',
                        style: AppTextStyles.labelChip.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  const Text(
                    'AI algorithms filter recipes and restaurant items to prevent dangerous exposure.',
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  Wrap(
                    spacing: AppSpacing.space8,
                    runSpacing: AppSpacing.space8,
                    children: <Widget>[
                      ..._allergyOptions.map((AllergyOption option) {
                        return SelectablePillChip(
                          label: option.label,
                          icon: option.icon,
                          isSelected: _selectedAllergyIds.contains(option.id),
                          selectedBackgroundColor: AppColors.errorContainer,
                          selectedForegroundColor: AppColors.error,
                          onTap: () => _handleToggleAllergy(option.id),
                        );
                      }),
                      SelectablePillChip(
                        label: 'Add Custom',
                        icon: Icons.add_rounded,
                        isSelected: false,
                        unselectedBackgroundColor: AppColors.surface,
                        unselectedForegroundColor: AppColors.primary,
                        onTap: _handleAddCustomAllergy,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space24),
                  MealCadenceCardGrid(
                    options: UserSetupMockData.mealCadences,
                    selectedId: _selectedCadenceId,
                    onSelected: (String id) {
                      setState(() => _selectedCadenceId = id);
                    },
                  ),
                  const SizedBox(height: AppSpacing.space24),
                  SetupBottomActionBar(
                    onBackPressed: _handleBack,
                    primaryLabel: 'Generate AI Plan',
                    useAiAccent: true,
                    showSparkle: true,
                    onPrimaryPressed: _handleGeneratePlan,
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
