import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_service.dart';
import '../../features/dashboard/data/dashboard_mock_data.dart';
import '../../features/profile/data/profile_mock_data.dart';
import '../../features/user_setup/data/user_setup_mock_data.dart';
import '../../features/user_setup/data/user_setup_models.dart';
import '../services/health_pdf_generator.dart';

/// Result returned after exporting the user's personal health data.
class HealthExportResult {
  const HealthExportResult({
    required this.fileName,
    required this.format,
    required this.content,
    required this.recordCount,
    this.savedPath,
    this.contentUri,
  });

  final String fileName;
  final String format;
  final String content;
  final int recordCount;
  final String? savedPath;
  final String? contentUri;
}

/// Repository synchronizing user onboarding setup, active goals,
/// biological profile, and settings with Supabase (`user_profiles`,
/// `user_goals`, `weight_records`).
abstract final class UserProfileRepository {
  /// Resolves the user's display first name synchronously from already-fetched
  /// profile data, auth metadata, or email without issuing a redundant query.
  static String firstNameFromProfile({
    String? dbFullName,
    required User user,
    String fallback = 'Friend',
  }) {
    final String? dbName = dbFullName?.trim();
    if (dbName != null && dbName.isNotEmpty) {
      return dbName.split(RegExp(r'\s+')).first;
    }

    final String? metaName =
        ((user.userMetadata?['full_name'] ?? user.userMetadata?['name'])
                as String?)
            ?.trim();
    if (metaName != null && metaName.isNotEmpty) {
      return metaName.split(RegExp(r'\s+')).first;
    }

    final String? emailPrefix = user.email?.split('@').first.trim();
    if (emailPrefix != null && emailPrefix.isNotEmpty) {
      return emailPrefix[0].toUpperCase() + emailPrefix.substring(1);
    }
    return fallback;
  }

  /// Returns the signed-in user's first name (or friendly fallback) without
  /// overwriting real identity with static mock data.
  static Future<String> resolveUserDisplayFirstName({
    String fallback = 'Friend',
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return fallback;
    }

    String? dbFullName;
    try {
      final Map<String, dynamic>? row = await client
          .from('user_profiles')
          .select('full_name')
          .eq('id', user.id)
          .maybeSingle();
      dbFullName = row?['full_name'] as String?;
    } catch (_) {}

    return firstNameFromProfile(
      dbFullName: dbFullName,
      user: user,
      fallback: fallback,
    );
  }

  /// Builds a dynamic [PersonalizedPlanModel] from Screens 06 & 07 inputs.
  static PersonalizedPlanModel buildPlanFromSetup({
    required String firstName,
    required UserProfileSetupData profile,
    required HealthGoalsSetupData goals,
  }) {
    final double currentWeightKg = goals.currentWeightKg;
    final double targetWeightKg = goals.targetWeightKg;
    final int bmr = UserSetupMockData.calculateMifflinStJeorBmr(
      weightKg: currentWeightKg,
      heightCm: profile.heightCm,
      age: profile.age,
      sex: profile.biologicalSex,
    );
    final int tdee = (bmr * profile.activityLevel.multiplier).round();

    final int deficitKcal = switch (goals.goalFocus) {
      HealthGoalFocus.lose => 400,
      HealthGoalFocus.maintain => 0,
      HealthGoalFocus.gain => -250,
    };

    final String objectivePrefix = switch (goals.goalFocus) {
      HealthGoalFocus.lose => 'Sustainable Weight Loss',
      HealthGoalFocus.maintain => 'Metabolic Balance & Maintenance',
      HealthGoalFocus.gain => 'Lean Muscle Gain',
    };

    final String objective =
        '$objectivePrefix (${currentWeightKg.toStringAsFixed(1)} kg → ${targetWeightKg.toStringAsFixed(1)} kg)';

    final double hydrationLiters =
        double.parse((currentWeightKg * 0.035).clamp(1.8, 4.0).toStringAsFixed(1));

    return PersonalizedPlanModel(
      userName: firstName,
      targetObjective: objective,
      maintenanceTdeeKcal: tdee,
      calorieDeficitKcal: deficitKcal,
      hydrationLiters: hydrationLiters,
      proteinPriority: ProteinPriority.high,
    );
  }

