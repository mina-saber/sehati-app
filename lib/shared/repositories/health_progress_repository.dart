import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_service.dart';
import '../../features/health_tracking/data/health_tracking_mock_data.dart';
import '../../features/nutrition_planner/data/nutrition_planner_mock_data.dart';
import '../../features/nutrition_planner/data/nutrition_planner_models.dart';
import '../../features/progress_tracking/data/progress_mock_data.dart';
import '../../features/progress_tracking/services/on_device_weight_predictor.dart';
import 'daily_sync_notifier.dart';
import 'daily_tracking_repository.dart';

/// Weight history snapshot loaded from `user_profiles`, `user_goals`, and `weight_records`.
class WeightHistorySnapshot {
  const WeightHistorySnapshot({
    required this.startingWeightKg,
    required this.goalWeightKg,
    required this.currentWeightKg,
    required this.entries,
  });

  final double startingWeightKg;
  final double goalWeightKg;
  final double currentWeightKg;
  final List<WeightLogEntry> entries;
}

/// Live progress trajectory snapshot for Screen 18.
class ProgressOverviewSnapshot {
  const ProgressOverviewSnapshot({
    required this.summary,
    required this.weightPoints,
  });

  final WeightSummary summary;
  final List<double> weightPoints;
}

/// Live activity & weekly rhythm snapshot for Screen 19.
class ActivityTrackerSnapshot {
  const ActivityTrackerSnapshot({
    required this.workouts,
    required this.persistedStepsToday,
    required this.weeklyBars,
    required this.completedDays,
    required this.streakDays,
  });

  final List<WorkoutEntry> workouts;
  final int persistedStepsToday;
  final List<WeeklyBar> weeklyBars;
  final int completedDays;
  final int streakDays;
}

