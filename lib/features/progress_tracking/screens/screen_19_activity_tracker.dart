import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/sehati_card.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/health_progress_repository.dart';
import '../../../shared/services/phone_step_tracker_service.dart';
import '../data/progress_mock_data.dart';
import '../widgets/burn_summary_card.dart';
import '../widgets/log_workout_sheet.dart';
import '../widgets/quick_activity_log.dart';
import '../widgets/weekly_rhythm_card.dart';
import '../widgets/workout_tile.dart';

/// Screen 19 – Activity Tracker.
class Screen19ActivityTracker extends StatefulWidget {
  const Screen19ActivityTracker({
    super.key,
    this.onBack,
    this.onProfileTap,
    this.title = 'Activity Tracker',
  });

  final VoidCallback? onBack;
  final VoidCallback? onProfileTap;
  final String title;

  @override
  State<Screen19ActivityTracker> createState() =>
      _Screen19ActivityTrackerState();
}

class _Screen19ActivityTrackerState extends State<Screen19ActivityTracker> {
  final List<WorkoutEntry> _workouts = List<WorkoutEntry>.of(
    mockTodayWorkouts,
  );
  List<WeeklyBar> _weeklyBars = mockWeeklyRhythm;
  int _completedDays = 5;
  int _streakDays = 4;
  int _weeklyTodayIndex = mockTodayIndex;

  int _phoneSteps = 0;
  int _lastSyncedPhoneSteps = 0;
  PhoneStepStatus _stepStatus = PhoneStepStatus.unavailable;
  StreamSubscription<int>? _stepSubscription;
  bool _isSyncing = false;
  late bool _isInitialLoading;

  bool get _isLoggedIn =>
      SupabaseService.isInitialized && AuthRepository.currentUser != null;

  @override
  void initState() {
    super.initState();
    _isInitialLoading = _isLoggedIn;
    _loadActivityAndPhoneSteps();
  }

