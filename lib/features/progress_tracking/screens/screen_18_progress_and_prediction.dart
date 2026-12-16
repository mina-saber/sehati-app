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
import '../../../shared/repositories/daily_sync_notifier.dart';
import '../../../shared/repositories/health_progress_repository.dart';
import '../../../shared/repositories/planner_and_assistant_repository.dart';
import '../data/progress_mock_data.dart';
import '../services/on_device_weight_predictor.dart';
import '../widgets/pt_app_header.dart';
import '../widgets/pt_bottom_nav.dart';
import '../widgets/pt_metric_card.dart';
import '../widgets/weight_chart.dart';

/// Screen 18 – Weight Trajectory / Progress & Prediction.
class Screen18ProgressAndPrediction extends StatefulWidget {
  const Screen18ProgressAndPrediction({
    super.key,
    this.onNotificationsTap,
    this.onProfileTap,
    this.onBottomNavTap,
    this.onWeightTrackerTap,
    this.onActivityTrackerTap,
    this.onMealPlannerTap,
    this.onHealthyAlternativesTap,
    this.showBottomNav = true,
  });

  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;

  /// Index: 0 Home, 1 Diary, 2 Scan AI, 3 Goals, 4 Profile.
  final ValueChanged<int>? onBottomNavTap;
  final VoidCallback? onWeightTrackerTap;
  final VoidCallback? onActivityTrackerTap;
  final VoidCallback? onMealPlannerTap;
  final VoidCallback? onHealthyAlternativesTap;

  /// Set to false if the app shell already provides the bottom bar.
  final bool showBottomNav;

  @override
  State<Screen18ProgressAndPrediction> createState() =>
      _Screen18ProgressAndPredictionState();
}