/// Repository powering Screen 17 (Weight Tracker), Screen 19 (Activity Tracker),
/// Screen 14 (Nutrition Details), and Screen 18 (Progress & Prediction).
abstract final class HealthProgressRepository {
  /// Loads the user's weight entries and baseline/goal metrics.
  static Future<WeightHistorySnapshot> fetchWeightHistory() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return WeightHistorySnapshot(
        startingWeightKg: 64.5,
        goalWeightKg: 58.0,
        currentWeightKg: 61.2,
        entries: List<WeightLogEntry>.of(
          HealthTrackingMockData.initialWeightEntries,
        ),
      );
    }

    try {
      final List<dynamic> fetched = await Future.wait<dynamic>(<Future<dynamic>>[
        client
            .from('user_profiles')
            .select('baseline_weight_kg, current_weight_kg')
            .eq('id', user.id)
            .maybeSingle(),
        client
            .from('user_goals')
            .select('target_weight_kg')
            .eq('user_id', user.id)
            .eq('is_active', true)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle(),
        client
            .from('weight_records')
            .select('id, weight_kg, recorded_date, context_tags, note, is_baseline')
            .eq('user_id', user.id)
            .order('recorded_date', ascending: false)
            .order('created_at', ascending: false)
            .limit(40),
      ]);

      final Map<String, dynamic>? profileRow =
          fetched[0] as Map<String, dynamic>?;
      final Map<String, dynamic>? goalRow = fetched[1] as Map<String, dynamic>?;
      final List<dynamic> rows = fetched[2] as List<dynamic>;

      final double currentWeight =
          _asDouble(profileRow?['current_weight_kg']) ?? 65.0;
      final double startingWeight =
          _asDouble(profileRow?['baseline_weight_kg']) ?? currentWeight;
      final double goalWeight =
          _asDouble(goalRow?['target_weight_kg']) ?? currentWeight;

      final List<Map<String, dynamic>> rawList =
          rows.whereType<Map<String, dynamic>>().toList();
      final List<WeightLogEntry> entries = <WeightLogEntry>[];

      for (int i = 0; i < rawList.length; i++) {
        final Map<String, dynamic> row = rawList[i];
        final double w = _asDouble(row['weight_kg']) ?? currentWeight;
        final double? olderWeight = i + 1 < rawList.length
            ? _asDouble(rawList[i + 1]['weight_kg'])
            : null;
        final String? changeLabel;
        if (olderWeight == null) {
          changeLabel = null;
        } else {
          final double diff = w - olderWeight;
          changeLabel = diff == 0
              ? '0.0 kg'
              : '${diff > 0 ? '+' : ''}${diff.toStringAsFixed(1)} kg';
        }

        final List<String> tags = (row['context_tags'] as List<dynamic>?)
                ?.map((dynamic e) => e.toString())
                .toList() ??
            const <String>[];
        final String note = (row['note'] as String?)?.trim() ?? '';
        final String contextText = <String>[
          ...tags,
          if (note.isNotEmpty) note,
        ].join(', ');

        final DateTime parsedDate =
            DateTime.tryParse((row['recorded_date'] as String?) ?? '') ??
                DateTime.now();

        entries.add(
          WeightLogEntry(
            id: row['id'].toString(),
            weight: w,
            date: parsedDate,
            context: contextText.isEmpty ? 'Check-in' : contextText,
            changeLabel: changeLabel,
            isBaseline: (row['is_baseline'] as bool?) ?? false,
          ),
        );
      }

      return WeightHistorySnapshot(
        startingWeightKg: startingWeight,
        goalWeightKg: goalWeight,
        currentWeightKg:
            entries.isNotEmpty ? entries.first.weight : currentWeight,
        entries: entries,
      );
    } catch (error) {
      debugPrint('Failed to load weight history: $error');
      return WeightHistorySnapshot(
        startingWeightKg: 64.5,
        goalWeightKg: 58.0,
        currentWeightKg: 61.2,
        entries: List<WeightLogEntry>.of(
          HealthTrackingMockData.initialWeightEntries,
        ),
      );
    }
  }

  /// Inserts a new weigh-in into `public.weight_records` and updates
  /// `user_profiles.current_weight_kg`.
  static Future<WeightLogEntry> logWeight({
    required double weightKg,
    required DateTime date,
    List<String> contextTags = const <String>[],
    String? note,
    String? changeLabel,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    final double roundedWeight = double.parse(weightKg.toStringAsFixed(1));
    final String cleanNote = note?.trim() ?? '';
    final String contextText = <String>[
      ...contextTags,
      if (cleanNote.isNotEmpty) cleanNote,
    ].join(', ');

    if (client == null || user == null) {
      return WeightLogEntry(
        id: '${date.millisecondsSinceEpoch}',
        weight: roundedWeight,
        date: date,
        context: contextText.isEmpty ? 'No context added' : contextText,
        changeLabel: changeLabel,
      );
    }

    final Map<String, dynamic> inserted = await client
        .from('weight_records')
        .insert(<String, dynamic>{
          'user_id': user.id,
          'weight_kg': roundedWeight,
          'recorded_date': DailyTrackingRepository.isoDate(date),
          'context_tags': contextTags,
          if (cleanNote.isNotEmpty) 'note': cleanNote,
          'is_baseline': false,
        })
        .select('id')
        .single();

    await client
        .from('user_profiles')
        .update(<String, dynamic>{'current_weight_kg': roundedWeight})
        .eq('id', user.id);

    DailySyncNotifier.instance.notifyWeightChanged();

    return WeightLogEntry(
      id: inserted['id'].toString(),
      weight: roundedWeight,
      date: date,
      context: contextText.isEmpty ? 'Check-in' : contextText,
      changeLabel: changeLabel,
    );
  }

  /// Deletes a non-baseline weight record from `public.weight_records`.
  static Future<void> deleteWeightEntry(String entryId) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final int? dbId = int.tryParse(entryId);
    if (client == null || dbId == null) return;

    await client.from('weight_records').delete().eq('id', dbId);
    DailySyncNotifier.instance.notifyWeightChanged();
  }

  /// Loads today's workouts from `public.physical_activity_logs`.
  static Future<List<WorkoutEntry>> fetchTodayWorkouts() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return List<WorkoutEntry>.of(mockTodayWorkouts);
    }

    try {
      final String todayIso = DailyTrackingRepository.isoDate(DateTime.now());
      final List<dynamic> rows = await client
          .from('physical_activity_logs')
          .select()
          .eq('user_id', user.id)
          .eq('activity_date', todayIso)
          .order('logged_at', ascending: false);

      return rows
          .whereType<Map<String, dynamic>>()
          .map(_mapWorkoutEntry)
          .toList(growable: true);
    } catch (error) {
      debugPrint('Failed to load workouts: $error');
      return List<WorkoutEntry>.of(mockTodayWorkouts);
    }
  }

  /// Inserts a workout into `public.physical_activity_logs` and updates
  /// `daily_nutrition_summaries` (`burned_calories`, `active_minutes`, `steps`).
  static Future<WorkoutEntry> logWorkout({
    required String title,
    required String presetType,
    required int durationMinutes,
    required int caloriesBurned,
    int steps = 0,
    String effortLevel = 'Moderate exertion',
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    final DateTime now = DateTime.now();
    final String timeStr = _formatTime(now);
    final String detail =
        '$durationMinutes mins • ${steps > 0 ? "$steps steps • " : "$effortLevel • "}$timeStr';

    if (client == null || user == null) {
      return WorkoutEntry(
        id: '${now.microsecondsSinceEpoch}',
        title: title,
        detail: detail,
        kcal: caloriesBurned,
        minutes: durationMinutes,
        steps: steps,
        icon: _iconForPreset(presetType),
      );
    }

    final String todayIso = DailyTrackingRepository.isoDate(now);
    final Map<String, dynamic> inserted = await client
        .from('physical_activity_logs')
        .insert(<String, dynamic>{
          'user_id': user.id,
          'activity_date': todayIso,
          'title': title.trim(),
          'preset_type': presetType,
          'duration_minutes': durationMinutes,
          'calories_burned': caloriesBurned,
          'steps': steps,
          'effort_level': effortLevel,
        })
        .select('id')
        .single();

    await _recomputeTodayActivitySummary(client, user.id, todayIso);
    DailySyncNotifier.instance.notifyActivityChanged();

    return WorkoutEntry(
      id: inserted['id'].toString(),
      title: title.trim(),
      detail: detail,
      kcal: caloriesBurned,
      minutes: durationMinutes,
      steps: steps,
      icon: _iconForPreset(presetType),
    );
  }

  /// Deletes a workout log from `public.physical_activity_logs` and updates today's summary.
  static Future<void> deleteWorkout(String id, {int phoneSteps = 0}) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    final int? dbId = int.tryParse(id);
    if (client == null || user == null || dbId == null) return;

    await client.from('physical_activity_logs').delete().eq('id', dbId);
    final String todayIso = DailyTrackingRepository.isoDate(DateTime.now());
    await _recomputeTodayActivitySummary(
      client,
      user.id,
      todayIso,
      phoneStepsOverride: phoneSteps,
    );
    DailySyncNotifier.instance.notifyActivityChanged();
  }

  /// Syncs live pedometer steps from the device into today's
  /// `daily_nutrition_summaries` row without double-counting logged walks/runs.
  static Future<void> syncPhoneStepsToSummary(int phoneSteps) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null || phoneSteps < 0) return;

    final String todayIso = DailyTrackingRepository.isoDate(DateTime.now());
    await _recomputeTodayActivitySummary(
      client,
      user.id,
      todayIso,
      phoneStepsOverride: phoneSteps,
    );
    DailySyncNotifier.instance.notifyActivityChanged();
  }

  /// Fetches live today workouts + real 7-day activity rhythm for Screen 19.
  static Future<ActivityTrackerSnapshot> fetchActivityTrackerOverview() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return ActivityTrackerSnapshot(
        workouts: List<WorkoutEntry>.of(mockTodayWorkouts),
        persistedStepsToday: mockBaseSteps,
        weeklyBars: mockWeeklyRhythm,
        completedDays: 5,
        streakDays: 4,
      );
    }

    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime start = today.subtract(const Duration(days: 6));
    final String startIso = DailyTrackingRepository.isoDate(start);
    final String todayIso = DailyTrackingRepository.isoDate(today);

    try {
      final List<dynamic> fetched = await Future.wait<dynamic>(<Future<dynamic>>[
        fetchTodayWorkouts(),
        client
            .from('daily_nutrition_summaries')
            .select('summary_date, burned_calories, steps')
            .eq('user_id', user.id)
            .gte('summary_date', startIso)
            .order('summary_date', ascending: true),
      ]);

      final List<WorkoutEntry> workouts = fetched[0] as List<WorkoutEntry>;
      final List<dynamic> summaryRows = fetched[1] as List<dynamic>;

      final Map<String, ({int burned, int steps})> byDate =
          <String, ({int burned, int steps})>{};
      for (final dynamic raw in summaryRows) {
        if (raw is Map<String, dynamic>) {
          final String? d = raw['summary_date'] as String?;
          if (d != null) {
            byDate[d] = (
              burned: _asInt(raw['burned_calories']) ?? 0,
              steps: _asInt(raw['steps']) ?? 0,
            );
          }
        }
      }

      const List<String> shortDays = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];
      int completedDays = 0;
      final List<bool> dayCompleted = <bool>[];
      final List<WeeklyBar> bars = List<WeeklyBar>.generate(7, (int i) {
        final DateTime d = start.add(Duration(days: i));
        final String iso = DailyTrackingRepository.isoDate(d);
        final data = byDate[iso];
        final int burned = data?.burned ?? 0;
        final int steps = data?.steps ?? 0;
        final double burnFrac = burned / mockBurnGoal;
        final double stepFrac = steps / mockStepsGoal;
        final double frac = math.max(burnFrac, stepFrac).clamp(0.08, 1.0);
        final bool isDone = burned >= 200 || steps >= 4000;
        if (isDone) completedDays++;
        dayCompleted.add(isDone);
        return WeeklyBar(shortDays[d.weekday - 1], burned == 0 && steps == 0 ? 0.08 : frac);
      });

      int streak = 0;
      for (int i = dayCompleted.length - 1; i >= 0; i--) {
        if (dayCompleted[i]) {
          streak++;
        } else if (i < dayCompleted.length - 1) {
          break;
        }
      }

      return ActivityTrackerSnapshot(
        workouts: workouts,
        persistedStepsToday: byDate[todayIso]?.steps ?? 0,
        weeklyBars: bars,
        completedDays: completedDays,
        streakDays: streak,
      );
    } catch (error) {
      debugPrint('Failed to fetch activity overview: $error');
      return ActivityTrackerSnapshot(
        workouts: List<WorkoutEntry>.of(mockTodayWorkouts),
        persistedStepsToday: 0,
        weeklyBars: mockWeeklyRhythm,
        completedDays: 0,
        streakDays: 0,
      );
    }
  }

  /// Loads today's live Nutrition Details summary for Screen 14.
  static Future<List<NutritionDaySummary>> fetchNutritionSummaries() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return List<NutritionDaySummary>.of(NutritionPlannerMockData.daySummaries);
    }

    try {
      final days = await DailyTrackingRepository.fetchFoodDiaryDays();
      final List<NutritionDaySummary> summaries = <NutritionDaySummary>[];
      for (int i = 0; i < days.length; i++) {
        final d = days[i];
        final int proteinG = d.consumedProtein.round();
        final int carbsG = d.consumedCarbs.round();
        final int fatG = d.consumedFat.round();
        final int remainingCals = (d.calorieBudget - d.consumedCalories).clamp(0, d.calorieBudget);
        final String pace = d.consumedCalories == 0
            ? 'Ready to Log'
            : (d.consumedCalories <= d.calorieBudget ? 'On Pace' : 'Over Target');

        summaries.add(
          NutritionDaySummary(
            id: d.id,
            dateLabel: '${d.dayLabel}, ${d.dateBadge} • ${d.weekdayLabel}',
            shortPickerLabel: '${d.dayLabel} (${d.dateBadge})',
            consumedCalories: d.consumedCalories,
            targetCalories: d.calorieBudget,
            paceStatus: pace,
            macros: <MacroDetail>[
              MacroDetail(
                id: 'protein',
                name: 'Protein',
                currentGrams: proteinG,
                targetGrams: d.proteinGoal,
                helperText: 'Supports lean muscle preservation',
                topSources: d.entries
                    .take(3)
                    .map((e) => '${e.name} (${e.proteinGrams.round()}g)')
                    .toList(),
              ),
              MacroDetail(
                id: 'carbs',
                name: 'Carbohydrates',
                currentGrams: carbsG,
                targetGrams: d.carbsGoal,
                helperText: 'Primary daily training & brain fuel',
                topSources: d.entries
                    .take(3)
                    .map((e) => '${e.name} (${e.carbsGrams.round()}g)')
                    .toList(),
              ),
              MacroDetail(
                id: 'fats',
                name: 'Healthy Fats',
                currentGrams: fatG,
                targetGrams: d.fatGoal,
                helperText: 'Hormone & micronutrient absorption',
                topSources: d.entries
                    .take(3)
                    .map((e) => '${e.name} (${e.fatGrams.round()}g)')
                    .toList(),
              ),
            ],
            bioInsightTitle: 'Daily Energy Balance',
            bioInsightBadge: 'Live Sync',
            bioInsightMessage: d.consumedCalories == 0
                ? 'Start logging meals to receive real-time macro guidance tailored to your ${d.calorieBudget} kcal target.'
                : 'You have $remainingCals kcal remaining today. Focus remaining meals on lean protein (${(d.proteinGoal - proteinG).clamp(0, d.proteinGoal)}g left).',
            micronutrients: NutritionPlannerMockData.daySummaries.first.micronutrients,
            waterLiters: d.hydrationMl / 1000.0,
            waterTargetLiters: d.hydrationGoalMl / 1000.0,
            recommendedDinner:
                NutritionPlannerMockData.daySummaries.first.recommendedDinner,
          ),
        );
      }
      return summaries;
    } catch (error) {
      debugPrint('Failed to load nutrition details: $error');
      return List<NutritionDaySummary>.of(NutritionPlannerMockData.daySummaries);
    }
  }

  /// Fetches the last 7 days of nutrition & hydration summaries for Screen 14's
  /// Weekly Trend chart from `daily_nutrition_summaries` + `user_goals`.
  static Future<List<WeeklyNutritionDayPoint>>
      fetchWeeklyNutritionTrend() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return NutritionPlannerMockData.weeklyTrendPoints;
    }

    try {
      final DateTime now = DateTime.now();
      final DateTime start = DateTime(now.year, now.month, now.day)
          .subtract(const Duration(days: 6));
      final String startIso = DailyTrackingRepository.isoDate(start);

      final List<dynamic> fetched = await Future.wait<dynamic>(<Future<dynamic>>[
        client
            .from('user_goals')
            .select('daily_calorie_target')
            .eq('user_id', user.id)
            .eq('is_active', true)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle(),
        client
            .from('food_logs')
            .select('logged_date, calories, protein_g, carbs_g, fat_g')
            .eq('user_id', user.id)
            .gte('logged_date', startIso),
        client
            .from('daily_nutrition_summaries')
            .select('summary_date, water_ml')
            .eq('user_id', user.id)
            .gte('summary_date', startIso),
      ]);

      final Map<String, dynamic>? goalRow =
          fetched[0] as Map<String, dynamic>?;
      final List<dynamic> foodRows = fetched[1] as List<dynamic>;
      final List<dynamic> summaryRows = fetched[2] as List<dynamic>;
      final int defaultTarget =
          _asInt(goalRow?['daily_calorie_target']) ?? 1850;

      final Map<String, int> waterByDate = <String, int>{};
      for (final dynamic raw in summaryRows) {
        if (raw is Map<String, dynamic>) {
          final String? d = raw['summary_date'] as String?;
          if (d != null) waterByDate[d] = _asInt(raw['water_ml']) ?? 0;
        }
      }

      final Map<String, ({int cal, double p, double c, double f})> foodByDate =
          <String, ({int cal, double p, double c, double f})>{};
      for (final dynamic raw in foodRows) {
        if (raw is Map<String, dynamic>) {
          final String? d = raw['logged_date'] as String?;
          if (d == null) continue;
          final prev = foodByDate[d] ?? (cal: 0, p: 0.0, c: 0.0, f: 0.0);
          foodByDate[d] = (
            cal: prev.cal + (_asInt(raw['calories']) ?? 0),
            p: prev.p + (_asDouble(raw['protein_g']) ?? 0),
            c: prev.c + (_asDouble(raw['carbs_g']) ?? 0),
            f: prev.f + (_asDouble(raw['fat_g']) ?? 0),
          );
        }
      }

      const List<String> weekdayShort = <String>[
        'Mon',
        'Tue',
        'Wed',
        'Thu',
        'Fri',
        'Sat',
        'Sun',
      ];

      return List<WeeklyNutritionDayPoint>.generate(7, (int i) {
        final DateTime day = start.add(Duration(days: i));
        final String iso = DailyTrackingRepository.isoDate(day);
        final agg = foodByDate[iso];
        return WeeklyNutritionDayPoint(
          dayLabel: weekdayShort[day.weekday - 1],
          calories: agg?.cal ?? 0,
          targetCalories: defaultTarget,
          proteinGrams: (agg?.p ?? 0).round(),
          carbsGrams: (agg?.c ?? 0).round(),
          fatGrams: (agg?.f ?? 0).round(),
          waterLiters: (waterByDate[iso] ?? 0) / 1000.0,
        );
      });
    } catch (error) {
      debugPrint('Failed to load weekly nutrition trend: $error');
      return NutritionPlannerMockData.weeklyTrendPoints;
    }
  }

  /// Loads weight summary & adherence together with ML prediction features in
  /// a single parallel Supabase batch (avoiding duplicate table queries).
  static Future<(ProgressOverviewSnapshot, WeightPredictionFeatures)>
      fetchProgressAndFeatures({int? overrideDeficitKcal}) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return (
        ProgressOverviewSnapshot(
          summary: mockWeightSummary,
          weightPoints: const <double>[64.5, 62.1, 61.4, 61.2],
        ),
        buildWeightPredictionFeatures(overrideDeficitKcal: overrideDeficitKcal),
      );
    }

    try {
      final String cutoffIso = DailyTrackingRepository.isoDate(
        DateTime.now().subtract(const Duration(days: 14)),
      );

      final List<dynamic> fetched = await Future.wait<dynamic>(<Future<dynamic>>[
        client
            .from('user_profiles')
            .select(
              'age, biological_sex, height_cm, activity_level, baseline_weight_kg, current_weight_kg',
            )
            .eq('id', user.id)
            .maybeSingle(),
        client
            .from('user_goals')
            .select(
              'target_weight_kg, daily_calorie_target, maintenance_tdee_kcal, calorie_deficit_kcal, protein_target_g, carbs_target_g, fats_target_g',
            )
            .eq('user_id', user.id)
            .eq('is_active', true)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle(),
        client
            .from('weight_records')
            .select('weight_kg, recorded_date')
            .eq('user_id', user.id)
            .order('recorded_date', ascending: false)
            .order('created_at', ascending: false)
            .limit(40),
        client
            .from('food_logs')
            .select('logged_date, calories, protein_g, carbs_g, fat_g')
            .eq('user_id', user.id)
            .gte('logged_date', cutoffIso),
        client
            .from('daily_nutrition_summaries')
            .select('summary_date, burned_calories, active_minutes, steps')
            .eq('user_id', user.id)
            .gte('summary_date', cutoffIso),
      ]);

      final Map<String, dynamic>? profileRow =
          fetched[0] as Map<String, dynamic>?;
      final Map<String, dynamic>? goalRow = fetched[1] as Map<String, dynamic>?;
      final List<Map<String, dynamic>> weightRows = (fetched[2] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .toList(growable: false);
      final List<Map<String, dynamic>> foodLogRows =
          (fetched[3] as List<dynamic>)
              .whereType<Map<String, dynamic>>()
              .toList(growable: false);
      final List<Map<String, dynamic>> activitySummaryRows =
          (fetched[4] as List<dynamic>)
              .whereType<Map<String, dynamic>>()
              .toList(growable: false);

      final double profileWeight =
          _asDouble(profileRow?['current_weight_kg']) ?? 65.0;
      final double currentWeight = weightRows.isNotEmpty
          ? (_asDouble(weightRows.first['weight_kg']) ?? profileWeight)
          : profileWeight;
      final double goalWeight =
          _asDouble(goalRow?['target_weight_kg']) ?? currentWeight;
      final int deficit = (_asInt(goalRow?['calorie_deficit_kcal']) ?? 400).abs();

      final List<double> chronological = weightRows.reversed
          .map((Map<String, dynamic> r) => _asDouble(r['weight_kg']))
          .whereType<double>()
          .toList(growable: false);

      final ProgressOverviewSnapshot snapshot = ProgressOverviewSnapshot(
        summary: WeightSummary(
          current: currentWeight,
          target: goalWeight,
          defaultDeficit: deficit < 150 ? 400 : deficit,
          adherencePercent: weightRows.isNotEmpty ? 92 : 100,
          baseDate: DateTime.now(),
        ),
        weightPoints: chronological.isNotEmpty
            ? chronological
            : <double>[currentWeight],
      );

      final WeightPredictionFeatures features = buildWeightPredictionFeatures(
        profileRow: profileRow,
        goalRow: goalRow,
        weightRows: weightRows.take(14).toList(growable: false),
        foodLogRows: foodLogRows,
        activitySummaryRows: activitySummaryRows,
        overrideDeficitKcal: overrideDeficitKcal,
      );

      return (snapshot, features);
    } catch (error) {
      debugPrint('Failed to load progress and features: $error');
      return (
        ProgressOverviewSnapshot(
          summary: mockWeightSummary,
          weightPoints: const <double>[64.5, 62.1, 61.4, 61.2],
        ),
        buildWeightPredictionFeatures(overrideDeficitKcal: overrideDeficitKcal),
      );
    }
  }

  /// Loads weight summary & adherence for Screen 18 (Progress & Prediction).
  static Future<ProgressOverviewSnapshot> fetchProgressOverview() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return ProgressOverviewSnapshot(
        summary: mockWeightSummary,
        weightPoints: const <double>[64.5, 62.1, 61.4, 61.2],
      );
    }

    try {
      final List<dynamic> fetched = await Future.wait<dynamic>(<Future<dynamic>>[
        fetchWeightHistory(),
        client
            .from('user_goals')
            .select('calorie_deficit_kcal')
            .eq('user_id', user.id)
            .eq('is_active', true)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle(),
      ]);

      final WeightHistorySnapshot weightData =
          fetched[0] as WeightHistorySnapshot;
      final Map<String, dynamic>? goalRow = fetched[1] as Map<String, dynamic>?;

      final int deficit = (_asInt(goalRow?['calorie_deficit_kcal']) ?? 400).abs();
      final List<double> chronological = weightData.entries.reversed
          .map((WeightLogEntry e) => e.weight)
          .toList(growable: false);

      return ProgressOverviewSnapshot(
        summary: WeightSummary(
          current: weightData.currentWeightKg,
          target: weightData.goalWeightKg,
          defaultDeficit: deficit < 150 ? 400 : deficit,
          adherencePercent: weightData.entries.isNotEmpty ? 92 : 100,
          baseDate: DateTime.now(),
        ),
        weightPoints: chronological.isNotEmpty
            ? chronological
            : <double>[weightData.currentWeightKg],
      );
    } catch (error) {
      debugPrint('Failed to load progress summary: $error');
      return ProgressOverviewSnapshot(
        summary: mockWeightSummary,
        weightPoints: const <double>[64.5, 62.1, 61.4, 61.2],
      );
    }
  }

  /// Assembles the 21 ML input features required by `weight_model.onnx` from
  /// live Supabase tables (`user_profiles`, `user_goals`, `weight_records`,
  /// `food_logs`, `daily_nutrition_summaries`).
  static Future<WeightPredictionFeatures> fetchWeightPredictionFeatures({
    int? overrideDeficitKcal,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return buildWeightPredictionFeatures(
        overrideDeficitKcal: overrideDeficitKcal,
      );
    }

    try {
      final String cutoffIso = DailyTrackingRepository.isoDate(
        DateTime.now().subtract(const Duration(days: 14)),
      );

      final List<dynamic> fetched = await Future.wait<dynamic>(<Future<dynamic>>[
        client
            .from('user_profiles')
            .select('age, biological_sex, height_cm, activity_level, current_weight_kg')
            .eq('id', user.id)
            .maybeSingle(),
        client
            .from('user_goals')
            .select(
              'target_weight_kg, daily_calorie_target, maintenance_tdee_kcal, calorie_deficit_kcal, protein_target_g, carbs_target_g, fats_target_g',
            )
            .eq('user_id', user.id)
            .eq('is_active', true)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle(),
        client
            .from('weight_records')
            .select('weight_kg, recorded_date')
            .eq('user_id', user.id)
            .order('recorded_date', ascending: false)
            .limit(14),
        client
            .from('food_logs')
            .select('logged_date, calories, protein_g, carbs_g, fat_g')
            .eq('user_id', user.id)
            .gte('logged_date', cutoffIso),
        client
            .from('daily_nutrition_summaries')
            .select('summary_date, burned_calories, active_minutes, steps')
            .eq('user_id', user.id)
            .gte('summary_date', cutoffIso),
      ]);

      final Map<String, dynamic>? profileRow =
          fetched[0] as Map<String, dynamic>?;
      final Map<String, dynamic>? goalRow = fetched[1] as Map<String, dynamic>?;
      final List<dynamic> weightRows = fetched[2] as List<dynamic>;
      final List<dynamic> foodLogRows = fetched[3] as List<dynamic>;
      final List<dynamic> activitySummaryRows = fetched[4] as List<dynamic>;

      return buildWeightPredictionFeatures(
        profileRow: profileRow,
        goalRow: goalRow,
        weightRows: weightRows.whereType<Map<String, dynamic>>().toList(),
        foodLogRows: foodLogRows.whereType<Map<String, dynamic>>().toList(),
        activitySummaryRows:
            activitySummaryRows.whereType<Map<String, dynamic>>().toList(),
        overrideDeficitKcal: overrideDeficitKcal,
      );
    } catch (error) {
      debugPrint('Failed to fetch live weight ML features: $error');
      return buildWeightPredictionFeatures(
        overrideDeficitKcal: overrideDeficitKcal,
      );
    }
  }

  /// Pure-Dart aggregator building [WeightPredictionFeatures] from raw rows.
  static WeightPredictionFeatures buildWeightPredictionFeatures({
    Map<String, dynamic>? profileRow,
    Map<String, dynamic>? goalRow,
    List<Map<String, dynamic>> weightRows = const <Map<String, dynamic>>[],
    List<Map<String, dynamic>> foodLogRows = const <Map<String, dynamic>>[],
    List<Map<String, dynamic>> activitySummaryRows =
        const <Map<String, dynamic>>[],
    int? overrideDeficitKcal,
  }) {
    final double age = (_asDouble(profileRow?['age']) ?? 28.0).clamp(16.0, 90.0);
    final String sex = WeightPredictionFeatures.normalizeBiologicalSex(
      profileRow?['biological_sex'] as String?,
    );
    final double heightCm =
        (_asDouble(profileRow?['height_cm']) ?? 170.0).clamp(130.0, 220.0);
    final String activity = WeightPredictionFeatures.normalizeActivityLevel(
      profileRow?['activity_level'] as String?,
    );

    final double currentWeightKg = _asDouble(profileRow?['current_weight_kg']) ??
        (weightRows.isNotEmpty
            ? (_asDouble(weightRows.first['weight_kg']) ?? mockWeightSummary.current)
            : mockWeightSummary.current);
    final double targetWeightKg =
        _asDouble(goalRow?['target_weight_kg']) ?? mockWeightSummary.target;

    final double bmr = (10.0 * currentWeightKg) +
        (6.25 * heightCm) -
        (5.0 * age) +
        (sex == 'male' ? 5.0 : -161.0);
    final double mult = switch (activity) {
      'sedentary' => 1.2,
      'lightly_active' => 1.375,
      'moderately_active' => 1.55,
      'active' => 1.65,
      'very_active' => 1.725,
      _ => 1.375,
    };
    final double maintenanceTdee =
        _asDouble(goalRow?['maintenance_tdee_kcal']) ?? (bmr * mult);

    final int rawDeficit =
        overrideDeficitKcal ?? _asInt(goalRow?['calorie_deficit_kcal']) ?? 400;
    final bool isLossGoal = targetWeightKg <= currentWeightKg;
    final double signedDeficit =
        isLossGoal ? rawDeficit.abs().toDouble() : -rawDeficit.abs().toDouble();

    final double dailyCalorieTarget = overrideDeficitKcal != null
        ? (maintenanceTdee - signedDeficit).clamp(1100.0, 4500.0)
        : (_asDouble(goalRow?['daily_calorie_target']) ??
            (maintenanceTdee - signedDeficit).clamp(1100.0, 4500.0));

    // Weight 7-day average & trend from descending weightRows
    final List<double> weights = <double>[];
    for (final Map<String, dynamic> row in weightRows) {
      final double? w = _asDouble(row['weight_kg']);
      if (w != null && w > 0) weights.add(w);
    }
    final List<double> recent7Weights = weights.take(7).toList();
    final double weightAvg7d = recent7Weights.isNotEmpty
        ? recent7Weights.reduce((double a, double b) => a + b) /
            recent7Weights.length
        : currentWeightKg;
    final double? weightTrend7d = recent7Weights.length >= 2
        ? (recent7Weights.first - recent7Weights.last)
        : null;

    // Group food logs by date to compute per-day averages
    final Map<String, ({double cal, double p, double c, double f})> byDay =
        <String, ({double cal, double p, double c, double f})>{};
    for (final Map<String, dynamic> row in foodLogRows) {
      final String day = (row['logged_date'] as String?) ?? 'unknown';
      final ({double cal, double p, double c, double f}) prev =
          byDay[day] ?? (cal: 0.0, p: 0.0, c: 0.0, f: 0.0);
      byDay[day] = (
        cal: prev.cal + (_asDouble(row['calories']) ?? 0.0),
        p: prev.p + (_asDouble(row['protein_g']) ?? 0.0),
        c: prev.c + (_asDouble(row['carbs_g']) ?? 0.0),
        f: prev.f + (_asDouble(row['fat_g']) ?? 0.0),
      );
    }

    final int loggedDays = byDay.length;
    final double avgDailyCalories;
    final double avgProteinG;
    final double avgCarbsG;
    final double avgFatG;
    if (loggedDays > 0) {
      avgDailyCalories = byDay.values.fold<double>(
            0.0,
            (double s, ({double cal, double p, double c, double f}) v) =>
                s + v.cal,
          ) /
          loggedDays;
      avgProteinG = byDay.values.fold<double>(
            0.0,
            (double s, ({double cal, double p, double c, double f}) v) =>
                s + v.p,
          ) /
          loggedDays;
      avgCarbsG = byDay.values.fold<double>(
            0.0,
            (double s, ({double cal, double p, double c, double f}) v) =>
                s + v.c,
          ) /
          loggedDays;
      avgFatG = byDay.values.fold<double>(
            0.0,
            (double s, ({double cal, double p, double c, double f}) v) =>
                s + v.f,
          ) /
          loggedDays;
    } else {
      avgDailyCalories = dailyCalorieTarget;
      avgProteinG = _asDouble(goalRow?['protein_target_g']) ?? 110.0;
      avgCarbsG = _asDouble(goalRow?['carbs_target_g']) ?? 190.0;
      avgFatG = _asDouble(goalRow?['fats_target_g']) ?? 60.0;
    }

    // Activity summary averages
    double totalBurned = 0.0;
    double totalMinutes = 0.0;
    double totalSteps = 0.0;
    for (final Map<String, dynamic> row in activitySummaryRows) {
      totalBurned += _asDouble(row['burned_calories']) ?? 0.0;
      totalMinutes += _asDouble(row['active_minutes']) ?? 0.0;
      totalSteps += _asDouble(row['steps']) ?? 0.0;
    }
    final int actDays = activitySummaryRows.length;
    final double avgBurned = actDays > 0 ? totalBurned / actDays : 100.0;
    final double avgMins = actDays > 0 ? totalMinutes / actDays : 15.0;
    final double avgSteps = actDays > 0 ? totalSteps / actDays : 4500.0;

    final double actualDailyDeficit = (loggedDays > 0 && overrideDeficitKcal == null)
        ? (maintenanceTdee - avgDailyCalories + avgBurned)
        : signedDeficit;

    return WeightPredictionFeatures(
      age: age,
      biologicalSex: sex,
      heightCm: heightCm,
      activityLevel: activity,
      currentWeightKg: currentWeightKg,
      weightAvg7dKg: weightAvg7d,
      weightTrend7dKg: weightTrend7d,
      targetWeightKg: targetWeightKg,
      dailyCalorieTarget: dailyCalorieTarget,
      maintenanceTdeeKcal: maintenanceTdee,
      calorieDeficitKcal: signedDeficit,
      loggedDaysCount: loggedDays > 0 ? loggedDays.toDouble() : 7.0,
      avgDailyCalories: avgDailyCalories,
      avgProteinG: avgProteinG,
      avgCarbsG: avgCarbsG,
      avgFatG: avgFatG,
      avgBurnedCalories: avgBurned,
      avgActiveMinutes: avgMins,
      avgSteps: avgSteps,
      dailyDeficitKcal: actualDailyDeficit,
    );
  }

  static Future<void> _recomputeTodayActivitySummary(
    SupabaseClient client,
    String userId,
    String dateIso, {
    int? phoneStepsOverride,
  }) async {
    final List<dynamic> rows = await client
        .from('physical_activity_logs')
        .select('calories_burned, duration_minutes, steps')
        .eq('user_id', userId)
        .eq('activity_date', dateIso);

    int workoutBurned = 0;
    int workoutMins = 0;
    int workoutSteps = 0;
    for (final dynamic item in rows) {
      if (item is Map<String, dynamic>) {
        workoutBurned += _asInt(item['calories_burned']) ?? 0;
        workoutMins += _asInt(item['duration_minutes']) ?? 0;
        workoutSteps += _asInt(item['steps']) ?? 0;
      }
    }

    final Map<String, dynamic>? existing = await client
        .from('daily_nutrition_summaries')
        .select('id, steps')
        .eq('user_id', userId)
        .eq('summary_date', dateIso)
        .maybeSingle();

    final int persistedSteps = _asInt(existing?['steps']) ?? 0;
    final int phoneSteps = phoneStepsOverride ?? persistedSteps;
    final int extraPhoneSteps = math.max(0, phoneSteps - workoutSteps);
    final int totalSteps = math.max(phoneSteps, workoutSteps);
    final int totalBurned = workoutBurned + (extraPhoneSteps * 0.04).round();
    final int totalMins = workoutMins + (extraPhoneSteps ~/ 100);

    if (existing != null) {
      await client.from('daily_nutrition_summaries').update(<String, dynamic>{
        'burned_calories': totalBurned,
        'active_minutes': totalMins,
        'steps': totalSteps,
      }).eq('id', existing['id']);
    } else {
      await client.from('daily_nutrition_summaries').insert(<String, dynamic>{
        'user_id': userId,
        'summary_date': dateIso,
        'burned_calories': totalBurned,
        'active_minutes': totalMins,
        'steps': totalSteps,
      });
    }
  }

  static WorkoutEntry _mapWorkoutEntry(Map<String, dynamic> row) {
    final String preset = (row['preset_type'] as String?) ?? 'custom';
    final int mins = _asInt(row['duration_minutes']) ?? 20;
    final int kcal = _asInt(row['calories_burned']) ?? 0;
    final int steps = _asInt(row['steps']) ?? 0;
    final String effort =
        (row['effort_level'] as String?) ?? 'Moderate exertion';
    final DateTime? loggedAt =
        DateTime.tryParse((row['logged_at'] as String?) ?? '')?.toLocal();
    final String timeStr = loggedAt != null ? _formatTime(loggedAt) : 'Today';
    final String detail =
        '$mins mins • ${steps > 0 ? "$steps steps • " : "$effort • "}$timeStr';

    return WorkoutEntry(
      id: row['id'].toString(),
      title: (row['title'] as String?) ?? 'Workout',
      detail: detail,
      kcal: kcal,
      minutes: mins,
      steps: steps,
      icon: _iconForPreset(preset),
    );
  }

  static IconData _iconForPreset(String preset) {
    switch (preset) {
      case 'walk':
        return Icons.directions_walk;
      case 'run':
        return Icons.directions_run;
      case 'cycle':
        return Icons.directions_bike;
      case 'yoga':
        return Icons.self_improvement;
      case 'gym':
      default:
        return Icons.fitness_center;
    }
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static String _formatTime(DateTime dt) {
    final int h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final String m = dt.minute.toString().padLeft(2, '0');
    final String suffix = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $suffix';
  }
}
