import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/daily_sync_notifier.dart';
import '../../../shared/repositories/daily_tracking_repository.dart';
import '../../../shared/repositories/health_progress_repository.dart';
import '../data/nutrition_planner_mock_data.dart';
import '../data/nutrition_planner_models.dart';
import '../widgets/bio_insight_banner.dart';
import '../widgets/caloric_budget_hero_card.dart';
import '../widgets/macro_breakdown_card.dart';
import '../widgets/micronutrients_hydration_card.dart';
import '../widgets/nutrition_planner_formatters.dart';
import '../widgets/nutrition_planner_header.dart';
import '../widgets/nutrition_planner_sheets.dart';
import '../widgets/recommended_meal_banner.dart';

/// Screen 14: Nutrition Details.
///
/// Displays the daily caloric budget, macronutrient breakdown, AI bio-insight,
/// micronutrients & water hydration tracking, recommended dinner preview,
/// and quick actions (`Open Food Diary` and `Log Water (+250ml)`).
class Screen14NutritionDetails extends StatefulWidget {
  const Screen14NutritionDetails({
    super.key,
    this.onBack,
    this.onOpenFoodDiary,
    this.onOpenMealPlanner,
  });

  final VoidCallback? onBack;
  final VoidCallback? onOpenFoodDiary;
  final VoidCallback? onOpenMealPlanner;

  @override
  State<Screen14NutritionDetails> createState() =>
      _Screen14NutritionDetailsState();
}

class _Screen14NutritionDetailsState extends State<Screen14NutritionDetails> {
  late List<NutritionDaySummary> _summaries;
  List<WeeklyNutritionDayPoint> _weeklyPoints =
      NutritionPlannerMockData.weeklyTrendPoints;
  int _selectedDayIndex = 2; // Default to Today in mock mode
  bool _isWeeklyMode = false;
  bool _hasLoadedLive = false;
  late bool _isInitialLoading;
  bool _isSyncInFlight = false;
  bool _pendingResync = false;

  @override
  void initState() {
    super.initState();
    _summaries = List<NutritionDaySummary>.of(
      NutritionPlannerMockData.daySummaries,
    );
    _isInitialLoading =
        SupabaseService.isInitialized && AuthRepository.currentUser != null;
    DailySyncNotifier.instance.addListener(_onDailySync);
    _loadLiveSummaries();
  }

  @override
  void dispose() {
    DailySyncNotifier.instance.removeListener(_onDailySync);
    super.dispose();
  }

  void _onDailySync() {
    if (!DailySyncNotifier.instance.affects(const <DailySyncScope>{
      DailySyncScope.food,
      DailySyncScope.hydration,
      DailySyncScope.goals,
    })) {
      return;
    }
    _loadLiveSummaries();
  }

  Future<void> _loadLiveSummaries() async {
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
      final List<dynamic> fetched = await Future.wait<dynamic>(<Future<dynamic>>[
        HealthProgressRepository.fetchNutritionSummaries(),
        HealthProgressRepository.fetchWeeklyNutritionTrend(),
      ]);
      final List<NutritionDaySummary> live =
          fetched[0] as List<NutritionDaySummary>;
      final List<WeeklyNutritionDayPoint> weekly =
          fetched[1] as List<WeeklyNutritionDayPoint>;
      if (!mounted) return;
      setState(() {
        if (live.isNotEmpty) {
          _summaries = live;
          if (!_hasLoadedLive) {
            _hasLoadedLive = true;
            _selectedDayIndex = live.length >= 3 ? 1 : 0;
          } else if (_selectedDayIndex >= _summaries.length) {
            _selectedDayIndex = _summaries.length - 1;
          }
        }
        if (weekly.isNotEmpty) {
          _weeklyPoints = weekly;
        }
        _isInitialLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isInitialLoading = false);
    } finally {
      _isSyncInFlight = false;
      if (_pendingResync && mounted) {
        _pendingResync = false;
        _loadLiveSummaries();
      }
    }
  }

  NutritionDaySummary get _currentSummary => _summaries[_selectedDayIndex];

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _logWater() async {
    final NutritionDaySummary current = _currentSummary;
    final double maxWater = current.waterTargetLiters + 0.5;
    if (current.waterLiters >= maxWater) {
      _showSnackBar('Daily hydration cap reached.');
      return;
    }

    final double nextWater = ((current.waterLiters + 0.25) * 100).round() / 100;
    final double clamped = nextWater > maxWater ? maxWater : nextWater;

    setState(() {
      _summaries[_selectedDayIndex] = current.copyWith(waterLiters: clamped);
    });

    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
      final DateTime? targetDate = DateTime.tryParse(current.id);
      await DailyTrackingRepository.addWaterMl(250, date: targetDate);
    }

