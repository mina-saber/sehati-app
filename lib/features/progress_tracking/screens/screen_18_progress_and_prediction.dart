import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/sehati_card.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/daily_sync_notifier.dart';
import '../../../shared/repositories/health_progress_repository.dart';
import '../data/progress_mock_data.dart';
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

  @override
  void initState() {
    super.initState();
    DailySyncNotifier.instance.addListener(_onDailySync);
    _loadLiveProgress();
  }

  @override
  void dispose() {
    DailySyncNotifier.instance.removeListener(_onDailySync);
    super.dispose();
  }

  void _onDailySync() {
    _loadLiveProgress();
  }

  Future<void> _loadLiveProgress() async {
    if (!SupabaseService.isInitialized || AuthRepository.currentUser == null) {
      return;
    }
    final ProgressOverviewSnapshot snapshot =
        await HealthProgressRepository.fetchProgressOverview();
    if (!mounted) return;
    setState(() {
      _summary = snapshot.summary;
      _deficit = snapshot.summary.defaultDeficit;
      _weightPoints = snapshot.weightPoints;
    });
  }

  double get _velocity => (_deficit <= 0 ? 350 : _deficit) * 0.0012;

  int get _weeks {
    final double remaining = (_summary.current - _summary.target).abs();
    return (remaining / _velocity).ceil().clamp(0, 260);
  }

  DateTime get _goalDate =>
      _summary.baseDate.add(Duration(days: _weeks * 7));

  String get _shortDate => '${_months[_goalDate.month - 1]} ${_goalDate.day}';
  String get _longDate => '$_shortDate, ${_goalDate.year}';

  String get _velocityStatus {
    if (_velocity < 0.25) return 'Slow';
    if (_velocity > 0.9) return 'Aggressive';
    return 'Optimal';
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
    final WeightSummary summary = _summary;
    final WeightRangeData range = _resolvedRange();

    final List<_QuickToolItem> quickTools = <_QuickToolItem>[
      _QuickToolItem(
        title: 'Weight Log',
        subtitle: 'Track weigh-ins',
        icon: Icons.monitor_weight_outlined,
        iconBg: AppColors.primaryContainer,
        iconColor: AppColors.primaryDark,
        onTap: widget.onWeightTrackerTap,
      ),
      _QuickToolItem(
        title: 'Activity',
        subtitle: 'Workouts & steps',
        icon: Icons.directions_run_rounded,
        iconBg: AppColors.secondaryContainer,
        iconColor: AppColors.secondary,
        onTap: widget.onActivityTrackerTap,
      ),
      _QuickToolItem(
        title: 'Meal Planner',
        subtitle: 'Weekly menu',
        icon: Icons.calendar_month_outlined,
        iconBg: AppColors.accentAIContainer,
        iconColor: AppColors.accentAI,
        onTap: widget.onMealPlannerTap,
      ),
      _QuickToolItem(
        title: 'Healthy Swaps',
        subtitle: 'Smart alternatives',
        icon: Icons.swap_horiz_rounded,
        iconBg: AppColors.warningContainer,
        iconColor: AppColors.warning,
        onTap: widget.onHealthyAlternativesTap,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            PtAppHeader(
              onNotificationsTap: widget.onNotificationsTap,
              onProfileTap: widget.onProfileTap,
            ),
            Expanded(
              child: SingleChildScrollView(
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
                      title: 'Weight Velocity',
                      value: Text.rich(
                        TextSpan(
                          children: <InlineSpan>[
                            TextSpan(
                              text: '-${_velocity.toStringAsFixed(2)} kg',
                              style: AppTextStyles.tabular(
                                AppTextStyles.titleLarge,
                              ),
                            ),
                            const TextSpan(
                              text: ' / week',
                              style: AppTextStyles.bodySmall,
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
                              _velocityStatus,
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
                      title: 'Calorie Adherence',
                      value: Text.rich(
                        TextSpan(
                          children: <InlineSpan>[
                            TextSpan(
                              text: '${summary.adherencePercent}%',
                              style: AppTextStyles.tabular(
                                AppTextStyles.titleLarge,
                              ),
                            ),
                            const TextSpan(
                              text: ' on-target',
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      trailing: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            'Last 21 Days',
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
                      title: 'Goal Arrival',
                      value: Text.rich(
                        TextSpan(
                          children: <InlineSpan>[
                            TextSpan(
                              text: '$_weeks Weeks',
                              style: AppTextStyles.tabular(
                                AppTextStyles.titleLarge,
                              ),
                            ),
                            const TextSpan(
                              text: ' remaining',
                              style: AppTextStyles.bodySmall,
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
                            '${summary.target.toStringAsFixed(1)} kg Goal',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    const Text(
                      'Health & Planning Tools',
                      style: AppTextStyles.titleMedium,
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
                                      content: Text('Opening ${tool.title}...'),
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
                                      style: AppTextStyles.labelButton,
                                    ),
                                    Text(
                                      tool.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.bodySmall,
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
                      text: 'Adjust Daily Deficit Target',
                      leadingIcon: const Icon(Icons.tune),
                      onPressed: _openDeficitSheet,
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    CustomButton(
                      text: 'Export Health Report',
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'METABOLIC INTELLIGENCE',
                style: AppTextStyles.labelSmall.copyWith(
                  letterSpacing: 0.6,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Weight Trajectory',
                style: AppTextStyles.headlineLarge,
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
                'Active Sync',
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
    return Container(
      height: 40,
      padding: const EdgeInsets.all(AppSpacing.space4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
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
                    color: i == _rangeIndex
                        ? AppColors.surface
                        : Colors.transparent,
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
                          : AppColors.textPrimary,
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
    return Container(
      width: double.infinity,
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.accentAIContainer,
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: AppColors.border),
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
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'AI Bio-Prediction Notice',
                  style: AppTextStyles.titleSmall,
                ),
                SizedBox(height: AppSpacing.space4),
                Text(
                  'Projections are dynamic estimations calibrated against your '
                  'logged caloric deficit and basal metabolic rate. Daily '
                  'hydration and sodium can introduce benign water weight '
                  'variations.',
                  style: AppTextStyles.bodyMedium,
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
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.bottomSheetBorderRadius,
      ),
      builder: (BuildContext ctx) {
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
                        color: AppColors.border,
                        borderRadius: AppRadius.pillBorderRadius,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  const Text(
                    'Daily Deficit Target',
                    style: AppTextStyles.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  Text(
                    'Estimated loss ≈ ${v.toStringAsFixed(2)} kg / week',
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  Center(
                    child: Text(
                      '−${temp.round()} kcal / day',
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
                    text: 'Apply Target',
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
              title: const Text('Export Health Report'),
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
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(format),
                  child: const Text('Export'),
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
          content: Text('Health report exported as $chosen'),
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