  @override
  void dispose() {
    _stepSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadActivityAndPhoneSteps() async {
    final bool loggedIn = _isLoggedIn;
    if (loggedIn) {
      try {
        final ActivityTrackerSnapshot overview =
            await HealthProgressRepository.fetchActivityTrackerOverview();
        if (!mounted) return;
        setState(() {
          _workouts
            ..clear()
            ..addAll(overview.workouts);
          _weeklyBars = overview.weeklyBars;
          _completedDays = overview.completedDays;
          _streakDays = overview.streakDays;
          _weeklyTodayIndex = 6;
          _phoneSteps = overview.persistedStepsToday;
          _lastSyncedPhoneSteps = overview.persistedStepsToday;
          _isInitialLoading = false;
        });
      } catch (_) {
        if (mounted) setState(() => _isInitialLoading = false);
      }
    }

    await _initPhoneStepListener();
  }

  Future<void> _initPhoneStepListener() async {
    PhoneStepStatus status = await PhoneStepTrackerService.getStatus();
    if (status.available && !status.permissionGranted) {
      status = await PhoneStepTrackerService.requestPermissionAndSync();
    }
    if (!mounted) return;

    setState(() {
      _stepStatus = status;
      if (status.todaySteps > _phoneSteps) {
        _phoneSteps = status.todaySteps;
      }
    });

    if (status.available && status.permissionGranted) {
      _subscribeStepStream();
      if (status.todaySteps > _lastSyncedPhoneSteps && _isLoggedIn) {
        _lastSyncedPhoneSteps = status.todaySteps;
        await HealthProgressRepository.syncPhoneStepsToSummary(
          status.todaySteps,
        );
      }
    }
  }

  void _subscribeStepStream() {
    if (_stepSubscription != null) return;
    _stepSubscription = PhoneStepTrackerService.liveStepsStream().listen((
      int liveTodaySteps,
    ) {
      if (!mounted) return;
      if (liveTodaySteps != _phoneSteps) {
        setState(() => _phoneSteps = math.max(_phoneSteps, liveTodaySteps));
      }
      if (_isLoggedIn && (liveTodaySteps - _lastSyncedPhoneSteps) >= 20) {
        _lastSyncedPhoneSteps = liveTodaySteps;
        HealthProgressRepository.syncPhoneStepsToSummary(liveTodaySteps);
      }
    });
  }

  Future<void> _syncFromPhone({bool interactive = true}) async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);
    try {
      final PhoneStepStatus status =
          await PhoneStepTrackerService.requestPermissionAndSync();
      if (!mounted) return;

      setState(() {
        _stepStatus = status;
        if (status.todaySteps > _phoneSteps) {
          _phoneSteps = status.todaySteps;
        }
      });

      if (status.available && status.permissionGranted) {
        _subscribeStepStream();
        if (_isLoggedIn) {
          _lastSyncedPhoneSteps = _phoneSteps;
          await HealthProgressRepository.syncPhoneStepsToSummary(_phoneSteps);
        }
        if (interactive && mounted) {
          _toast(
            context.tr(
              'Synced ${formatNumber(_phoneSteps)} steps from phone sensor',
              'تمت مزامنة ${formatNumber(_phoneSteps)} خطوة من مستشعر الهاتف',
            ),
          );
        }
      } else if (interactive && mounted) {
        _toast(
          !status.available
              ? context.tr(
                  'Phone step sensor unavailable on this device/emulator',
                  'مستشعر الخطوات غير متاح على هذا الجهاز أو المحاكي',
                )
              : context.tr(
                  'Please allow Physical Activity permission in Settings',
                  'يرجى السماح بصلاحية النشاط البدني لقراءة الخطوات',
                ),
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  int get _workoutBurned =>
      _workouts.fold<int>(0, (int sum, WorkoutEntry w) => sum + w.kcal);

  int get _workoutMinutes =>
      _workouts.fold<int>(0, (int sum, WorkoutEntry w) => sum + w.minutes);

  int get _workoutSteps =>
      _workouts.fold<int>(0, (int sum, WorkoutEntry w) => sum + w.steps);

  int get _extraPhoneSteps => math.max(0, _phoneSteps - _workoutSteps);

  int get _burned => _workoutBurned + (_extraPhoneSteps * 0.04).round();

  int get _activeMinutes => _workoutMinutes + (_extraPhoneSteps ~/ 100);

  int get _steps =>
      _isLoggedIn ? math.max(_phoneSteps, _workoutSteps) : mockBaseSteps;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String screenTitle = widget.title == 'Activity Tracker'
        ? context.tr('Activity Tracker', 'متتبع النشاط البدني')
        : widget.title;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: screenTitle,
        showBackButton: true,
        onBackPressed: widget.onBack ?? () => Navigator.of(context).maybePop(),
        actions: <Widget>[
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: colors.onSurface),
            color: colors.surface,
            onSelected: (String v) {
              if (v == 'sync') {
                _syncFromPhone();
              }
            },
            itemBuilder: (BuildContext ctx) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'sync',
                child: Text(ctx.tr('Sync phone steps', 'مزامنة خطوات الهاتف')),
              ),
            ],
          ),
          IconButton(
            tooltip: context.tr('Profile', 'حسابي'),
            onPressed: widget.onProfileTap,
            icon: Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_outline_rounded,
                size: 19,
                color: AppColors.onPrimary,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _isInitialLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenMargin,
                  AppSpacing.space12,
                  AppSpacing.screenMargin,
                  AppSpacing.space24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _syncBanner(),
                    const SizedBox(height: AppSpacing.space16),
                    BurnSummaryCard(
                      burned: _burned,
                      goal: mockBurnGoal,
                      activeMinutes: _activeMinutes,
                      steps: _steps,
                    ),
                    const SizedBox(height: AppSpacing.space20),
                    QuickActivityLog(
                      onPresetTap: (ActivityPreset p) => _openSheet(preset: p),
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    WeeklyRhythmCard(
                      bars: _weeklyBars,
                      todayIndex: _weeklyTodayIndex,
                      completedDays: _completedDays,
                      streakDays: _streakDays,
                    ),
                    const SizedBox(height: AppSpacing.space20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          context.tr(
                            "Today's Completed Workouts",
                            'التمارين المكتملة اليوم',
                          ),
                          style: AppTextStyles.titleMedium.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                        Text(
                          context.tr(
                            '${_workouts.length} ${_workouts.length == 1 ? 'item' : 'items'}',
                            '${_workouts.length} تمرين',
                          ),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    if (_workouts.isEmpty)
                      SehatiCard(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.space24,
                        ),
                        child: Center(
                          child: Text(
                            context.tr(
                              'No workouts logged yet today',
                              'لم يتم تسجيل تمارين اليوم بعد',
                            ),
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _workouts.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.space12),
                        itemBuilder: (BuildContext context, int index) {
                          final WorkoutEntry workout = _workouts[index];
                          return Dismissible(
                            key: ValueKey<String>(workout.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(
                                right: AppSpacing.space20,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.errorContainer,
                                borderRadius: AppRadius.cardBorderRadius,
                              ),
                              child: const Icon(
                                Icons.delete_outline,
                                color: AppColors.error,
                              ),
                            ),
                            onDismissed: (_) => _removeWorkout(workout),
                            child: WorkoutTile(entry: workout),
                          );
                        },
                      ),
                    const SizedBox(height: AppSpacing.space16),
                    CustomButton(
                      text: context.tr(
                        'Log Custom Workout',
                        'تسجيل تمرين مخصص',
                      ),
                      leadingIcon: const Icon(Icons.add_circle_outline),
                      onPressed: () => _openSheet(),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _syncBanner() {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool active = _stepStatus.available && _stepStatus.permissionGranted;
    final bool needsPerm =
        _stepStatus.available && !_stepStatus.permissionGranted;

    final String label = active
        ? context.tr(
            'Phone Step Sensor Active • ${formatNumber(_phoneSteps)} steps today',
            'مستشعر خطوات التليفون نشط • ${formatNumber(_phoneSteps)} خطوة اليوم',
          )
        : needsPerm
            ? context.tr(
                'Tap to enable automatic phone step tracking',
                'اضغط لتفعيل قراءة خطوات التليفون تلقائياً',
              )
            : context.tr(
                'Auto steps active on Android devices with step sensor',
                'القراءة التلقائية للخطوات تعمل على الهواتف المزودة بحساس الحركة',
              );

    return Material(
      color: colors.tertiaryContainer,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        onTap: _isSyncing ? null : () => _syncFromPhone(interactive: true),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space12,
            vertical: AppSpacing.space8,
          ),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 28,
                height: 28,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.primaryContainer
                            : colors.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.directions_walk_rounded,
                        size: 16,
                        color: active
                            ? AppColors.primaryDark
                            : colors.onSurfaceVariant,
                      ),
                    ),
                    Positioned(
                      top: -1,
                      right: -1,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.primary
                              : (needsPerm
                                  ? Colors.orange
                                  : colors.outline),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              if (_isSyncing)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.sync_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      context.tr('Sync', 'مزامنة'),
                      style: AppTextStyles.labelChip.copyWith(
                        color: AppColors.primary,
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

  Future<void> _openSheet({ActivityPreset? preset}) async {
    final WorkoutEntry? entry = await showModalBottomSheet<WorkoutEntry>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LogWorkoutSheet(preset: preset),
    );
    if (entry == null || !mounted) return;

    WorkoutEntry saved = entry;
    if (_isLoggedIn) {
      try {
        saved = await HealthProgressRepository.logWorkout(
          title: entry.title,
          presetType: preset?.id ?? 'custom',
          durationMinutes: entry.minutes,
          caloriesBurned: entry.kcal,
          steps: entry.steps,
          effortLevel: preset?.effort ?? 'Moderate exertion',
        );
      } catch (error) {
        if (!mounted) return;
        _toast(AuthRepository.friendlyErrorMessage(error), isError: true);
        return;
      }
    }

    if (!mounted) return;
    setState(() {
      _workouts.insert(0, saved);
    });
    _toast(
      context.tr(
        '${saved.title} logged • ${saved.kcal} kcal',
        'تم تسجيل ${saved.title} • ${saved.kcal} سعرة',
      ),
    );
  }

  Future<void> _removeWorkout(WorkoutEntry w) async {
    final int index = _workouts.indexWhere((WorkoutEntry e) => e.id == w.id);
    if (index < 0) return;
    setState(() {
      _workouts.removeAt(index);
    });
    if (_isLoggedIn) {
      await HealthProgressRepository.deleteWorkout(
        w.id,
        phoneSteps: _phoneSteps,
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.textPrimary,
          content: Text(
            context.tr('${w.title} removed', 'تم حذف ${w.title}'),
          ),
          action: SnackBarAction(
            label: context.tr('Undo', 'تراجع'),
            textColor: AppColors.primaryContainer,
            onPressed: () async {
              if (!mounted) return;
              WorkoutEntry restored = w;
              if (_isLoggedIn) {
                restored = await HealthProgressRepository.logWorkout(
                  title: w.title,
                  presetType: 'custom',
                  durationMinutes: w.minutes,
                  caloriesBurned: w.kcal,
                  steps: w.steps,
                );
              }
              if (!mounted) return;
              setState(() {
                _workouts.insert(
                  index.clamp(0, _workouts.length).toInt(),
                  restored,
                );
              });
            },
          ),
        ),
      );
  }

  void _toast(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? AppColors.error : AppColors.primary,
          content: Text(msg),
        ),
      );
  }
}