    if (!mounted) return;
    final int pct = ((clamped / current.waterTargetLiters) * 100).round();
    _showSnackBar(
      pct >= 100
          ? 'Water logged (+250ml) • Hydration goal reached!'
          : 'Water logged (+250ml) • ${NutritionPlannerFormatters.formatLiters(clamped)} / ${current.waterTargetLiters.toStringAsFixed(1)}L',
    );
  }

  Future<void> _pickDate() async {
    final int? chosenIndex = await NutritionPlannerSheets.showDatePickerSheet(
      context: context,
      summaries: _summaries,
      selectedIndex: _selectedDayIndex,
    );
    if (chosenIndex != null && chosenIndex != _selectedDayIndex) {
      setState(() => _selectedDayIndex = chosenIndex);
    }
  }

  void _openHydrationAdjustDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(dialogContext.tr('Water Hydration', 'شرب الماء')),
          content: Text(
            dialogContext.tr(
              'Current intake: ${NutritionPlannerFormatters.formatLiters(_currentSummary.waterLiters)} '
              'of ${_currentSummary.waterTargetLiters.toStringAsFixed(1)}L target.',
              'الاستهلاك الحالي: ${NutritionPlannerFormatters.formatLiters(_currentSummary.waterLiters)} '
              'من الهدف (${_currentSummary.waterTargetLiters.toStringAsFixed(1)} لتر).',
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                setState(() {
                  _summaries[_selectedDayIndex] =
                      _currentSummary.copyWith(waterLiters: 0.0);
                });
                Navigator.of(dialogContext).pop();
                _showSnackBar(
                  context.tr(
                    'Hydration counter reset to 0.0L.',
                    'تمت إعادة ضبط عداد الماء إلى 0.0 لتر.',
                  ),
                );
              },
              child: Text(dialogContext.tr('Reset', 'تصفير')),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _logWater();
              },
              child: Text(dialogContext.tr('Add +250ml', 'إضافة +٢٥٠ مل')),
            ),
          ],
        );
      },
    );
  }

  (Color accent, Color badgeBg, IconData icon) _macroStyle(String macroId) {
    return switch (macroId) {
      'protein' => (
          AppColors.macroProtein,
          const Color(0xFFEFF6FF),
          Icons.info_outline_rounded,
        ),
      'carbs' => (
          AppColors.macroCarbs,
          const Color(0xFFFFFBEB),
          Icons.eco_outlined,
        ),
      _ => (
          AppColors.macroFat,
          const Color(0xFFFDF2F8),
          Icons.check_circle_outline_rounded,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final NutritionDaySummary summary = _currentSummary;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            NutritionPlannerHeader(
              title: context.tr('Nutrition Details', 'تفاصيل التغذية'),
              subtitle: summary.dateLabel,
              showBrandLabel: true,
              onBack: widget.onBack,
              onSubtitleTap: _pickDate,
              actions: <Widget>[
                IconButton(
                  onPressed: _pickDate,
                  icon: Icon(
                    Icons.calendar_today_outlined,
                    size: 21,
                    color: colors.onSurfaceVariant,
                  ),
                  tooltip: context.tr('Change date', 'تغيير التاريخ'),
                ),
                IconButton(
                  onPressed: () => NutritionPlannerSheets.showShareSummarySheet(
                    context: context,
                    summary: summary,
                  ),
                  icon: Icon(
                    Icons.share_outlined,
                    size: 21,
                    color: colors.onSurfaceVariant,
                  ),
                  tooltip: context.tr('Share summary', 'مشاركة الملخص'),
                ),
              ],
            ),
            Expanded(
              child: _isInitialLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenMargin,
                  AppSpacing.space16,
                  AppSpacing.screenMargin,
                  AppSpacing.space24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _ViewModeToggle(
                      isWeeklyMode: _isWeeklyMode,
                      onChanged: (bool weekly) {
                        setState(() => _isWeeklyMode = weekly);
                      },
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    CaloricBudgetHeroCard(
                      summary: summary,
                      isWeeklyMode: _isWeeklyMode,
                      weeklyPoints: _weeklyPoints,
                    ),
                    const SizedBox(height: AppSpacing.space20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          context.tr(
                            'Target Macronutrients',
                            'العناصر الغذائية المستهدفة',
                          ),
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest,
                            borderRadius: AppRadius.pillBorderRadius,
                          ),
                          child: Text(
                            _isWeeklyMode
                                ? context.tr('Weekly Avg', 'المتوسط الأسبوعي')
                                : context.tr('Real-time Split', 'التوزيع المباشر'),
                            style: AppTextStyles.labelSmall.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    for (int i = 0; i < summary.macros.length; i++) ...<Widget>[
                      Builder(
                        builder: (BuildContext context) {
                          final MacroDetail macro = summary.macros[i];
                          final (
                            Color accent,
                            Color badgeBg,
                            IconData icon,
                          ) = _macroStyle(macro.id);

                          return MacroBreakdownCard(
                            macro: macro,
                            accentColor: accent,
                            badgeBackground: badgeBg,
                            helperIcon: icon,
                            onTap: () =>
                                NutritionPlannerSheets.showMacroSourcesSheet(
                              context: context,
                              macro: macro,
                              accentColor: accent,
                            ),
                          );
                        },
                      ),
                      if (i < summary.macros.length - 1)
                        const SizedBox(height: AppSpacing.space12),
                    ],
                    const SizedBox(height: AppSpacing.space16),
                    BioInsightBanner(
                      title: summary.bioInsightTitle,
                      badgeLabel: summary.bioInsightBadge,
                      message: summary.bioInsightMessage,
                    ),
                    const SizedBox(height: AppSpacing.space20),
                    Text(
                      context.tr(
                        'Micronutrients & Hydration',
                        'الفيتامينات والترطيب',
                      ),
                      style: AppTextStyles.titleMedium.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    MicronutrientsHydrationCard(
                      micronutrients: summary.micronutrients,
                      waterLiters: summary.waterLiters,
                      waterTargetLiters: summary.waterTargetLiters,
                      onHydrationTap: _openHydrationAdjustDialog,
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    RecommendedMealBanner(
                      meal: summary.recommendedDinner,
                      onTap: () {
                        final RecommendedMealPreview dinner =
                            summary.recommendedDinner;
                        NutritionPlannerSheets.showMealDetailSheet(
                          context: context,
                          title: dinner.title,
                          subtitle: dinner.badgeLabel,
                          imagePath: dinner.imagePath,
                          calories: dinner.calories,
                          proteinGrams: dinner.proteinGrams,
                          carbsGrams: dinner.carbsGrams,
                          fatGrams: dinner.fatGrams,
                          prepTime: dinner.prepTime,
                          ingredients: dinner.ingredients,
                          primaryActionLabel: widget.onOpenMealPlanner != null
                              ? context.tr(
                                  'Open in Meal Planner',
                                  'فتح في مخطط الوجبات',
                                )
                              : context.tr(
                                  'Log Recommended Dinner',
                                  'تسجيل العشاء المقترح',
                                ),
                          onPrimaryAction: () {
                            if (widget.onOpenMealPlanner != null) {
                              widget.onOpenMealPlanner!();
                            } else {
                              _showSnackBar(
                                context.tr(
                                  '${dinner.title} added to your food diary.',
                                  'تمت إضافة ${dinner.title} إلى يومياتك.',
                                ),
                              );
                            }
                          },
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: Material(
                              color: colors.tertiaryContainer,
                              borderRadius: AppRadius.buttonBorderRadius,
                              child: InkWell(
                                onTap: () {
                                  if (widget.onOpenFoodDiary != null) {
                                    widget.onOpenFoodDiary!();
                                  } else {
                                    _showSnackBar(
                                      context.tr(
                                        'Opening Food Diary...',
                                        'جاري فتح يوميات الطعام...',
                                      ),
                                    );
                                  }
                                },
                                borderRadius: AppRadius.buttonBorderRadius,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Icon(
                                      Icons.menu_book_rounded,
                                      size: 18,
                                      color: colors.onSurface,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        context.tr(
                                          'Open Food Diary',
                                          'فتح يوميات الطعام',
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.labelChip.copyWith(
                                          color: colors.onSurface,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space8),
                        Expanded(
                          child: CustomButton(
                            text: context.tr(
                              'Log Water (+250ml)',
                              'تسجيل ماء (+٢٥٠ مل)',
                            ),
                            height: 48,
                            leadingIcon: const Icon(
                              Icons.add_circle_outline_rounded,
                              size: 18,
                            ),
                            onPressed: _logWater,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewModeToggle extends StatelessWidget {
  const _ViewModeToggle({
    required this.isWeeklyMode,
    required this.onChanged,
  });

  final bool isWeeklyMode;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: AppRadius.pillBorderRadius,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _ToggleSegment(
              label: context.tr('Day View', 'عرض اليوم'),
              selected: !isWeeklyMode,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _ToggleSegment(
              label: context.tr('Weekly Trend', 'الملخص الأسبوعي'),
              selected: isWeeklyMode,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleSegment extends StatelessWidget {
  const _ToggleSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: AppConstants.shortAnimation,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? colors.surface : Colors.transparent,
          borderRadius: AppRadius.pillBorderRadius,
          boxShadow: selected ? AppShadows.level1 : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.labelButton.copyWith(
            color: selected ? colors.onSurface : colors.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