  /// Persists personal biometrics (`user_profiles`), active nutritional targets
  /// (`user_goals`), and initial baseline weight (`weight_records`) to Supabase.
  static Future<void> saveInitialSetupAndPlan({
    required UserProfileSetupData profile,
    required HealthGoalsSetupData goals,
    required PersonalizedPlanModel plan,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) return;

    final double currentWeightKg =
        double.parse(goals.currentWeightKg.toStringAsFixed(1));
    final double targetWeightKg =
        double.parse(goals.targetWeightKg.toStringAsFixed(1));
    final double heightCm = double.parse(profile.heightCm.toStringAsFixed(1));

    final Map<String, dynamic>? existingProfile = await client
        .from('user_profiles')
        .select('full_name, avatar_url')
        .eq('id', user.id)
        .maybeSingle();

    final String resolvedName = _resolveBestName(
      existingName: existingProfile?['full_name'] as String?,
      user: user,
      planName: plan.userName,
    );

    final Map<String, dynamic> profilePayload = <String, dynamic>{
      'full_name': resolvedName,
      if (user.email != null) 'email': user.email,
      if ((existingProfile?['avatar_url'] as String?) == null &&
          user.userMetadata?['avatar_url'] != null)
        'avatar_url': user.userMetadata?['avatar_url'],
      'biological_sex': profile.biologicalSex.name,
      'age': profile.age,
      'height_cm': heightCm,
      'baseline_weight_kg': currentWeightKg,
      'current_weight_kg': currentWeightKg,
      'unit_system': profile.unitSystem.name,
      'activity_level': profile.activityLevel.id,
    };

    if (existingProfile != null) {
      await client
          .from('user_profiles')
          .update(profilePayload)
          .eq('id', user.id);
    } else {
      final Map<String, dynamic>? roleRow = await client
          .from('roles')
          .select('id')
          .order('created_at', ascending: true)
          .limit(1)
          .maybeSingle();
      await client.from('user_profiles').insert(<String, dynamic>{
        'id': user.id,
        if (roleRow?['id'] != null) 'role_id': roleRow!['id'],
        ...profilePayload,
      });
    }

    await client
        .from('user_goals')
        .update(<String, dynamic>{'is_active': false})
        .eq('user_id', user.id)
        .eq('is_active', true);

    await client.from('user_goals').insert(<String, dynamic>{
      'user_id': user.id,
      'goal_focus': goals.goalFocus.id,
      'target_weight_kg': targetWeightKg,
      'maintenance_tdee_kcal': plan.maintenanceTdeeKcal,
      'calorie_deficit_kcal': plan.calorieDeficitKcal,
      'daily_calorie_target': plan.dailyCalorieTarget,
      'protein_target_g': plan.proteinGrams,
      'carbs_target_g': plan.carbsGrams,
      'fats_target_g': plan.fatsGrams,
      'water_target_liters': plan.hydrationLiters,
      'dietary_preference': goals.dietaryPreferenceId,
      'allergies': goals.selectedAllergies,
      'meal_cadence': goals.mealCadenceId,
      'is_active': true,
    });

    final Map<String, dynamic>? existingBaseline = await client
        .from('weight_records')
        .select('id')
        .eq('user_id', user.id)
        .eq('is_baseline', true)
        .limit(1)
        .maybeSingle();

    if (existingBaseline == null) {
      final String todayIso = DateTime.now().toIso8601String().split('T').first;
      await client.from('weight_records').insert(<String, dynamic>{
        'user_id': user.id,
        'weight_kg': currentWeightKg,
        'recorded_date': todayIso,
        'context_tags': const <String>['Initial Baseline'],
        'note': 'Baseline recorded during SEHATI onboarding setup',
        'is_baseline': true,
      });
    }
  }

