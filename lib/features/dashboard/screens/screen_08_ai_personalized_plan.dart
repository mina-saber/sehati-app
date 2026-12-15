import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/sehati_card.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/user_profile_repository.dart';
import '../../user_setup/data/user_setup_mock_data.dart';
import '../../user_setup/data/user_setup_models.dart';
import '../data/dashboard_mock_data.dart';
import '../widgets/plan_macro_card.dart';
import '../widgets/target_adjuster_panel.dart';

/// Screen 08 — AI Personalized Plan (`screen_08_ai_personalized_plan`).
///
/// Displays the user's clinically calibrated daily calorie target, macro split,
/// hydration & pace projections, and persists accepted targets to Supabase.
class Screen08AiPersonalizedPlan extends StatefulWidget {
  const Screen08AiPersonalizedPlan({
    super.key,
    this.initialPlan = DashboardMockData.initialPlan,
    this.profileSetup,
    this.goalsSetup,
    this.onAcceptPlan,
    this.onEditProfile,
    this.onBack,
  });

  /// Initial plan fixture (local mock data by default).
  final PersonalizedPlanModel initialPlan;

  /// Optional personal biometrics passed from Screen 06.
  final UserProfileSetupData? profileSetup;

  /// Optional goal preferences passed from Screen 07.
  final HealthGoalsSetupData? goalsSetup;

  /// Callback invoked when the user taps "Accept Plan & Go to Dashboard".
  final ValueChanged<PersonalizedPlanModel>? onAcceptPlan;

  /// Callback invoked when the user taps "Edit Profile".
  final VoidCallback? onEditProfile;

  /// Callback invoked when the user taps the top-left back button.
  final VoidCallback? onBack;

  @override
  State<Screen08AiPersonalizedPlan> createState() =>
      _Screen08AiPersonalizedPlanState();
}

