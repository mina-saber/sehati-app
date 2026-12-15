import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/user_setup_mock_data.dart';
import '../data/user_setup_models.dart';
import '../widgets/biometric_inputs_section.dart';
import '../widgets/metabolic_activity_section.dart';
import '../widgets/setup_step_header.dart';

/// Screen 06: Personal Profile Setup (Step 1 of 3).
///
/// Collects measurement unit, biological sex, age, height, current weight,
/// and daily activity level, computing a live Mifflin-St Jeor BMR estimate.
class PersonalProfileSetupScreen extends StatefulWidget {
  const PersonalProfileSetupScreen({
    super.key,
    this.initialData,
    this.onBack,
    this.onContinue,
  });

  final UserProfileSetupData? initialData;
  final VoidCallback? onBack;
  final ValueChanged<UserProfileSetupData>? onContinue;

  @override
  State<PersonalProfileSetupScreen> createState() =>
      _PersonalProfileSetupScreenState();
}

class _PersonalProfileSetupScreenState
    extends State<PersonalProfileSetupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _ageController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;

  late MeasurementUnit _unitSystem;
  late BiologicalSex _biologicalSex;
  late ActivityLevel _activityLevel;

  @override
  void initState() {
    super.initState();
    final UserProfileSetupData? initial = widget.initialData;
    _unitSystem = initial?.unitSystem ?? MeasurementUnit.metric;
    _biologicalSex = initial?.biologicalSex ?? BiologicalSex.female;
    _activityLevel = initial?.activityLevel ?? ActivityLevel.light;

    final int age = initial?.age ?? UserSetupMockData.defaultAge;
    final double heightCm =
        initial?.heightCm ?? UserSetupMockData.defaultHeightCm;
    final double weightKg =
        initial?.weightKg ?? UserSetupMockData.defaultWeightKg;

    _ageController = TextEditingController(text: '$age');
    _heightController = TextEditingController(
      text: _unitSystem == MeasurementUnit.metric
          ? _formatCleanDecimal(heightCm)
          : _formatCleanDecimal(UserSetupMockData.cmToInches(heightCm)),
    );
    _weightController = TextEditingController(
      text: _unitSystem == MeasurementUnit.metric
          ? weightKg.toStringAsFixed(1)
          : UserSetupMockData.kgToLbs(weightKg).toStringAsFixed(1),
    );
  }

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  String _formatCleanDecimal(double value) {
    final String fixed = value.toStringAsFixed(1);
    return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
  }

  double get _currentHeightCm {
    final double? parsed = double.tryParse(_heightController.text.trim());
    if (parsed == null) return UserSetupMockData.defaultHeightCm;
    return _unitSystem == MeasurementUnit.metric
        ? parsed
        : UserSetupMockData.inchesToCm(parsed);
  }

  double get _currentWeightKg {
    final double? parsed = double.tryParse(_weightController.text.trim());
    if (parsed == null) return UserSetupMockData.defaultWeightKg;
    return _unitSystem == MeasurementUnit.metric
        ? parsed
        : UserSetupMockData.lbsToKg(parsed);
  }

  int get _currentAge {
    final int? parsed = int.tryParse(_ageController.text.trim());
    return parsed ?? UserSetupMockData.defaultAge;
  }

  int get _estimatedBmr => UserSetupMockData.calculateMifflinStJeorBmr(
        weightKg: _currentWeightKg,
        heightCm: _currentHeightCm,
        age: _currentAge,
        sex: _biologicalSex,
      );

  void _handleUnitChange(MeasurementUnit nextUnit) {
    if (nextUnit == _unitSystem) return;
    final double cm = _currentHeightCm;
    final double kg = _currentWeightKg;

    setState(() {
      _unitSystem = nextUnit;
      if (nextUnit == MeasurementUnit.metric) {
        _heightController.text = _formatCleanDecimal(cm);
        _weightController.text = kg.toStringAsFixed(1);
      } else {
        _heightController.text =
            _formatCleanDecimal(UserSetupMockData.cmToInches(cm));
        _weightController.text =
            UserSetupMockData.kgToLbs(kg).toStringAsFixed(1);
      }
    });
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _handleContinue() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final UserProfileSetupData data = UserProfileSetupData(
      unitSystem: _unitSystem,
      biologicalSex: _biologicalSex,
      age: _currentAge,
      heightCm: double.parse(_currentHeightCm.toStringAsFixed(1)),
      weightKg: double.parse(_currentWeightKg.toStringAsFixed(1)),
      activityLevel: _activityLevel,
      estimatedBmr: _estimatedBmr,
    );

    if (widget.onContinue != null) {
      widget.onContinue!(data);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Profile saved • BMR ${UserSetupMockData.formatThousands(data.estimatedBmr)} kcal/day',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String? _validateAge(String? value) {
    final int? age = int.tryParse(value?.trim() ?? '');
    if (age == null) return context.tr('Enter your age', 'أدخل عمرك');
    if (age < 14 || age > 110) {
      return context.tr(
        'Age must be between 14 and 110',
        'يجب أن يكون العمر بين ١٤ و١١٠ سنة',
      );
    }
    return null;
  }

  String? _validateHeight(String? value) {
    final double? parsed = double.tryParse(value?.trim() ?? '');
    if (parsed == null) return context.tr('Enter your height', 'أدخل طولك');
    if (_unitSystem == MeasurementUnit.metric) {
      if (parsed < 80 || parsed > 250) {
        return context.tr(
          'Height must be 80–250 cm',
          'يجب أن يكون الطول بين ٨٠ و٢٥٠ سم',
        );
      }
    } else {
      if (parsed < 31 || parsed > 98) {
        return context.tr(
          'Height must be 31–98 in',
          'يجب أن يكون الطول بين ٣١ و٩٨ بوصة',
        );
      }
    }
    return null;
  }

  String? _validateWeight(String? value) {
    final double? parsed = double.tryParse(value?.trim() ?? '');
    if (parsed == null) {
      return context.tr('Enter your current weight', 'أدخل وزنك الحالي');
    }
    if (_unitSystem == MeasurementUnit.metric) {
      if (parsed < 30 || parsed > 300) {
        return context.tr(
          'Weight must be 30–300 kg',
          'يجب أن يكون الوزن بين ٣٠ و٣٠٠ كجم',
        );
      }
    } else {
      if (parsed < 66 || parsed > 661) {
        return context.tr(
          'Weight must be 66–661 lbs',
          'يجب أن يكون الوزن بين ٦٦ و٦٦١ رطل',
        );
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isMetric = _unitSystem == MeasurementUnit.metric;
    final String heightSubtitle = isMetric
        ? context.tr('Centimeters', 'سنتيمتر')
        : context.tr(
            'Inches (${UserSetupMockData.formatFeetInches(UserSetupMockData.cmToInches(_currentHeightCm))})',
            'بوصة (${UserSetupMockData.formatFeetInches(UserSetupMockData.cmToInches(_currentHeightCm))})',
          );
    final String weightSubtitle =
        isMetric ? context.tr('Kilograms', 'كيلوجرام') : context.tr('Pounds', 'رطل');

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.space8,
              AppSpacing.screenMargin,
              AppSpacing.space32,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SetupStepHeader(
                    stepNumber: 1,
                    totalSteps: 3,
                    progress: 1 / 3,
                    percentLabel: '33%',
                    onBackPressed: _handleBack,
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  SetupContextBadge(
                    icon: Icons.lock_outline_rounded,
                    label: context.tr(
                      'Biometric Confidential',
                      'بيانات حيوية سرية ومشفرة',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  Text(
                    context.tr('Tell Us About Yourself', 'أخبرنا عن بياناتك'),
                    style: AppTextStyles.displayMedium.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  Text(
                    context.tr(
                      'We use these metrics solely to calculate your precise basal metabolic rate (BMR) and daily energy expenditure. Your data is privately encrypted.',
                      'نستخدم هذه القياسات فقط لحساب معدل الأيض الأساسي (BMR) والسعرات اليومية بدقة، وجميع بياناتك مشفرة بالكامل.',
                    ),
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space24),
                  UnitSystemToggle(
                    selectedUnit: _unitSystem,
                    onChanged: _handleUnitChange,
                  ),
                  const SizedBox(height: AppSpacing.space24),
                  BiologicalSexSelector(
                    selectedSex: _biologicalSex,
                    onChanged: (BiologicalSex sex) {
                      setState(() => _biologicalSex = sex);
                    },
                  ),
                  const SizedBox(height: AppSpacing.space24),
                  SehatiCard(
                    child: Column(
                      children: <Widget>[
                        BiometricMetricField(
                          label: context.tr('Age', 'العمر'),
                          unitSubtitle: context.tr('Years', 'سنوات'),
                          icon: Icons.cake_outlined,
                          controller: _ageController,
                          hintText: '28',
                          unitDisplay: context.tr('years old', 'سنة'),
                          useUnitPillBadge: false,
                          allowDecimal: false,
                          validator: _validateAge,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: AppSpacing.space16),
                        BiometricMetricField(
                          label: context.tr('Height', 'الطول'),
                          unitSubtitle: heightSubtitle,
                          icon: Icons.straighten_rounded,
                          controller: _heightController,
                          hintText: isMetric ? '168' : '66',
                          unitDisplay:
                              isMetric ? context.tr('cm', 'سم') : context.tr('in', 'بوصة'),
                          validator: _validateHeight,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: AppSpacing.space16),
                        BiometricMetricField(
                          label: context.tr('Current Weight', 'الوزن الحالي'),
                          unitSubtitle: weightSubtitle,
                          icon: Icons.monitor_weight_outlined,
                          controller: _weightController,
                          hintText: isMetric ? '64.5' : '142.2',
                          unitDisplay:
                              isMetric ? context.tr('kg', 'كجم') : context.tr('lbs', 'رطل'),
                          validator: _validateWeight,
                          onChanged: (_) => setState(() {}),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space20),
                  BmrEstimateBanner(
                    formattedBmr:
                        UserSetupMockData.formatThousands(_estimatedBmr),
                  ),
                  const SizedBox(height: AppSpacing.space24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        context.tr('Daily Activity Level', 'مستوى النشاط اليومي'),
                        style: AppTextStyles.titleLarge.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      Text(
                        context.tr('TDEE Multiplier', 'معامل النشاط'),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  for (final ActivityLevel level
                      in ActivityLevel.values) ...<Widget>[
                    ActivityLevelCard(
                      level: level,
                      isSelected: level == _activityLevel,
                      onTap: () => setState(() => _activityLevel = level),
                    ),
                    if (level != ActivityLevel.values.last)
                      const SizedBox(height: AppSpacing.space12),
                  ],
                  const SizedBox(height: AppSpacing.space20),
                  const MifflinEquationNote(),
                  const SizedBox(height: AppSpacing.space24),
                  SetupBottomActionBar(
                    onBackPressed: _handleBack,
                    primaryLabel:
                        context.tr('Continue to Goals', 'المتابعة إلى الأهداف'),
                    onPrimaryPressed: _handleContinue,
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