  /// Loads live profile & active nutrition targets for Screen 22.
  static Future<ProfileOverviewData> fetchProfileOverview() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return ProfileMockData.initialProfileOverview;
    }

    try {
      final List<dynamic> fetched = await Future.wait<dynamic>(<Future<dynamic>>[
        client
            .from('user_profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle(),
        client
            .from('user_goals')
            .select()
            .eq('user_id', user.id)
            .eq('is_active', true)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle(),
      ]);

      final Map<String, dynamic>? profileRow =
          fetched[0] as Map<String, dynamic>?;
      final Map<String, dynamic>? goalRow = fetched[1] as Map<String, dynamic>?;

      final String fullName = _resolveBestName(
        existingName: profileRow?['full_name'] as String?,
        user: user,
      );
      final String email =
          (profileRow?['email'] as String?) ?? user.email ?? 'member@sehati.app';
      final String? avatarUrl = (profileRow?['avatar_url'] as String?) ??
          (user.userMetadata?['avatar_url'] as String?) ??
          (user.userMetadata?['picture'] as String?);

      final double currentWeight =
          _asDouble(profileRow?['current_weight_kg']) ??
              ProfileMockData.initialProfileOverview.currentWeightKg;
      final double baselineWeight =
          _asDouble(profileRow?['baseline_weight_kg']) ?? currentWeight;
      final double targetWeight = _asDouble(goalRow?['target_weight_kg']) ??
          ProfileMockData.initialProfileOverview.targetWeightKg;

      final int dailyCalories = _asInt(goalRow?['daily_calorie_target']) ??
          ProfileMockData.initialProfileOverview.dailyCalories;
      final int proteinG = _asInt(goalRow?['protein_target_g']) ??
          ProfileMockData.initialProfileOverview.proteinGrams;
      final int carbsG = _asInt(goalRow?['carbs_target_g']) ??
          ProfileMockData.initialProfileOverview.carbsGrams;
      final int fatsG = _asInt(goalRow?['fats_target_g']) ??
          ProfileMockData.initialProfileOverview.fatsGrams;

      final int totalMacroKcal =
          (proteinG * 4) + (carbsG * 4) + (fatsG * 9);
      final int proteinPct = totalMacroKcal > 0
          ? ((proteinG * 4 * 100) / totalMacroKcal).round().clamp(5, 80)
          : 25;
      final int fatsPct = totalMacroKcal > 0
          ? ((fatsG * 9 * 100) / totalMacroKcal).round().clamp(5, 80)
          : 30;
      final int carbsPct = (100 - proteinPct - fatsPct).clamp(5, 80);

      final String goalFocus = (goalRow?['goal_focus'] as String?) ?? 'lose';
      final String primaryObjective = _objectiveLabelFromFocus(goalFocus);
      final String activityId =
          (profileRow?['activity_level'] as String?) ?? 'light';
      final String unitStr =
          (profileRow?['unit_system'] as String?) ?? 'metric';

      final String? dietPref = goalRow?['dietary_preference'] as String?;
      final List<String> allergies =
          (goalRow?['allergies'] as List<dynamic>?)
                  ?.map((dynamic e) => _titleCase(e.toString()))
                  .toList() ??
              const <String>[];

      final double totalDelta = (targetWeight - baselineWeight).abs();
      final int progressPct = totalDelta < 0.1
          ? 0
          : (((currentWeight - baselineWeight).abs() / totalDelta) * 100)
              .round()
              .clamp(0, 100);

      return ProfileMockData.initialProfileOverview.copyWith(
        fullName: fullName,
        email: email,
        avatarUrl: avatarUrl,
        streakDays: _asInt(profileRow?['streak_days']) ?? 0,
        primaryObjective: primaryObjective,
        progressPercent: progressPct,
        currentWeightKg: currentWeight,
        targetWeightKg: targetWeight,
        dailyCalories: dailyCalories,
        proteinGrams: proteinG,
        proteinPercent: proteinPct,
        carbsGrams: carbsG,
        carbsPercent: carbsPct,
        fatsGrams: fatsG,
        fatsPercent: fatsPct,
        ageYears: _asInt(profileRow?['age']) ?? 28,
        heightCm: (_asDouble(profileRow?['height_cm']) ?? 168.0).round(),
        activityTier: _activityLabelFromId(activityId),
        dietaryTags: dietPref != null && dietPref.isNotEmpty
            ? <String>[_dietaryLabelFromId(dietPref)]
            : const <String>['Balanced'],
        allergenTags: allergies.isEmpty ? const <String>['None'] : allergies,
        unitSystem: unitStr == 'imperial'
            ? MeasurementUnitSystem.imperial
            : MeasurementUnitSystem.metric,
      );
    } catch (error) {
      debugPrint('Failed to load profile overview: $error');
      return ProfileMockData.initialProfileOverview;
    }
  }

  /// Loads live identity & health summary for Screen 23 (Settings).
  static Future<SettingsUserProfile> fetchSettingsProfile() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return ProfileMockData.initialSettingsUser;
    }

    try {
      final List<dynamic> fetched = await Future.wait<dynamic>(<Future<dynamic>>[
        client
            .from('user_profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle(),
        client
            .from('user_goals')
            .select()
            .eq('user_id', user.id)
            .eq('is_active', true)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle(),
      ]);

      final Map<String, dynamic>? profileRow =
          fetched[0] as Map<String, dynamic>?;
      final Map<String, dynamic>? goalRow = fetched[1] as Map<String, dynamic>?;

      final String fullName = _resolveBestName(
        existingName: profileRow?['full_name'] as String?,
        user: user,
      );
      final String email =
          (profileRow?['email'] as String?) ?? user.email ?? 'member@sehati.app';
      final String? avatarUrl = (profileRow?['avatar_url'] as String?) ??
          (user.userMetadata?['avatar_url'] as String?) ??
          (user.userMetadata?['picture'] as String?);

      final int age = _asInt(profileRow?['age']) ?? 28;
      final String sex =
          _titleCase((profileRow?['biological_sex'] as String?) ?? 'female');
      final int heightCm =
          (_asDouble(profileRow?['height_cm']) ?? 168.0).round();
      final double currentWeight =
          _asDouble(profileRow?['current_weight_kg']) ?? 64.5;
      final double targetWeight =
          _asDouble(goalRow?['target_weight_kg']) ?? 58.0;
      final String goalFocus = (goalRow?['goal_focus'] as String?) ?? 'lose';
      final String dietPref =
          (goalRow?['dietary_preference'] as String?) ?? 'balanced';

      return SettingsUserProfile(
        fullName: fullName,
        email: email,
        memberId: '#SH-${user.id.substring(0, 5).toUpperCase()}',
        tierBadge: 'SEHATI Member • AI Active',
        personalSummary:
            'Age $age • $sex • $heightCm cm • ${currentWeight.toStringAsFixed(1)} kg',
        dietarySummary:
            '${_objectiveLabelFromFocus(goalFocus)} • ${_dietaryLabelFromId(dietPref)}',
        targetWeightLabel: '${targetWeight.toStringAsFixed(1)} kg Target',
        securityBadge: 'Supabase Auth',
        avatarAssetPath: ProfileAssets.settingsAvatar,
        avatarUrl: avatarUrl,
      );
    } catch (error) {
      debugPrint('Failed to load settings profile: $error');
      return ProfileMockData.initialSettingsUser;
    }
  }

  /// Updates the user's measurement unit preference (`metric` / `imperial`).
  static Future<void> updateUnitSystem(MeasurementUnitSystem unitSystem) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) return;

    await client.from('user_profiles').update(<String, dynamic>{
      'unit_system': unitSystem == MeasurementUnitSystem.imperial
          ? 'imperial'
          : 'metric',
    }).eq('id', user.id);
  }

  /// Persists biological target updates made in Screen 22's Edit Blueprint sheet.
  static Future<void> updateBiologicalTargets({
    required String primaryObjective,
    required double currentWeightKg,
    required double targetWeightKg,
    required int dailyCalories,
    required int proteinGrams,
    required int carbsGrams,
    required int fatsGrams,
    required String activityTier,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) return;

    await client.from('user_profiles').update(<String, dynamic>{
      'current_weight_kg': double.parse(currentWeightKg.toStringAsFixed(1)),
      'activity_level': _activityIdFromLabel(activityTier),
    }).eq('id', user.id);

    await client.from('user_goals').update(<String, dynamic>{
      'goal_focus': _focusFromObjectiveLabel(primaryObjective),
      'target_weight_kg': double.parse(targetWeightKg.toStringAsFixed(1)),
      'daily_calorie_target': dailyCalories,
      'protein_target_g': proteinGrams,
      'carbs_target_g': carbsGrams,
      'fats_target_g': fatsGrams,
    }).eq('user_id', user.id).eq('is_active', true);
  }

  /// Updates account name & email fields from Screen 23 Settings.
  static Future<void> updateIdentity({
    required String fullName,
    String? email,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) return;

    await client.from('user_profiles').update(<String, dynamic>{
      'full_name': fullName.trim(),
      if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
    }).eq('id', user.id);
  }

  /// Uploads profile avatar bytes to the `avatars` Storage bucket and updates
  /// `user_profiles.avatar_url`. Returns the new public URL.
  static Future<String> uploadAndSaveProfileAvatar(
    Uint8List imageBytes,
  ) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      throw StateError('Please sign in to upload a profile photo.');
    }

    final String objectPath =
        '${user.id}/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await client.storage.from('avatars').uploadBinary(
          objectPath,
          imageBytes,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: true,
          ),
        );

    final String publicUrl =
        client.storage.from('avatars').getPublicUrl(objectPath);

    await client
        .from('user_profiles')
        .update(<String, dynamic>{'avatar_url': publicUrl})
        .eq('id', user.id);

    return publicUrl;
  }

  static const MethodChannel _fileExportChannel = MethodChannel(
    'com.sehati/file_export',
  );

  /// Exports live health records (`user_profiles`, `user_goals`,
  /// `weight_records`, `daily_nutrition_summaries`, `food_logs`,
  /// `physical_activity_logs`) into `pdf` or `csv` format and saves the
  /// generated file to Android `Downloads/SEHATI/` (or temp fallback).
  static Future<HealthExportResult> exportPersonalHealthData({
    required String format,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;

    Map<String, dynamic> profileMap = <String, dynamic>{};
    Map<String, dynamic> goalMap = <String, dynamic>{};
    List<Map<String, dynamic>> weights = <Map<String, dynamic>>[];
    List<Map<String, dynamic>> summaries = <Map<String, dynamic>>[];
    List<Map<String, dynamic>> foodLogs = <Map<String, dynamic>>[];
    List<Map<String, dynamic>> workouts = <Map<String, dynamic>>[];

    if (client != null && user != null) {
      final List<dynamic> fetched = await Future.wait<dynamic>(<Future<dynamic>>[
        client
            .from('user_profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle(),
        client
            .from('user_goals')
            .select()
            .eq('user_id', user.id)
            .eq('is_active', true)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle(),
        client
            .from('weight_records')
            .select('recorded_date, weight_kg, context_tags, note')
            .eq('user_id', user.id)
            .order('recorded_date', ascending: false)
            .limit(60),
        client
            .from('daily_nutrition_summaries')
            .select('summary_date, water_ml, burned_calories, active_minutes, steps')
            .eq('user_id', user.id)
            .order('summary_date', ascending: false)
            .limit(30),
        client
            .from('food_logs')
            .select(
              'logged_date, meal_type, custom_name, grams, calories, protein_g, carbs_g, fat_g, food_products(name, serving_description), meals(title)',
            )
            .eq('user_id', user.id)
            .order('logged_date', ascending: false)
            .limit(100),
        client
            .from('physical_activity_logs')
            .select(
              'activity_date, title, duration_minutes, calories_burned, steps',
            )
            .eq('user_id', user.id)
            .order('activity_date', ascending: false)
            .limit(50),
      ]);

      profileMap = (fetched[0] as Map<String, dynamic>?) ?? <String, dynamic>{};
      goalMap = (fetched[1] as Map<String, dynamic>?) ?? <String, dynamic>{};
      weights = (fetched[2] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .toList();
      summaries = (fetched[3] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .toList();
      foodLogs = (fetched[4] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map((Map<String, dynamic> row) {
            final Map<String, dynamic>? product =
                row['food_products'] as Map<String, dynamic>?;
            final Map<String, dynamic>? meal =
                row['meals'] as Map<String, dynamic>?;
            final String resolvedName =
                ((row['custom_name'] as String?)?.trim().isNotEmpty == true
                    ? row['custom_name'] as String
                    : null) ??
                (product?['name'] as String?) ??
                (meal?['title'] as String?) ??
                'Logged Food';
            final String resolvedServing =
                (product?['serving_description'] as String?) ??
                (row['grams'] != null ? '${row['grams']}g' : '1 serving');
            return <String, dynamic>{
              ...row,
              'log_date': row['logged_date'] ?? '',
              'meal_name': resolvedName,
              'serving_text': resolvedServing,
            };
          })
          .toList();
      workouts = (fetched[5] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .toList();

      // Merge per-day food log macros with water/activity summaries.
      final Map<String, Map<String, dynamic>> mergedByDate =
          <String, Map<String, dynamic>>{};
      final int targetCalories =
          _asInt(goalMap['daily_calorie_target']) ?? 2000;
      for (final Map<String, dynamic> s in summaries) {
        final String dateKey = (s['summary_date'] as String?) ?? '';
        if (dateKey.isEmpty) continue;
        mergedByDate[dateKey] = <String, dynamic>{
          ...s,
          'consumed_calories': 0,
          'target_calories': targetCalories,
          'protein_g': 0,
          'carbs_g': 0,
          'fat_g': 0,
        };
      }
      for (final Map<String, dynamic> f in foodLogs) {
        final String dateKey = (f['log_date'] as String?) ?? '';
        if (dateKey.isEmpty) continue;
        final Map<String, dynamic> day = mergedByDate.putIfAbsent(
          dateKey,
          () => <String, dynamic>{
            'summary_date': dateKey,
            'consumed_calories': 0,
            'target_calories': targetCalories,
            'protein_g': 0,
            'carbs_g': 0,
            'fat_g': 0,
            'water_ml': 0,
            'burned_calories': 0,
            'steps': 0,
          },
        );
        day['consumed_calories'] =
            (_asInt(day['consumed_calories']) ?? 0) +
            (_asInt(f['calories']) ?? 0);
        day['protein_g'] =
            (_asInt(day['protein_g']) ?? 0) +
            (_asDouble(f['protein_g']) ?? 0).round();
        day['carbs_g'] =
            (_asInt(day['carbs_g']) ?? 0) +
            (_asDouble(f['carbs_g']) ?? 0).round();
        day['fat_g'] =
            (_asInt(day['fat_g']) ?? 0) +
            (_asDouble(f['fat_g']) ?? 0).round();
      }
      final List<String> sortedDates = mergedByDate.keys.toList()
        ..sort((String a, String b) => b.compareTo(a));
      summaries = sortedDates
          .take(30)
          .map((String d) => mergedByDate[d]!)
          .toList();
    } else {
      profileMap = <String, dynamic>{
        'full_name': ProfileMockData.initialProfileOverview.fullName,
        'email': ProfileMockData.initialProfileOverview.email,
        'current_weight_kg':
            ProfileMockData.initialProfileOverview.currentWeightKg,
        'height_cm': ProfileMockData.initialProfileOverview.heightCm,
      };
      goalMap = <String, dynamic>{
        'target_weight_kg':
            ProfileMockData.initialProfileOverview.targetWeightKg,
        'daily_calorie_target':
            ProfileMockData.initialProfileOverview.dailyCalories,
      };
    }

    final DateTime now = DateTime.now();
    final String stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';

    final String normalizedFormat = format == 'csv' ? 'csv' : 'pdf';
    final String ext = normalizedFormat;
    final String mimeType =
        normalizedFormat == 'pdf' ? 'application/pdf' : 'text/csv';

    final String summaryText = _buildClinicalSummaryText(
      now: now,
      profile: profileMap,
      goal: goalMap,
      summaries: summaries,
      weights: weights,
      workouts: workouts,
    );

    final String previewContent;
    final Uint8List exportBytes;

    if (normalizedFormat == 'csv') {
      previewContent = _buildCsvExport(
        profile: profileMap,
        goal: goalMap,
        summaries: summaries,
        foodLogs: foodLogs,
        weights: weights,
        workouts: workouts,
      );
      exportBytes = Uint8List.fromList(utf8.encode(previewContent));
    } else {
      previewContent = summaryText;
      exportBytes = await HealthPdfGenerator.buildPdfBytes(
        summaryText: summaryText,
        profile: profileMap,
        goal: goalMap,
        summaries: summaries,
        foodLogs: foodLogs,
        weights: weights,
        workouts: workouts,
      );
    }

    final String fileName = 'sehati_health_export_$stamp.$ext';
    final ({String? savedPath, String? contentUri}) writeOutcome =
        await _tryWriteExportBytes(
          fileName: fileName,
          mimeType: mimeType,
          bytes: exportBytes,
        );
    final int totalRecords =
        weights.length + summaries.length + foodLogs.length + workouts.length;

    return HealthExportResult(
      fileName: fileName,
      format: normalizedFormat,
      content: previewContent,
      savedPath: writeOutcome.savedPath,
      contentUri: writeOutcome.contentUri,
      recordCount: totalRecords,
    );
  }

  /// Launches the device's viewer for a previously exported MediaStore URI.
  static Future<bool> openExportedFile({
    required String contentUri,
    required String format,
  }) async {
    try {
      final bool? opened = await _fileExportChannel.invokeMethod<bool>(
        'openExportedUri',
        <String, dynamic>{
          'uri': contentUri,
          'mimeType': format == 'pdf' ? 'application/pdf' : 'text/csv',
        },
      );
      return opened == true;
    } catch (_) {
      return false;
    }
  }

  static String _csvCell(Object? val) {
    final String s = (val ?? '').toString().replaceAll('"', '""');
    return '"$s"';
  }

  static String _buildCsvExport({
    required Map<String, dynamic> profile,
    required Map<String, dynamic> goal,
    required List<Map<String, dynamic>> summaries,
    required List<Map<String, dynamic>> foodLogs,
    required List<Map<String, dynamic>> weights,
    required List<Map<String, dynamic>> workouts,
  }) {
    final StringBuffer sb = StringBuffer('\uFEFF');
    sb.writeln('SEHATI PROFILE & TARGETS');
    sb.writeln('Name,Email,Current Weight (kg),Target Weight (kg),Daily Calorie Target');
    sb.writeln(
      '${_csvCell(profile['full_name'])},${_csvCell(profile['email'])},${_csvCell(profile['current_weight_kg'])},${_csvCell(goal['target_weight_kg'])},${_csvCell(goal['daily_calorie_target'])}',
    );
    sb.writeln();
    sb.writeln('DAILY NUTRITION SUMMARIES');
    sb.writeln('Date,Consumed kcal,Target kcal,Protein (g),Carbs (g),Fat (g),Water (ml),Burned kcal,Steps');
    for (final Map<String, dynamic> s in summaries) {
      sb.writeln(
        '${_csvCell(s['summary_date'])},${_csvCell(s['consumed_calories'])},${_csvCell(s['target_calories'])},${_csvCell(s['protein_g'])},${_csvCell(s['carbs_g'])},${_csvCell(s['fat_g'])},${_csvCell(s['water_ml'])},${_csvCell(s['burned_calories'])},${_csvCell(s['steps'])}',
      );
    }
    sb.writeln();
    sb.writeln('FOOD LOGS');
    sb.writeln('Date,Meal Slot,Item Name,Serving,Calories,Protein (g),Carbs (g),Fat (g)');
    for (final Map<String, dynamic> f in foodLogs) {
      sb.writeln(
        '${_csvCell(f['log_date'])},${_csvCell(f['meal_type'])},${_csvCell(f['meal_name'])},${_csvCell(f['serving_text'])},${_csvCell(f['calories'])},${_csvCell(f['protein_g'])},${_csvCell(f['carbs_g'])},${_csvCell(f['fat_g'])}',
      );
    }
    sb.writeln();
    sb.writeln('WEIGHT RECORDS');
    sb.writeln('Date,Weight (kg),Note');
    for (final Map<String, dynamic> w in weights) {
      sb.writeln(
        '${_csvCell(w['recorded_date'])},${_csvCell(w['weight_kg'])},${_csvCell(w['note'])}',
      );
    }
    sb.writeln();
    sb.writeln('PHYSICAL ACTIVITY LOGS');
    sb.writeln('Date,Workout,Duration (min),Calories Burned,Steps');
    for (final Map<String, dynamic> a in workouts) {
      sb.writeln(
        '${_csvCell(a['activity_date'])},${_csvCell(a['title'])},${_csvCell(a['duration_minutes'])},${_csvCell(a['calories_burned'])},${_csvCell(a['steps'])}',
      );
    }
    return sb.toString();
  }

  static String _buildClinicalSummaryText({
    required DateTime now,
    required Map<String, dynamic> profile,
    required Map<String, dynamic> goal,
    required List<Map<String, dynamic>> summaries,
    required List<Map<String, dynamic>> weights,
    required List<Map<String, dynamic>> workouts,
  }) {
    final StringBuffer sb = StringBuffer();
    sb.writeln('=================================================');
    sb.writeln('SEHATI PERSONAL HEALTH & CLINICAL SUMMARY');
    sb.writeln('Generated: ${now.toIso8601String()}');
    sb.writeln('=================================================');
    sb.writeln('Patient / Member: ${profile['full_name'] ?? 'Member'}');
    sb.writeln('Email: ${profile['email'] ?? '-'}');
    sb.writeln(
      'Biometrics: Age ${profile['age'] ?? '-'} | Sex ${profile['biological_sex'] ?? '-'} | Height ${profile['height_cm'] ?? '-'} cm',
    );
    sb.writeln(
      'Weight: Current ${profile['current_weight_kg'] ?? '-'} kg -> Goal ${goal['target_weight_kg'] ?? '-'} kg',
    );
    sb.writeln(
      'Daily Targets: ${goal['daily_calorie_target'] ?? '-'} kcal | P ${goal['protein_target_g'] ?? '-'}g | C ${goal['carbs_target_g'] ?? '-'}g | F ${goal['fats_target_g'] ?? '-'}g',
    );
    sb.writeln();
    sb.writeln('--- RECENT DAILY NUTRITION (Up to 7 Days) ---');
    if (summaries.isEmpty) {
      sb.writeln('No daily nutrition summaries recorded yet.');
    } else {
      for (final Map<String, dynamic> s in summaries.take(7)) {
        sb.writeln(
          '${s['summary_date']}: ${s['consumed_calories'] ?? 0} / ${s['target_calories'] ?? 0} kcal | P ${s['protein_g'] ?? 0}g | C ${s['carbs_g'] ?? 0}g | F ${s['fat_g'] ?? 0}g | Water ${s['water_ml'] ?? 0}ml',
        );
      }
    }
    sb.writeln();
    sb.writeln('--- RECENT WEIGH-INS (Up to 10) ---');
    if (weights.isEmpty) {
      sb.writeln('No weight logs recorded yet.');
    } else {
      for (final Map<String, dynamic> w in weights.take(10)) {
        sb.writeln(
          '${w['recorded_date']}: ${w['weight_kg']} kg${(w['note'] as String?)?.isNotEmpty == true ? ' (${w['note']})' : ''}',
        );
      }
    }
    sb.writeln();
    sb.writeln('--- RECENT WORKOUTS (Up to 10) ---');
    if (workouts.isEmpty) {
      sb.writeln('No activity logs recorded yet.');
    } else {
      for (final Map<String, dynamic> a in workouts.take(10)) {
        sb.writeln(
          '${a['activity_date']}: ${a['title']} (${a['duration_minutes']} min, ${a['calories_burned']} kcal burned)',
        );
      }
    }
    return sb.toString();
  }

  static Future<({String? savedPath, String? contentUri})> _tryWriteExportBytes({
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
  }) async {
    if (!kIsWeb && Platform.isAndroid) {
      try {
        final Map<String, dynamic>? saved =
            await _fileExportChannel.invokeMapMethod<String, dynamic>(
              'saveToDownloads',
              <String, dynamic>{
                'fileName': fileName,
                'mimeType': mimeType,
                'bytes': bytes,
              },
            );
        final String? displayPath = saved?['displayPath'] as String?;
        final String? uri = saved?['uri'] as String?;
        if (displayPath != null && displayPath.isNotEmpty) {
          return (savedPath: displayPath, contentUri: uri);
        }
      } catch (_) {}
    }

    final List<String> candidateDirs = <String>[
      Directory.systemTemp.path,
    ];
    for (final String dirPath in candidateDirs) {
      try {
        final Directory dir = Directory(dirPath);
        if (!await dir.exists()) continue;
        final File file = File('$dirPath${Platform.pathSeparator}$fileName');
        await file.writeAsBytes(bytes, flush: true);
        return (savedPath: file.path, contentUri: null);
      } catch (_) {}
    }
    return (savedPath: null, contentUri: null);
  }

  static String _resolveBestName({
    String? existingName,
    required User user,
    String? planName,
  }) {
    final String? cleanExisting = existingName?.trim();
    if (cleanExisting != null && cleanExisting.isNotEmpty) {
      return cleanExisting;
    }
    final String? metaName =
        ((user.userMetadata?['full_name'] ?? user.userMetadata?['name'])
                as String?)
            ?.trim();
    if (metaName != null && metaName.isNotEmpty) {
      return metaName;
    }
    final String? cleanPlan = planName?.trim();
    if (cleanPlan != null &&
        cleanPlan.isNotEmpty &&
        cleanPlan != 'Sarah' &&
        cleanPlan != 'Friend') {
      return cleanPlan;
    }
    final String prefix = (user.email ?? 'member').split('@').first.trim();
    return prefix.isEmpty ? 'SEHATI Member' : _titleCase(prefix);
  }

  static double? _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static String _titleCase(String value) {
    if (value.isEmpty) return value;
    return value
        .split(RegExp(r'[\s_-]+'))
        .where((String w) => w.isNotEmpty)
        .map((String w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }

  static String _objectiveLabelFromFocus(String focus) {
    switch (focus) {
      case 'maintain':
        return 'Balanced Wellness';
      case 'gain':
        return 'Lean Muscle Maintenance';
      case 'lose':
      default:
        return 'Sustainable Weight Loss';
    }
  }

  static String _focusFromObjectiveLabel(String label) {
    final String lower = label.toLowerCase();
    if (lower.contains('muscle') || lower.contains('gain')) return 'gain';
    if (lower.contains('balance') || lower.contains('maintain')) {
      return 'maintain';
    }
    return 'lose';
  }

  static String _activityLabelFromId(String id) {
    switch (id) {
      case 'sedentary':
        return 'Sedentary (1.2x TDEE)';
      case 'moderate':
        return 'Moderate (1.55x TDEE)';
      case 'very':
        return 'Active (1.72x TDEE)';
      case 'light':
      default:
        return 'Light (1.38x TDEE)';
    }
  }

  static String _activityIdFromLabel(String label) {
    final String lower = label.toLowerCase();
    if (lower.contains('sedentary')) return 'sedentary';
    if (lower.contains('moderate')) return 'moderate';
    if (lower.contains('active') || lower.contains('very')) return 'very';
    return 'light';
  }

  static String _dietaryLabelFromId(String id) {
    for (final DietaryOption option in UserSetupMockData.dietaryOptions) {
      if (option.id == id) return option.label;
    }
    return _titleCase(id);
  }
}
