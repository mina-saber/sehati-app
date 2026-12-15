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
  int _activeMinutes = mockBaseActiveMinutes;
  int _steps = mockBaseSteps;
  String _syncLabel = '12m ago';
  late bool _isInitialLoading;

  @override
  void initState() {
    super.initState();
    _isInitialLoading =
        SupabaseService.isInitialized && AuthRepository.currentUser != null;
    _loadLiveWorkouts();
  }

  Future<void> _loadLiveWorkouts() async {
    if (!SupabaseService.isInitialized || AuthRepository.currentUser == null) {
      if (_isInitialLoading && mounted) {
        setState(() => _isInitialLoading = false);
      }
      return;
    }
    try {
      final List<WorkoutEntry> loaded =
          await HealthProgressRepository.fetchTodayWorkouts();
      if (!mounted) return;
      setState(() {
        _workouts
          ..clear()
          ..addAll(loaded);
        _activeMinutes = loaded.fold<int>(0, (int sum, WorkoutEntry w) => sum + w.minutes);
        _steps = loaded.fold<int>(0, (int sum, WorkoutEntry w) => sum + w.steps);
        _syncLabel = 'Live Sync';
        _isInitialLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isInitialLoading = false);
    }
  }

  int get _burned => _workouts.fold<int>(0, (int sum, WorkoutEntry w) => sum + w.kcal);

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
                setState(() => _syncLabel = context.tr('just now', 'الآن'));
                _toast(
                  context.tr(
                    'Synced with Apple Health & Google Connect',
                    'تمت المزامنة مع Apple Health وGoogle Connect',
                  ),
                );
              } else if (v == 'reset') {
                setState(() {
                  _workouts
                    ..clear()
                    ..addAll(mockTodayWorkouts);
                  _activeMinutes = mockBaseActiveMinutes;
                  _steps = mockBaseSteps;
                });
                _toast(
                  context.tr(
                    'Today reset to defaults',
                    'تمت إعادة ضبط تمارين اليوم',
                  ),
                );
              }
            },
            itemBuilder: (BuildContext ctx) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'sync',
                child: Text(ctx.tr('Sync now', 'مزامنة الآن')),
              ),
              PopupMenuItem<String>(
                value: 'reset',
                child: Text(ctx.tr('Reset today', 'إعادة ضبط اليوم')),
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
              QuickActivityLog(onPresetTap: (ActivityPreset p) => _openSheet(preset: p)),
              const SizedBox(height: AppSpacing.space16),
              const WeeklyRhythmCard(),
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
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.space24),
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
                        padding: const EdgeInsets.only(right: AppSpacing.space20),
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
                text: context.tr('Log Custom Workout', 'تسجيل تمرين مخصص'),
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
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space12,
        vertical: AppSpacing.space8,
      ),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.sm),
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
                  decoration: const BoxDecoration(
                    color: AppColors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.health_and_safety_outlined,
                    size: 16,
                    color: AppColors.primaryDark,
                  ),
                ),
                Positioned(
                  top: -1,
                  right: -1,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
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
              context.tr(
                'Apple Health & Google Connect synced',
                'متزامن مع Apple Health وGoogle Connect',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.onSurface,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.space8),
          Text(
            _syncLabel == 'Live Sync'
                ? context.tr('Live Sync', 'مزامنة مباشرة')
                : _syncLabel,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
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
    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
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
        _toast(AuthRepository.friendlyErrorMessage(error));
        return;
      }
    }

    if (!mounted) return;
    setState(() {
      _workouts.insert(0, saved);
      _activeMinutes += saved.minutes;
      _steps += saved.steps;
    });
    _toast('${saved.title} logged • ${saved.kcal} kcal');
  }

  Future<void> _removeWorkout(WorkoutEntry w) async {
    final int index = _workouts.indexWhere((WorkoutEntry e) => e.id == w.id);
    if (index < 0) return;
    setState(() {
      _workouts.removeAt(index);
      _activeMinutes = (_activeMinutes - w.minutes).clamp(0, 100000).toInt();
      _steps = (_steps - w.steps).clamp(0, 1000000).toInt();
    });
    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
      await HealthProgressRepository.deleteWorkout(w.id);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.textPrimary,
          content: Text('${w.title} removed'),
          action: SnackBarAction(
            label: 'Undo',
            textColor: AppColors.primaryContainer,
            onPressed: () async {
              if (!mounted) return;
              WorkoutEntry restored = w;
              if (SupabaseService.isInitialized &&
                  AuthRepository.currentUser != null) {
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
                _activeMinutes += restored.minutes;
                _steps += restored.steps;
              });
            },
          ),
        ),
      );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          content: Text(msg),
        ),
      );
  }
}