class _Screen08AiPersonalizedPlanState
    extends State<Screen08AiPersonalizedPlan> {
  static const int _minDeficit = -500;
  static const int _maxDeficit = 750;
  static const int _deficitStep = 50;

  late PersonalizedPlanModel _plan;
  bool _isCustomizerVisible = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.profileSetup != null && widget.goalsSetup != null) {
      _plan = UserProfileRepository.buildPlanFromSetup(
        firstName: 'Friend',
        profile: widget.profileSetup!,
        goals: widget.goalsSetup!,
      );
    } else {
      _plan = widget.initialPlan;
    }
    _hydrateSignedInName();
  }

  Future<void> _hydrateSignedInName() async {
    if (!SupabaseService.isInitialized || AuthRepository.currentUser == null) {
      return;
    }
    final String firstName =
        await UserProfileRepository.resolveUserDisplayFirstName();
    if (!mounted) return;
    setState(() {
      _plan = _plan.copyWith(userName: firstName);
    });
  }

  String _formatNumber(int value) {
    final String str = value.toString();
    if (str.length <= 3) return str;
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final int reverseIndex = str.length - i;
      if (i > 0 && reverseIndex % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  void _updateDeficit(int delta) {
    final int next = (_plan.calorieDeficitKcal + delta).clamp(
      _minDeficit,
      _maxDeficit,
    );
    if (next == _plan.calorieDeficitKcal) return;
    setState(() {
      _plan = _plan.copyWith(calorieDeficitKcal: next);
    });
  }

  Future<void> _handleAcceptPlan() async {
    if (_isSaving) return;

    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
      setState(() => _isSaving = true);
      try {
        final UserProfileSetupData profile = widget.profileSetup ??
            UserProfileSetupData(
              unitSystem: MeasurementUnit.metric,
              biologicalSex: BiologicalSex.female,
              age: UserSetupMockData.defaultAge,
              heightCm: UserSetupMockData.defaultHeightCm,
              weightKg: UserSetupMockData.defaultWeightKg,
              activityLevel: ActivityLevel.light,
              estimatedBmr: UserSetupMockData.calculateMifflinStJeorBmr(
                weightKg: UserSetupMockData.defaultWeightKg,
                heightCm: UserSetupMockData.defaultHeightCm,
                age: UserSetupMockData.defaultAge,
                sex: BiologicalSex.female,
              ),
            );
        final HealthGoalsSetupData goals = widget.goalsSetup ??
            HealthGoalsSetupData(
              goalFocus: HealthGoalFocus.lose,
              unitSystem: profile.unitSystem,
              currentWeightKg: profile.weightKg,
              targetWeightKg: UserSetupMockData.defaultTargetWeightKg,
              dietaryPreferenceId: 'balanced',
              selectedAllergies: const <String>[],
              mealCadenceId: '3m1s',
              paceSummary: UserSetupMockData.computePaceSummary(
                goal: HealthGoalFocus.lose,
                currentWeightKg: profile.weightKg,
                targetWeightKg: UserSetupMockData.defaultTargetWeightKg,
                unitSystem: profile.unitSystem,
              ),
            );

        await UserProfileRepository.saveInitialSetupAndPlan(
          profile: profile,
          goals: goals,
          plan: _plan,
        );
      } catch (error) {
        if (!mounted) return;
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(AuthRepository.friendlyErrorMessage(error)),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        return;
      }
      if (!mounted) return;
      setState(() => _isSaving = false);
    }

    if (widget.onAcceptPlan != null) {
      widget.onAcceptPlan!(_plan);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Plan accepted: ${_formatNumber(_plan.dailyCalorieTarget)} kcal/day!',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleEditProfile() {
    if (widget.onEditProfile != null) {
      widget.onEditProfile!();
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).maybePop();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Edit Profile is connected to User Setup during integration.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }
    _handleEditProfile();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            AppSpacing.space8,
            AppSpacing.screenMargin,
            AppSpacing.space32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Top Step Progress Header
              _PlanHeaderBar(onBack: _handleBack),
              const SizedBox(height: AppSpacing.space16),

              // Clinically Calibrated Pill + Greeting Headline
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: AppRadius.pillBorderRadius,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.verified_rounded,
                      size: 15,
                      color: AppColors.primaryDark,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      context.tr('Clinically Calibrated', 'معايرة صحية دقيقة'),
                      style: AppTextStyles.labelChip.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space8),
              Text(
                context.tr(
                  'Your Personalized Plan is Ready, ${_plan.userName}! 🎉',
                  'خطتك الشخصية جاهزة يا ${_plan.userName}! 🎉',
                ),
                style: AppTextStyles.headlineLarge.copyWith(
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.space12),

              // Target Objective Summary Card
              SehatiCard(
                padding: const EdgeInsets.all(AppSpacing.space12),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: const Icon(
                        Icons.track_changes_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            context.tr('TARGET OBJECTIVE', 'الهدف الأساسي'),
                            style: AppTextStyles.labelSmall.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.7,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _plan.targetObjective,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodyMediumStrong.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space16),

              // Daily Calorie Target Hero Card
              _DailyCalorieHeroCard(
                dailyCaloriesText: _formatNumber(_plan.dailyCalorieTarget),
                tdeeText: _formatNumber(_plan.maintenanceTdeeKcal),
                deficitText: _formatNumber(_plan.calorieDeficitKcal),
              ),
              const SizedBox(height: AppSpacing.space16),

              // Target Macro Split Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    context.tr('Target Macro Split', 'توزيع الماكروز المستهدف'),
                    style: AppTextStyles.titleLarge.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  Text(
                    context.tr('Optimal Metabolic Ratio', 'نسبة أيضية مثالية'),
                    style: AppTextStyles.labelChip.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space8),
              PlanMacroCard(
                title: context.tr('Protein', 'البروتين'),
                subtitle: context.tr(
                  '${_plan.proteinPercent}% of energy • Muscle preservation',
                  '${_plan.proteinPercent}% من السعرات • الحفاظ على العضلات',
                ),
                grams: _plan.proteinGrams,
                kcal: _plan.proteinKcal,
                percent: _plan.proteinPercent,
                color: AppColors.macroProtein,
                icon: Icons.fitness_center_rounded,
                iconColor: AppColors.primary,
              ),
              const SizedBox(height: AppSpacing.space8),
              PlanMacroCard(
                title: context.tr('Carbohydrates', 'الكربوهيدرات'),
                subtitle: context.tr(
                  '${_plan.carbsPercent}% of energy • Clean daily fuel',
                  '${_plan.carbsPercent}% من السعرات • طاقة يومية نظيفة',
                ),
                grams: _plan.carbsGrams,
                kcal: _plan.carbsKcal,
                percent: _plan.carbsPercent,
                color: AppColors.macroCarbs,
                icon: Icons.eco_rounded,
                iconColor: AppColors.secondary,
              ),
              const SizedBox(height: AppSpacing.space8),
              PlanMacroCard(
                title: context.tr('Fats', 'الدهون الصحية'),
                subtitle: context.tr(
                  '${_plan.fatPercent}% of energy • Hormone & metabolic health',
                  '${_plan.fatPercent}% من السعرات • صحة الهرمونات والأيض',
                ),
                grams: _plan.fatsGrams,
                kcal: _plan.fatsKcal,
                percent: _plan.fatPercent,
                color: AppColors.macroFat,
                icon: Icons.spa_rounded,
                iconColor: AppColors.accentAI,
              ),
              const SizedBox(height: AppSpacing.space16),

              // Hydration & Pace 2-Column Grid
              Row(
                children: <Widget>[
                  Expanded(
                    child: PlanMetricTile(
                      label: context.tr('Hydration', 'الترطيب'),
                      value: context.tr(
                        '${_plan.hydrationLiters.toStringAsFixed(1)} L',
                        '${_plan.hydrationLiters.toStringAsFixed(1)} لتر',
                      ),
                      caption: context.tr(
                        '~${_plan.hydrationGlasses} glasses / day',
                        '~${_plan.hydrationGlasses} كوب / يوم',
                      ),
                      icon: Icons.water_drop_rounded,
                      iconBackground: AppColors.secondaryContainer,
                      iconColor: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space12),
                  Expanded(
                    child: PlanMetricTile(
                      label: context.tr('Pace', 'الوتيرة'),
                      value: context.tr(
                        '${_plan.weeklyPaceKg.toStringAsFixed(2)} kg',
                        '${_plan.weeklyPaceKg.toStringAsFixed(2)} كجم',
                      ),
                      caption: context.tr('Healthy weekly rate', 'معدل أسبوعي صحي'),
                      icon: Icons.trending_down_rounded,
                      iconBackground: AppColors.accentAIContainer,
                      iconColor: AppColors.accentAI,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space16),

              // Disclaimer Note
              Container(
                padding: const EdgeInsets.all(AppSpacing.space16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: AppRadius.cardBorderRadius,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: AppColors.accentAI,
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Expanded(
                      child: Text(
                        context.tr(
                          'Estimated projection based on metabolic formulas. Actual rate of progress varies with sleep, stress, and routine. Adjust anytime in Settings.',
                          'هذه التقديرات مبنية على معادلات الأيض. قد يختلف المعدل الفعلي حسب النوم والتوتر والنشاط، ويمكنك تعديلها في أي وقت من الإعدادات.',
                        ),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space16),

              // Expandable Target Adjuster Panel
              AnimatedCrossFade(
                duration: AppConstants.mediumAnimation,
                crossFadeState: _isCustomizerVisible
                    ? CrossFadeState.showFirst
                    : CrossFadeState.showSecond,
                firstChild: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.space16),
                  child: TargetAdjusterPanel(
                    plan: _plan,
                    onDecreaseDeficit: _plan.calorieDeficitKcal > _minDeficit
                        ? () => _updateDeficit(-_deficitStep)
                        : null,
                    onIncreaseDeficit: _plan.calorieDeficitKcal < _maxDeficit
                        ? () => _updateDeficit(_deficitStep)
                        : null,
                    onProteinPriorityChanged: (ProteinPriority priority) {
                      setState(() {
                        _plan = _plan.copyWith(proteinPriority: priority);
                      });
                    },
                    onClose: () {
                      setState(() {
                        _isCustomizerVisible = false;
                      });
                    },
                  ),
                ),
                secondChild: const SizedBox.shrink(),
              ),

              // Primary CTA & Secondary Actions
              CustomButton(
                text: _isSaving
                    ? context.tr('Saving Your Plan...', 'جاري حفظ خطتك...')
                    : context.tr(
                        'Accept Plan & Go to Dashboard',
                        'اعتماد الخطة والانتقال للرئيسية',
                      ),
                trailingIcon: const Icon(Icons.arrow_forward_rounded),
                isLoading: _isSaving,
                onPressed: _handleAcceptPlan,
              ),
              const SizedBox(height: AppSpacing.space8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: CustomButton(
                      text: context.tr('Customize Targets', 'تخصيص الأهداف'),
                      variant: CustomButtonVariant.secondary,
                      leadingIcon: const Icon(
                        Icons.tune_rounded,
                        color: AppColors.accentAI,
                      ),
                      onPressed: () {
                        setState(() {
                          _isCustomizerVisible = !_isCustomizerVisible;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Expanded(
                    child: CustomButton(
                      text: context.tr('Edit Profile', 'تعديل البيانات'),
                      variant: CustomButtonVariant.secondary,
                      leadingIcon: Icon(
                        Icons.history_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                      onPressed: _handleEditProfile,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanHeaderBar extends StatelessWidget {
  const _PlanHeaderBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        InkWell(
          onTap: onBack,
          borderRadius: AppRadius.pillBorderRadius,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              size: 20,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        Column(
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  context.tr('STEP 3 OF 3', 'الخطوة ٣ من ٣'),
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  context.tr('100% Complete', 'مكتمل ١٠٠٪'),
                  style: AppTextStyles.labelSmall.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Container(
              width: 112,
              height: 6,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: AppRadius.pillBorderRadius,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space8,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: colors.tertiaryContainer,
            borderRadius: AppRadius.pillBorderRadius,
            boxShadow: AppShadows.level0,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.auto_awesome_rounded,
                size: 16,
                color: AppColors.accentAI,
              ),
              const SizedBox(width: 4),
              Text(
                context.tr('AI Ready', 'الذكاء جاهز'),
                style: AppTextStyles.labelChip.copyWith(
                  color: AppColors.accentAI,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DailyCalorieHeroCard extends StatelessWidget {
  const _DailyCalorieHeroCard({
    required this.dailyCaloriesText,
    required this.tdeeText,
    required this.deficitText,
  });

  final String dailyCaloriesText;
  final String tdeeText;
  final String deficitText;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.cardBorderRadius,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: AppRadius.cardBorderRadius,
          boxShadow: AppShadows.level2,
        ),
        child: Stack(
          children: <Widget>[
            Positioned(
              right: -32,
              top: -32,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryContainer.withValues(alpha: 0.16),
                ),
              ),
            ),
            Positioned(
              left: -40,
              bottom: -40,
              child: Container(
                width: 136,
                height: 136,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondaryContainer.withValues(alpha: 0.18),
                ),
              ),
            ),
            Padding(
              padding: AppSpacing.heroCardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        context.tr('DAILY CALORIE TARGET', 'الهدف اليومي للسعرات'),
                        style: AppTextStyles.labelButton.copyWith(
                          color: AppColors.primaryContainer,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark,
                          borderRadius: AppRadius.pillBorderRadius,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.bolt_rounded,
                              size: 14,
                              color: AppColors.onPrimary,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              context.tr('Dynamic', 'ديناميكي'),
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.onPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Text(
                        dailyCaloriesText,
                        style: AppTextStyles.metricDisplay.copyWith(
                          color: AppColors.onPrimary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space8),
                      Text(
                        context.tr('kcal / day', 'سعرة / يوم'),
                        style: AppTextStyles.titleLarge.copyWith(
                          color: AppColors.primaryContainer,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space12,
                      vertical: AppSpacing.space8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryDark.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.calculate_rounded,
                          size: 16,
                          color: AppColors.primaryContainer,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            context.tr(
                              'Maintenance TDEE: $tdeeText kcal • Gentle Deficit: -$deficitText kcal',
                              'سعرات الثبات: $tdeeText سعرة • العجز اليومي: -$deficitText سعرة',
                            ),
                            style: AppTextStyles.tabular(
                              AppTextStyles.labelSmall.copyWith(
                                color: AppColors.onPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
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
      ),
    );
  }
}
