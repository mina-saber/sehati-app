import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_service.dart';
import '../../features/dashboard/data/dashboard_mock_data.dart';
import '../../features/profile/data/profile_mock_data.dart';
import '../../features/user_setup/data/user_setup_mock_data.dart';
import '../../features/user_setup/data/user_setup_models.dart';

/// Repository synchronizing user onboarding setup, active goals,
/// biological profile, and settings with Supabase (`user_profiles`,
/// `user_goals`, `weight_records`).
abstract final class UserProfileRepository {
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

    try {
      final Map<String, dynamic>? row = await client
          .from('user_profiles')
          .select('full_name')
          .eq('id', user.id)
          .maybeSingle();
      final String? dbName = (row?['full_name'] as String?)?.trim();
      if (dbName != null && dbName.isNotEmpty) {
        return dbName.split(RegExp(r'\s+')).first;
      }
    } catch (_) {}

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
      final Map<String, dynamic>? profileRow = await client
          .from('user_profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      final Map<String, dynamic>? goalRow = await client
          .from('user_goals')
          .select()
          .eq('user_id', user.id)
          .eq('is_active', true)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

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
      final Map<String, dynamic>? profileRow = await client
          .from('user_profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      final Map<String, dynamic>? goalRow = await client
          .from('user_goals')
          .select()
          .eq('user_id', user.id)
          .eq('is_active', true)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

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