class _Screen18ProgressAndPredictionState
    extends State<Screen18ProgressAndPrediction> {
  static const List<String> _months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  int _rangeIndex = 1; // 3M
  int _deficit = mockWeightSummary.defaultDeficit;
  WeightSummary _summary = mockWeightSummary;
  List<double> _weightPoints = const <double>[];
  WeightPredictionFeatures? _features;
  WeightForecastResult? _mlForecast;
  late bool _isInitialLoading;

  @override
  void initState() {
    super.initState();
    _isInitialLoading =
        SupabaseService.isInitialized && AuthRepository.currentUser != null;
    OnDeviceWeightPredictor.warmUp();
    DailySyncNotifier.instance.addListener(_onDailySync);
    _loadLiveProgress();
  }

  @override
  void dispose() {
    DailySyncNotifier.instance.removeListener(_onDailySync);
    super.dispose();
  }

  void _onDailySync() {
    if (!DailySyncNotifier.instance.affects(const <DailySyncScope>{
      DailySyncScope.weight,
      DailySyncScope.activity,
      DailySyncScope.goals,
      DailySyncScope.food,
    })) {
      return;
    }
    _loadLiveProgress();
  }

  bool _hasRecordedPrediction = false;
  bool _isSyncInFlight = false;
  bool _pendingResync = false;

  Future<void> _loadLiveProgress() async {
    if (!SupabaseService.isInitialized || AuthRepository.currentUser == null) {
      if (_isInitialLoading && mounted) {
        setState(() => _isInitialLoading = false);
      }
      return;
    }
    if (_isSyncInFlight) {
      _pendingResync = true;
      return;
    }
    _isSyncInFlight = true;
    try {
      final (
        ProgressOverviewSnapshot snapshot,
        WeightPredictionFeatures features,
      ) = await HealthProgressRepository.fetchProgressAndFeatures();
      final WeightForecastResult? forecast =
          await OnDeviceWeightPredictor.predictTrajectory(features);
      if (!mounted) return;
      setState(() {
        _summary = snapshot.summary;
        _deficit = snapshot.summary.defaultDeficit;
        _weightPoints = snapshot.weightPoints;
        _features = features;
        _mlForecast = forecast;
        _isInitialLoading = false;
      });
      if (!_hasRecordedPrediction) {
        _hasRecordedPrediction = true;
        PlannerAndAssistantRepository.recordWeightPredictionSnapshot(
          currentWeightKg: snapshot.summary.current,
          targetWeightKg: snapshot.summary.target,
          dailyDeficitKcal: snapshot.summary.defaultDeficit,
          precomputedForecast: forecast,
        );
      }
    } catch (_) {
      if (mounted) setState(() => _isInitialLoading = false);
    } finally {
      _isSyncInFlight = false;
      if (_pendingResync && mounted) {
        _pendingResync = false;
        _loadLiveProgress();
      }
    }
  }

  double get _velocity {
    final WeightForecastResult? ml = _mlForecast;
    if (ml != null && ml.weeklyRateKg.abs() >= 0.05) {
      return ml.weeklyRateKg.abs().clamp(0.05, 1.5);
    }
    return (_deficit <= 0 ? 350 : _deficit) * 0.0012;
  }

  String _formattedVelocityKg(BuildContext context) {
    final WeightForecastResult? ml = _mlForecast;
    final String sign = ml != null && ml.weeklyRateKg > 0.02 ? '+' : '-';
    return context.tr(
      '$sign${_velocity.toStringAsFixed(2)} kg',
      '$sign${_velocity.toStringAsFixed(2)} كجم',
    );
  }

  int get _weeks {
    final double remaining = (_summary.current - _summary.target).abs();
    return (remaining / _velocity).ceil().clamp(0, 260);
  }

  DateTime get _goalDate =>
      _summary.baseDate.add(Duration(days: _weeks * 7));

  String get _shortDate => '${_months[_goalDate.month - 1]} ${_goalDate.day}';
  String get _longDate => '$_shortDate, ${_goalDate.year}';

  String _velocityStatusText(BuildContext context) {
    if (_velocity < 0.25) return context.tr('Slow', 'بطيء');
    if (_velocity > 0.9) return context.tr('Aggressive', 'سريع جداً');
    return context.tr('Optimal', 'مثالي');
  }

  WeightRangeData _resolvedRange() {
    final WeightRangeData base = mockWeightRanges[_rangeIndex];
    if (_weightPoints.length < 2) return base;

    final List<double> allVals = <double>[..._weightPoints, _summary.target];
    final double minVal = allVals.reduce((double a, double b) => a < b ? a : b);
    final double maxVal = allVals.reduce((double a, double b) => a > b ? a : b);
    final double span = (maxVal - minVal).abs() < 0.5 ? 2.0 : (maxVal - minVal);

    final List<Offset> normalized = List<Offset>.generate(_weightPoints.length, (
      int i,
    ) {
      final double x = 0.06 + (0.54 * i / (_weightPoints.length - 1));
      final double y = (0.15 + 0.65 * ((maxVal - _weightPoints[i]) / span))
          .clamp(0.08, 0.88);
      return Offset(x, y);
    });

    final double targetY =
        (0.15 + 0.65 * ((maxVal - _summary.target) / span)).clamp(0.1, 0.92);
    return WeightRangeData(
      label: base.label,
      pastLabel: '${_weightPoints.length} logs',
      actual: normalized,
      forecastEnd: Offset(0.97, targetY),
      forecastBend: base.forecastBend,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final WeightSummary summary = _summary;
    final WeightRangeData range = _resolvedRange();

    final List<_QuickToolItem> quickTools = <_QuickToolItem>[
      _QuickToolItem(
        title: context.tr('Weight Log', 'سجل الوزن'),
        subtitle: context.tr('Track weigh-ins', 'متابعة القياسات'),
        icon: Icons.monitor_weight_outlined,
        iconBg: AppColors.primaryContainer,
        iconColor: AppColors.primaryDark,
        onTap: widget.onWeightTrackerTap,
      ),
      _QuickToolItem(
        title: context.tr('Activity', 'النشاط البدني'),
        subtitle: context.tr('Workouts & steps', 'التمارين والخطوات'),
        icon: Icons.directions_run_rounded,
        iconBg: AppColors.secondaryContainer,
        iconColor: AppColors.secondary,
        onTap: widget.onActivityTrackerTap,
      ),
      _QuickToolItem(
        title: context.tr('Meal Planner', 'مخطط الوجبات'),
        subtitle: context.tr('Weekly menu', 'الخطة الأسبوعية'),
        icon: Icons.calendar_month_outlined,
        iconBg: AppColors.accentAIContainer,
        iconColor: AppColors.accentAI,
        onTap: widget.onMealPlannerTap,
      ),
      _QuickToolItem(
        title: context.tr('Healthy Swaps', 'بدائل صحية'),
        subtitle: context.tr('Smart alternatives', 'خيارات أذكى'),
        icon: Icons.swap_horiz_rounded,
        iconBg: AppColors.warningContainer,
        iconColor: AppColors.warning,
        onTap: widget.onHealthyAlternativesTap,
      ),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            PtAppHeader(
              onNotificationsTap: widget.onNotificationsTap,
              onProfileTap: widget.onProfileTap,
            ),
            Expanded(
              child: _isInitialLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenMargin,
                  AppSpacing.space12,
                  AppSpacing.screenMargin,
                  AppSpacing.space32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _titleRow(),
                    const SizedBox(height: AppSpacing.space16),
                    _rangeSelector(),
                    const SizedBox(height: AppSpacing.space16),
                    WeightChartCard(
                      data: range,
                      currentWeight: summary.current,
                      targetWeight: summary.target,
                      deficit: _deficit,
                      endDateLabel: _shortDate,
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    PtMetricCard(
                      icon: Icons.speed,
                      iconBg: AppColors.primaryContainer,
                      iconColor: AppColors.primaryDark,
                      title: context.tr('Weight Velocity', 'معدل تغيّر الوزن'),
                      value: Text.rich(
                        TextSpan(
                          children: <InlineSpan>[
                            TextSpan(
                              text: _formattedVelocityKg(context),
                              style: AppTextStyles.tabular(
                                AppTextStyles.titleLarge.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                            TextSpan(
                              text: context.tr(' / week', ' / أسبوع'),
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space12,
                          vertical: AppSpacing.space4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: AppRadius.pillBorderRadius,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.check_circle_outline,
                              size: 14,
                              color: AppColors.primaryDark,
                            ),
                            const SizedBox(width: AppSpacing.space4),
                            Text(
                              _velocityStatusText(context),
                              style: AppTextStyles.labelChip.copyWith(
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    PtMetricCard(
                      icon: Icons.fact_check_outlined,
                      iconBg: AppColors.secondaryContainer,
                      iconColor: AppColors.secondary,
                      title: context.tr('Calorie Adherence', 'الالتزام بالسعرات'),
                      value: Text.rich(
                        TextSpan(
                          children: <InlineSpan>[
                            TextSpan(
                              text: '${summary.adherencePercent}%',
                              style: AppTextStyles.tabular(
                                AppTextStyles.titleLarge.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                            TextSpan(
                              text: context.tr(' on-target', ' ضمن الهدف'),
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            context.tr('Last 21 Days', 'آخر ٢١ يوماً'),
                            style: AppTextStyles.labelChip.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.space4),
                          Container(
                            width: 62,
                            height: 5,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: AppRadius.pillBorderRadius,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PtMetricCard(
                      icon: Icons.flag_outlined,
                      iconBg: AppColors.accentAIContainer,
                      iconColor: AppColors.accentAI,
                      title: context.tr('Goal Arrival', 'الوصول للهدف'),
                      value: Text.rich(
                        TextSpan(
                          children: <InlineSpan>[
                            TextSpan(
                              text: context.tr('$_weeks Weeks', '$_weeks أسبوع'),
                              style: AppTextStyles.tabular(
                                AppTextStyles.titleLarge.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                            TextSpan(
                              text: context.tr(' remaining', ' متبقٍ'),
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            _longDate,
                            style: AppTextStyles.labelChip.copyWith(
                              color: AppColors.accentAI,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr(
                              '${summary.target.toStringAsFixed(1)} kg Goal',
                              'الهدف ${summary.target.toStringAsFixed(1)} كجم',
                            ),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    Text(
                      context.tr('Health & Planning Tools', 'أدوات الصحة والتخطيط'),
                      style: AppTextStyles.titleMedium.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: quickTools.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: AppSpacing.space12,
                        mainAxisSpacing: AppSpacing.space12,
                        mainAxisExtent: 88,
                      ),
                      itemBuilder: (BuildContext context, int index) {
                        final _QuickToolItem tool = quickTools[index];
                        return SehatiCard(
                          padding: const EdgeInsets.all(AppSpacing.space12),
                          onTap: tool.onTap ??
                              () {
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      behavior: SnackBarBehavior.floating,
                                      content: Text(
                                        context.tr(
                                          'Opening ${tool.title}...',
                                          'جاري فتح ${tool.title}...',
                                        ),
                                      ),
                                    ),
                                  );
                              },
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: tool.iconBg,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm,
                                  ),
                                ),
                                child: Icon(
                                  tool.icon,
                                  size: 20,
                                  color: tool.iconColor,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.space8),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      tool.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.labelButton.copyWith(
                                        color: colors.onSurface,
                                      ),
                                    ),
                                    Text(
                                      tool.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    _noticeCard(),
                    const SizedBox(height: AppSpacing.space20),
                    CustomButton(
                      text: context.tr(
                        'Adjust Daily Deficit Target',
                        'تعديل عجز السعرات اليومي',
                      ),
                      leadingIcon: const Icon(Icons.tune),
                      onPressed: _openDeficitSheet,
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    CustomButton(
                      text: context.tr(
                        'Export Health Report',
                        'تصدير التقرير الصحي',
                      ),
                      variant: CustomButtonVariant.secondary,
                      leadingIcon: const Icon(Icons.ios_share),
                      onPressed: _openExportDialog,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.showBottomNav
          ? PtBottomNav(currentIndex: 3, onTap: widget.onBottomNavTap)
          : null,
    );
  }

  Widget _titleRow() {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                context.tr('METABOLIC INTELLIGENCE', 'ذكاء التمثيل الغذائي'),
                style: AppTextStyles.labelSmall.copyWith(
                  letterSpacing: 0.6,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                context.tr('Weight Trajectory', 'مسار تغيّر الوزن'),
                style: AppTextStyles.headlineLarge.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space12,
            vertical: AppSpacing.space8,
          ),
          decoration: BoxDecoration(
            color: AppColors.primaryContainer,
            borderRadius: AppRadius.pillBorderRadius,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.circle, size: 8, color: AppColors.primaryDark),
              const SizedBox(width: AppSpacing.space8),
              Text(
                context.tr('Active Sync', 'مزامنة نشطة'),
                style: AppTextStyles.labelChip.copyWith(
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _rangeSelector() {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      height: 40,
      padding: const EdgeInsets.all(AppSpacing.space4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < mockWeightRanges.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _rangeIndex = i),
                child: AnimatedContainer(
                  duration: AppConstants.shortAnimation,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == _rangeIndex ? colors.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    boxShadow: i == _rangeIndex ? AppShadows.level1 : null,
                  ),
                  child: Text(
                    mockWeightRanges[i].label,
                    style: AppTextStyles.labelButton.copyWith(
                      fontWeight:
                          i == _rangeIndex ? FontWeight.w600 : FontWeight.w500,
                      color: i == _rangeIndex
                          ? AppColors.primary
                          : colors.onSurface,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _noticeCard() {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: colors.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppColors.accentAI,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.psychology_outlined,
              size: 18,
              color: AppColors.onPrimary,
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.tr(
                    'AI Bio-Prediction Notice',
                    'ملاحظة التنبؤ الذكي للوزن',
                  ),
                  style: AppTextStyles.titleSmall.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  context.tr(
                    'Projections are dynamic estimations calibrated against your '
                    'logged caloric deficit and basal metabolic rate. Daily '
                    'hydration and sodium can introduce benign water weight '
                    'variations.',
                    'هذه التوقعات تقديرات ديناميكية محسوبة وفقاً لعجز السعرات المسجل '
                    'ومعدل الحرق الأساسي. قد يؤثر شرب الماء والأملاح يومياً على تقلبات '
                    'وزن السوائل بشكل طبيعي.',
                  ),
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openDeficitSheet() async {
    double temp = _deficit.toDouble();
    final int? result = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.bottomSheetBorderRadius,
      ),
      builder: (BuildContext ctx) {
        final ColorScheme colors = Theme.of(ctx).colorScheme;
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheet) {
            final double v = temp * 0.0012;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenMargin,
                AppSpacing.space16,
                AppSpacing.screenMargin,
                AppSpacing.space20 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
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
                    ctx.tr('Daily Deficit Target', 'هدف العجز اليومي للسعرات'),
                    style: AppTextStyles.headlineMedium.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  Text(
                    ctx.tr(
                      'Estimated loss ≈ ${v.toStringAsFixed(2)} kg / week',
                      'النقص المتوقع ≈ ${v.toStringAsFixed(2)} كجم / أسبوع',
                    ),
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  Center(
                    child: Text(
                      ctx.tr(
                        '−${temp.round()} kcal / day',
                        '−${temp.round()} سعرة / يوم',
                      ),
                      style: AppTextStyles.displayMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Slider(
                    value: temp,
                    min: 200,
                    max: 800,
                    divisions: 12,
                    activeColor: AppColors.primary,
                    inactiveColor: AppColors.primaryContainer,
                    label: '${temp.round()}',
                    onChanged: (double x) => setSheet(() => temp = x),
                  ),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text('200', style: AppTextStyles.bodySmall),
                      Text('800', style: AppTextStyles.bodySmall),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  CustomButton(
                    text: ctx.tr('Apply Target', 'تطبيق الهدف'),
                    onPressed: () => Navigator.of(ctx).pop(temp.round()),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    if (result != null && mounted) {
      setState(() => _deficit = result);
      final WeightPredictionFeatures? base = _features;
      if (base != null) {
        final WeightPredictionFeatures updated = base.withDeficitOverride(result);
        final WeightForecastResult? forecast =
            await OnDeviceWeightPredictor.predictTrajectory(updated);
        if (mounted && forecast != null) {
          setState(() {
            _features = updated;
            _mlForecast = forecast;
          });
          PlannerAndAssistantRepository.recordWeightPredictionSnapshot(
            currentWeightKg: _summary.current,
            targetWeightKg: _summary.target,
            dailyDeficitKcal: result,
            precomputedForecast: forecast,
          );
        }
      }
    }
  }

  Future<void> _openExportDialog() async {
    String format = 'PDF';
    final String? chosen = await showDialog<String>(
      context: context,
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setDialog) {
            return AlertDialog(
              title: Text(ctx.tr('Export Health Report', 'تصدير التقرير الصحي')),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (final String f in const <String>['PDF', 'CSV'])
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(f),
                      leading: Icon(
                        format == f
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: AppColors.primary,
                      ),
                      onTap: () => setDialog(() => format = f),
                    ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(ctx.tr('Cancel', 'إلغاء')),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(format),
                  child: Text(ctx.tr('Export', 'تصدير')),
                ),
              ],
            );
          },
        );
      },
    );
    if (chosen != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          content: Text(
            context.tr(
              'Health report exported as $chosen',
              'تم تصدير التقرير الصحي بصيغة $chosen',
            ),
          ),
        ),
      );
    }
  }
}

class _QuickToolItem {
  const _QuickToolItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final VoidCallback? onTap;
}
