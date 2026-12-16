import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/sehati_avatar_image.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/daily_sync_notifier.dart';
import '../../../shared/repositories/daily_tracking_repository.dart';
import '../../../shared/repositories/health_progress_repository.dart';
import '../../../shared/repositories/planner_and_assistant_repository.dart';
import '../../ai_assistant/data/ai_assistant_models.dart';
import '../../food_diary/data/food_diary_models.dart';
import '../../nutrition_planner/data/nutrition_planner_models.dart';
import '../data/dashboard_mock_data.dart';
import '../widgets/ai_insight_card.dart';
import '../widgets/caloric_budget_card.dart';
import '../widgets/dashboard_bottom_nav.dart';
import '../widgets/quick_actions_section.dart';
import '../widgets/today_meals_section.dart';

/// Screen 09 — Home Dashboard (`screen_09_home_dashboard`).
///
/// Daily nutrition & wellness hub displaying caloric budget, macro progress,
/// AI coach insight, quick actions, and today's meal timeline using local mock data.
class Screen09HomeDashboard extends StatefulWidget {
  const Screen09HomeDashboard({
    super.key,
    this.initialState = DashboardMockData.initialDashboard,
    this.showBottomNav = true,
    this.onNotificationsTap,
    this.onProfileTap,
    this.onAiAssistantTap,
    this.onScanFoodTap,
    this.onManualLogTap,
    this.onDiaryTap,
    this.onGoalsTap,
    this.onWeightTrackerTap,
    this.onCalorieBudgetTap,
  });

  final HomeDashboardState initialState;
  final bool showBottomNav;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onAiAssistantTap;
  final VoidCallback? onScanFoodTap;
  final VoidCallback? onManualLogTap;
  final VoidCallback? onDiaryTap;
  final VoidCallback? onGoalsTap;
  final VoidCallback? onWeightTrackerTap;
  final VoidCallback? onCalorieBudgetTap;

  @override
  State<Screen09HomeDashboard> createState() => _Screen09HomeDashboardState();
}

class _Screen09HomeDashboardState extends State<Screen09HomeDashboard> {
  late HomeDashboardState _state;
  late bool _isInitialLoading;
  bool _waterFeedbackActive = false;
  bool _isSyncInFlight = false;
  bool _pendingResync = false;
  Timer? _waterFeedbackTimer;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _state = widget.initialState;
    _isInitialLoading =
        SupabaseService.isInitialized && AuthRepository.currentUser != null;
    DailySyncNotifier.instance.addListener(_onDailySync);
    _loadLiveDashboard();
  }

  @override
  void dispose() {
    DailySyncNotifier.instance.removeListener(_onDailySync);
    _waterFeedbackTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _onDailySync() {
    _loadLiveDashboard();
  }

  Future<void> _loadLiveDashboard() async {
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
      final HomeDashboardState live =
          await DailyTrackingRepository.fetchDashboardState();
      if (!mounted) return;
      setState(() {
        _state = live;
        _isInitialLoading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _isInitialLoading = false);
      }
    } finally {
      _isSyncInFlight = false;
      if (_pendingResync && mounted) {
        _pendingResync = false;
        _loadLiveDashboard();
      }
    }
  }

  Future<void> _handleLogWater() async {
    _waterFeedbackTimer?.cancel();
    final double optimisticNext = _state.waterLoggedLiters + 0.25;
    setState(() {
      _state = _state.copyWith(
        waterLoggedLiters: optimisticNext > (_state.waterGoalLiters + 1.5)
            ? _state.waterLoggedLiters
            : double.parse(optimisticNext.toStringAsFixed(2)),
      );
      _waterFeedbackActive = true;
    });
    _waterFeedbackTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      setState(() {
        _waterFeedbackActive = false;
      });
    });

    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
      try {
        final int updatedMl = await DailyTrackingRepository.addWaterMl(250);
        if (!mounted) return;
        setState(() {
          _state = _state.copyWith(
            waterLoggedLiters:
                double.parse((updatedMl / 1000.0).toStringAsFixed(2)),
          );
        });
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(AuthRepository.friendlyErrorMessage(error))),
          );
      }
    }
  }

  void _showPendingIntegrationMessage(String targetName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$targetName will open via AppRoutes after integration.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleWeightCheckIn() {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController controller = TextEditingController(
      text: _state.suggestedWeightKg.toStringAsFixed(1),
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            AppSpacing.space20,
            AppSpacing.screenMargin,
            MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.space24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      sheetContext.tr('Weight Check-in', 'تسجيل الوزن'),
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: Theme.of(sheetContext).colorScheme.onSurface,
                      ),
                    ),
                    if (widget.onWeightTrackerTap != null)
                      TextButton(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          widget.onWeightTrackerTap!();
                        },
                        child: Text(sheetContext.tr('History', 'السجل')),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  sheetContext.isArabic
                      ? _state.lastWeightNote
                          .replaceAll('Last recorded:', 'آخر تسجيل:')
                          .replaceAll('(Just now)', '(الآن)')
                      : _state.lastWeightNote,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.space16),
                CustomTextField(
                  controller: controller,
                  label: sheetContext.tr("Today's Weight (kg)", 'وزن اليوم (كجم)'),
                  hintText: 'e.g. 61.2',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  prefixIcon: const Icon(Icons.monitor_weight_outlined),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return sheetContext.tr(
                        'Please enter your current weight.',
                        'من فضلك أدخل وزنك الحالي.',
                      );
                    }
                    final double? parsed = double.tryParse(value.trim());
                    if (parsed == null || parsed < 25 || parsed > 300) {
                      return sheetContext.tr(
                        'Enter a valid weight between 25 and 300 kg.',
                        'أدخل وزناً صحيحاً بين 25 و300 كجم.',
                      );
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.space16),
                CustomButton(
                  text: sheetContext.tr('Save Weight Check-in', 'حفظ الوزن'),
                  onPressed: () async {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    final double enteredWeight =
                        double.parse(controller.text.trim());
                    setState(() {
                      _state = _state.copyWith(
                        lastWeightKg: enteredWeight,
                        suggestedWeightKg: double.parse(
                          (enteredWeight - 0.2).toStringAsFixed(1),
                        ),
                        lastWeightNote:
                            'Last recorded: ${enteredWeight.toStringAsFixed(1)} kg (Just now)',
                      );
                    });
                    Navigator.of(sheetContext).pop();
                    if (SupabaseService.isInitialized &&
                        AuthRepository.currentUser != null) {
                      try {
                        await HealthProgressRepository.logWeight(
                          weightKg: enteredWeight,
                          date: DateTime.now(),
                          contextTags: const <String>['Quick Check-in'],
                        );
                      } catch (error) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content:
                                  Text(AuthRepository.friendlyErrorMessage(error)),
                            ),
                          );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(controller.dispose);
  }

  Future<void> _handleLogDinner() async {
    if (widget.onScanFoodTap != null) {
      widget.onScanFoodTap!();
      return;
    }
    List<DashboardMealEntry> suggestions = DashboardMockData.dinnerSuggestions;
    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
      final Map<MealSlotType, List<PlannedMeal>> bySlot =
          await PlannerAndAssistantRepository.fetchPublicMealsBySlot();
      final List<PlannedMeal>? dinners = bySlot[MealSlotType.dinner];
      if (dinners != null && dinners.isNotEmpty) {
        suggestions = dinners
            .take(4)
            .map(
              (PlannedMeal m) => DashboardMealEntry(
                id: m.id,
                mealType: 'Dinner',
                timeLabel: '8:00 PM',
                title: m.title,
                calories: m.calories,
                proteinGrams: m.proteinGrams,
                carbsGrams: m.carbsGrams,
                fatsGrams: m.fatGrams,
              ),
            )
            .toList(growable: false);
      }
    }
    if (!mounted) return;
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            AppSpacing.space20,
            AppSpacing.screenMargin,
            AppSpacing.space24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                sheetContext.tr('Quick Log Dinner', 'تسجيل سريع للعشاء'),
                style: AppTextStyles.headlineMedium.copyWith(
                  color: Theme.of(sheetContext).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.space4),
              Text(
                sheetContext.tr(
                  'Recommended options for your ${_state.caloriesRemaining} kcal remaining budget:',
                  'خيارات مقترحة ضمن المتبقي لك (${_state.caloriesRemaining} سعرة):',
                ),
                style: AppTextStyles.bodySmall.copyWith(
                  color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.space16),
              ...suggestions.map(
                (DashboardMealEntry suggestion) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.space8),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.cardBorderRadius,
                      side: const BorderSide(color: AppColors.border),
                    ),
                    title: Text(
                      suggestion.title,
                      style: AppTextStyles.bodyMediumStrong,
                    ),
                    subtitle: Text(
                      '${suggestion.proteinGrams}g P • ${suggestion.carbsGrams}g C • ${suggestion.fatsGrams}g F',
                      style: AppTextStyles.bodySmall,
                    ),
                    trailing: Text(
                      '${suggestion.calories} kcal',
                      style: AppTextStyles.tabular(
                        AppTextStyles.labelButton.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    onTap: () async {
                      Navigator.of(sheetContext).pop();
                      setState(() {
                        _state = _state.copyWith(
                          meals: <DashboardMealEntry>[
                            ..._state.meals,
                            suggestion,
                          ],
                        );
                      });
                      if (SupabaseService.isInitialized &&
                          AuthRepository.currentUser != null) {
                        await DailyTrackingRepository.addFoodLog(
                          LoggedFoodEntry(
                            id: suggestion.id,
                            name: suggestion.title,
                            servingText: '1 serving',
                            servingGrams: 250,
                            baseCalories: suggestion.calories,
                            baseProteinGrams: suggestion.proteinGrams.toDouble(),
                            baseCarbsGrams: suggestion.carbsGrams.toDouble(),
                            baseFatGrams: suggestion.fatsGrams.toDouble(),
                            mealType: MealType.dinner,
                            source: FoodEntrySource.search,
                          ),
                        );
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleMealTap(DashboardMealEntry meal) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            AppSpacing.space20,
            AppSpacing.screenMargin,
            AppSpacing.space24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(meal.mealType, style: AppTextStyles.labelChip),
              const SizedBox(height: 4),
              Text(meal.title, style: AppTextStyles.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Logged at ${meal.timeLabel} • ${meal.calories} kcal',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.space16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    _MacroDetailChip(
                      label: sheetContext.tr('Protein', 'بروتين'),
                      grams: meal.proteinGrams,
                      color: AppColors.macroProtein,
                    ),
                    _MacroDetailChip(
                      label: sheetContext.tr('Carbs', 'كربوهيدرات'),
                      grams: meal.carbsGrams,
                      color: AppColors.macroCarbs,
                    ),
                    _MacroDetailChip(
                      label: sheetContext.tr('Fats', 'دهون'),
                      grams: meal.fatsGrams,
                      color: AppColors.macroFat,
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleNotificationsTap() async {
    if (widget.onNotificationsTap != null) {
      widget.onNotificationsTap!();
      return;
    }
    List<({String title, String body, String time})> items =
        DashboardMockData.notifications;
    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
      final List<NotificationItem> live =
          await PlannerAndAssistantRepository.fetchNotifications();
      if (live.isNotEmpty) {
        items = live
            .take(4)
            .map(
              (NotificationItem n) => (
                title: n.title,
                body: n.insightSummary ?? n.badgeLabel ?? 'SEHATI reminder',
                time: n.timestampLabel,
              ),
            )
            .toList(growable: false);
      }
    }
    if (!mounted) return;
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            AppSpacing.space20,
            AppSpacing.screenMargin,
            AppSpacing.space24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                sheetContext.tr('Notifications', 'الإشعارات'),
                style: AppTextStyles.headlineMedium.copyWith(
                  color: Theme.of(sheetContext).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.space12),
              ...items.map(
                (({String title, String body, String time}) item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primaryContainer,
                    child: Icon(
                      Icons.notifications_active_outlined,
                      color: AppColors.primaryDark,
                      size: 20,
                    ),
                  ),
                  title: Text(item.title, style: AppTextStyles.bodyMediumStrong),
                  subtitle: Text(item.body, style: AppTextStyles.bodySmall),
                  trailing: Text(item.time, style: AppTextStyles.labelSmall),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            // Top App Header
            _DashboardTopHeader(
              avatarAssetPath: _state.avatarAssetPath,
              avatarUrl: _isInitialLoading ? null : _state.avatarUrl,
              onNotificationsTap: _handleNotificationsTap,
              onProfileTap: widget.onProfileTap ??
                  () => _showPendingIntegrationMessage('Profile & Settings'),
            ),
            // Scrollable Body
            Expanded(
              child: _isInitialLoading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                onRefresh: _loadLiveDashboard,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  controller: _scrollController,
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screenMargin,
                    AppSpacing.space12,
                    AppSpacing.screenMargin,
                    widget.showBottomNav
                        ? AppSpacing.space32
                        : AppSpacing.space24,
                  ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Greeting Banner
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            context.isArabic
                                ? _state.greeting.replaceFirst('Good afternoon,', 'أهلاً،').replaceFirst('Good morning,', 'صباح الخير،').replaceFirst('Good evening,', 'مساء الخير،')
                                : _state.greeting,
                            style: AppTextStyles.headlineLarge,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text('👋', style: TextStyle(fontSize: 20)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: <Widget>[
                        Text(
                          _state.dateLabel,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space8),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: AppColors.border,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space8),
                        Text(
                          context.tr(
                            '🔥 Day ${_state.streakDays} Streak',
                            '🔥 سلسلة ${_state.streakDays} يوم',
                          ),
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space16),

                    // Caloric Budget & Macro Card
                    CaloricBudgetCard(
                      dashboardState: _state,
                      onTap: widget.onCalorieBudgetTap,
                    ),
                    const SizedBox(height: AppSpacing.space16),

                    // AI Insight Card
                    AiInsightCard(
                      remainingProteinGrams: _state.remainingProteinGrams,
                      remainingCalories: _state.caloriesRemaining,
                      onTap: widget.onAiAssistantTap ??
                          () => _showPendingIntegrationMessage(
                                'AI Nutrition Assistant',
                              ),
                    ),
                    const SizedBox(height: AppSpacing.space16),

                    // Quick Actions Section
                    QuickActionsSection(
                      waterLoggedLiters: _state.waterLoggedLiters,
                      waterGoalLiters: _state.waterGoalLiters,
                      waterLoggedFeedback: _waterFeedbackActive,
                      lastWeightNote: _state.lastWeightNote,
                      suggestedWeightKg: _state.suggestedWeightKg,
                      onScanFoodTap: widget.onScanFoodTap ??
                          () => _showPendingIntegrationMessage('AI Food Scanner'),
                      onLogWaterTap: _handleLogWater,
                      onManualLogTap: widget.onManualLogTap ??
                          () => _showPendingIntegrationMessage(
                                'Add Food Manually',
                              ),
                      onWeightCheckInTap: _handleWeightCheckIn,
                    ),
                    const SizedBox(height: AppSpacing.space16),

                    // Today's Meals Timeline
                    TodayMealsSection(
                      meals: _state.meals,
                      remainingCalories: _state.caloriesRemaining,
                      remainingProteinGrams: _state.remainingProteinGrams,
                      hasDinnerLogged: _state.hasDinnerLogged,
                      onViewFullDiaryTap: widget.onDiaryTap ??
                          () => _showPendingIntegrationMessage('Food Diary'),
                      onLogDinnerTap: _handleLogDinner,
                      onMealTap: _handleMealTap,
                    ),
                  ],
                ),
              ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.showBottomNav
          ? DashboardBottomNav(
              onHomeTap: () {
                _scrollController.animateTo(
                  0,
                  duration: AppConstants.mediumAnimation,
                  curve: Curves.easeOut,
                );
              },
              onDiaryTap: widget.onDiaryTap ??
                  () => _showPendingIntegrationMessage('Food Diary'),
              onScanAiTap: widget.onScanFoodTap ??
                  () => _showPendingIntegrationMessage('AI Food Scanner'),
              onGoalsTap: widget.onGoalsTap ??
                  () => _showPendingIntegrationMessage('Goals & Progress'),
              onProfileTap: widget.onProfileTap ??
                  () => _showPendingIntegrationMessage('Profile & Settings'),
            )
          : null,
    );
  }
}

class _DashboardTopHeader extends StatelessWidget {
  const _DashboardTopHeader({
    required this.avatarAssetPath,
    this.avatarUrl,
    required this.onNotificationsTap,
    required this.onProfileTap,
  });

  final String avatarAssetPath;
  final String? avatarUrl;
  final VoidCallback onNotificationsTap;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenMargin),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.94),
        border: Border(
          bottom: BorderSide(color: colors.outline, width: 0.8),
        ),
        boxShadow: AppShadows.level0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xs),
                child: Image.asset(
                  AppConstants.sehatiLogoPath,
                  width: 34,
                  height: 34,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    AppConstants.appName,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                    ),
                  ),
                  Text(
                    context.tr('Daily Dashboard', 'لوحة المتابعة اليومية'),
                    style: AppTextStyles.labelSmall.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: <Widget>[
              IconButton(
                onPressed: onNotificationsTap,
                icon: Icon(
                  Icons.notifications_none_rounded,
                  size: 22,
                  color: colors.onSurfaceVariant,
                ),
                tooltip: context.tr('Notifications', 'الإشعارات'),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: onProfileTap,
                borderRadius: AppRadius.pillBorderRadius,
                child: Stack(
                  children: <Widget>[
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.25),
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: SehatiAvatarImage(
                          avatarUrl: avatarUrl,
                          assetPath: avatarAssetPath,
                          fallbackIconSize: 20,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.surface,
                            width: 1.8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroDetailChip extends StatelessWidget {
  const _MacroDetailChip({
    required this.label,
    required this.grams,
    required this.color,
  });

  final String label;
  final int grams;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space16,
        vertical: AppSpacing.space12,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Column(
        children: <Widget>[
          Text(
            '${grams}g',
            style: AppTextStyles.tabular(
              AppTextStyles.titleMedium.copyWith(color: color),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
