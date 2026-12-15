import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_service.dart';
import '../../features/ai_assistant/data/ai_assistant_mock_data.dart';
import '../../features/ai_assistant/data/ai_assistant_models.dart';
import '../../features/food_diary/data/food_diary_models.dart';
import '../../features/health_tracking/data/health_tracking_mock_data.dart';
import '../../features/nutrition_planner/data/nutrition_planner_mock_data.dart';
import '../../features/nutrition_planner/data/nutrition_planner_models.dart';
import '../../features/progress_tracking/services/on_device_weight_predictor.dart';
import 'daily_tracking_repository.dart';
import 'health_progress_repository.dart';

/// Repository backing:
/// - Screen 15: Meal Planner (`meal_plans`, `meal_plan_items`, `food_logs`)
/// - Screen 16: Healthy Alternatives (`recommendations`, `food_logs`)
/// - Screen 18: Weight Predictions (`weight_predictions`, Edge `weight-predict`)
/// - Screen 20: AI Nutrition Assistant (`chat_messages`, Edge `ai-coach`)
/// - Screen 21: Notifications (`notifications`)
abstract final class PlannerAndAssistantRepository {
  // ────────────────────────── Screen 15: Meal Planner ──────────────────────────

  /// Loads the user's active meal plan days or hydrates from the Supabase
  /// template / calibrated mock structure adjusted to the user's calorie target.
  static Future<List<MealPlanDay>> fetchMealPlanDays() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return NutritionPlannerMockData.createInitialMealPlanDays();
    }

    try {
      final Map<String, dynamic>? goalRow = await client
          .from('user_goals')
          .select('daily_calorie_target, protein_target_g, carbs_target_g, fats_target_g')
          .eq('user_id', user.id)
          .eq('is_active', true)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      final int targetCalories =
          _asInt(goalRow?['daily_calorie_target']) ?? 1850;
      final int targetProtein = _asInt(goalRow?['protein_target_g']) ?? 130;
      final int targetCarbs = _asInt(goalRow?['carbs_target_g']) ?? 195;
      final int targetFat = _asInt(goalRow?['fats_target_g']) ?? 60;

      // Check for an active user meal plan first; fall back to creating one.
      Map<String, dynamic>? planRow = await client
          .from('meal_plans')
          .select()
          .eq('user_id', user.id)
          .eq('is_template', false)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      final List<MealPlanDay> baseDays =
          NutritionPlannerMockData.createInitialMealPlanDays();

      if (planRow == null) {
        planRow = await client
            .from('meal_plans')
            .insert(<String, dynamic>{
              'user_id': user.id,
              'title': 'SEHATI Personalized Plan',
              'description': 'Calibrated daily menu aligned with your macro targets',
              'dietary_preset': 'balanced',
              'daily_calorie_target': targetCalories,
              'is_template': false,
              'created_by': user.id,
            })
            .select()
            .single();

        final int planId = _asInt(planRow['id'])!;
        final List<Map<String, dynamic>> seedItems = <Map<String, dynamic>>[];
        for (int dayIdx = 0; dayIdx < baseDays.length; dayIdx++) {
          for (final PlannedMeal meal in baseDays[dayIdx].meals) {
            seedItems.add(<String, dynamic>{
              'meal_plan_id': planId,
              'day_index': dayIdx,
              'slot_type': _slotToDb(meal.slotType),
              'custom_title': meal.title,
              'calories': meal.calories,
              'protein_g': meal.proteinGrams,
              'carbs_g': meal.carbsGrams,
              'fat_g': meal.fatGrams,
              'is_logged_to_diary': false,
            });
          }
        }
        if (seedItems.isNotEmpty) {
          await client.from('meal_plan_items').insert(seedItems);
        }
      }

      final int planId = _asInt(planRow['id'])!;
      final List<dynamic> itemRows = await client
          .from('meal_plan_items')
          .select()
          .eq('meal_plan_id', planId)
          .order('day_index', ascending: true)
          .order('id', ascending: true);

      final Map<int, List<PlannedMeal>> byDay = <int, List<PlannedMeal>>{};
      for (final dynamic raw in itemRows) {
        if (raw is Map<String, dynamic>) {
          final int dIdx = _asInt(raw['day_index']) ?? 0;
          final MealSlotType slot = _slotFromDb(raw['slot_type'] as String?);
          final PlannedMeal templateMeal = _templateMealFor(slot);
          byDay.putIfAbsent(dIdx, () => <PlannedMeal>[]).add(
                templateMeal.copyWith(
                  id: raw['id'].toString(),
                  slotType: slot,
                  slotLabel: _slotLabel(slot),
                  title: (raw['custom_title'] as String?) ?? templateMeal.title,
                  calories: _asInt(raw['calories']) ?? templateMeal.calories,
                  proteinGrams:
                      (_asDouble(raw['protein_g']) ?? templateMeal.proteinGrams)
                          .round(),
                  carbsGrams:
                      (_asDouble(raw['carbs_g']) ?? templateMeal.carbsGrams)
                          .round(),
                  fatGrams:
                      (_asDouble(raw['fat_g']) ?? templateMeal.fatGrams)
                          .round(),
                  isAddedToDiary:
                      (raw['is_logged_to_diary'] as bool?) ?? false,
                ),
              );
        }
      }

      final int totalMacroKcal =
          (targetProtein * 4) + (targetCarbs * 4) + (targetFat * 9);
      final int proteinPct = totalMacroKcal > 0
          ? ((targetProtein * 4 * 100) / totalMacroKcal).round().clamp(10, 65)
          : 30;
      final int fatPct = totalMacroKcal > 0
          ? ((targetFat * 9 * 100) / totalMacroKcal).round().clamp(10, 60)
          : 25;
      final int carbsPct = (100 - proteinPct - fatPct).clamp(10, 70);

      return List<MealPlanDay>.generate(baseDays.length, (int i) {
        final MealPlanDay base = baseDays[i];
        return base.copyWith(
          planTitle: (planRow?['title'] as String?) ?? base.planTitle,
          targetCalories: targetCalories,
          carbsPercent: carbsPct,
          proteinPercent: proteinPct,
          fatPercent: fatPct,
          targetCarbsGrams: targetCarbs,
          targetProteinGrams: targetProtein,
          targetFatGrams: targetFat,
          meals: byDay[i] ?? base.meals,
        );
      });
    } catch (error) {
      debugPrint('Failed to load meal plans: $error');
      return NutritionPlannerMockData.createInitialMealPlanDays();
    }
  }

  /// Updates a swapped meal item inside `public.meal_plan_items`.
  static Future<void> swapMealPlanItem({
    required String itemId,
    required PlannedMeal chosen,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final int? dbId = int.tryParse(itemId);
    if (client == null || dbId == null) return;

    await client.from('meal_plan_items').update(<String, dynamic>{
      'custom_title': chosen.title,
      'calories': chosen.calories,
      'protein_g': chosen.proteinGrams,
      'carbs_g': chosen.carbsGrams,
      'fat_g': chosen.fatGrams,
      'is_logged_to_diary': false,
    }).eq('id', dbId);
  }

  /// Logs a [PlannedMeal] into `public.food_logs` and marks `is_logged_to_diary`.
  static Future<void> logPlannedMealToDiary(
    PlannedMeal meal, {
    required bool isAdded,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) return;

    final int? dbId = int.tryParse(meal.id);
    if (dbId != null) {
      await client
          .from('meal_plan_items')
          .update(<String, dynamic>{'is_logged_to_diary': isAdded})
          .eq('id', dbId);
    }

    if (isAdded) {
      await DailyTrackingRepository.addFoodLog(
        LoggedFoodEntry(
          id: meal.id,
          name: meal.title,
          servingText: '1 planned serving',
          servingGrams: 300,
          baseCalories: meal.calories,
          baseProteinGrams: meal.proteinGrams.toDouble(),
          baseCarbsGrams: meal.carbsGrams.toDouble(),
          baseFatGrams: meal.fatGrams.toDouble(),
          mealType: _diarySlotFromPlanner(meal.slotType),
          source: FoodEntrySource.search,
        ),
      );
    }
  }

  // ─────────────────── Screen 16: Healthy Alternatives ───────────────────

  /// Fetches live `recommendations` from Supabase alongside food alternatives.
  static Future<List<FoodAlternative>> fetchHealthyAlternatives() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return HealthTrackingMockData.foodAlternatives;
    }

    try {
      final List<dynamic> rows = await client
          .from('recommendations')
          .select()
          .or('is_global.eq.true,user_id.eq.${user.id}')
          .order('created_at', ascending: false)
          .limit(10);

      final List<FoodAlternative> dynamicSwaps = <FoodAlternative>[];
      for (final dynamic raw in rows) {
        if (raw is Map<String, dynamic>) {
          final Map<String, dynamic> payload =
              (raw['payload'] as Map<String, dynamic>?) ?? <String, dynamic>{};
          if (payload['calories'] != null) {
            dynamicSwaps.add(
              FoodAlternative(
                title: (raw['title'] as String?) ?? 'Smart Swap',
                description: (raw['description'] as String?) ?? '',
                imagePath:
                    'assets/images/health_tracking/grilled_salmon.jpg',
                calories: _asInt(payload['calories']) ?? 420,
                protein: _asInt(payload['protein_g']) ?? 35,
                carbs: _asInt(payload['carbs_g']) ?? 30,
                fat: _asInt(payload['fat_g']) ?? 14,
                match: _asInt(payload['match']) ?? 95,
                calorieDifference: _asInt(payload['calorie_diff']) ?? -280,
                proteinDifference: _asInt(payload['protein_diff']) ?? 18,
                carbsDifference: _asInt(payload['carbs_diff']) ?? -40,
                fatDifference: _asInt(payload['fat_diff']) ?? -18,
                insight: (raw['reason'] as String?) ??
                    (raw['description'] as String?) ??
                    '',
                badge: 'Personalized',
              ),
            );
          }
        }
      }

      if (dynamicSwaps.isEmpty) {
        return HealthTrackingMockData.foodAlternatives;
      }
      return <FoodAlternative>[
        ...dynamicSwaps,
        ...HealthTrackingMockData.foodAlternatives,
      ];
    } catch (error) {
      debugPrint('Failed to load recommendations: $error');
      return HealthTrackingMockData.foodAlternatives;
    }
  }

  /// Logs a chosen [FoodAlternative] into `public.food_logs`.
  static Future<void> logAlternativeToDiary(FoodAlternative item) async {
    await DailyTrackingRepository.addFoodLog(
      LoggedFoodEntry(
        id: 'swap_${DateTime.now().microsecondsSinceEpoch}',
        name: item.title,
        servingText: '1 smart swap serving',
        servingGrams: 320,
        baseCalories: item.calories,
        baseProteinGrams: item.protein.toDouble(),
        baseCarbsGrams: item.carbs.toDouble(),
        baseFatGrams: item.fat.toDouble(),
        mealType: MealType.dinner,
        source: FoodEntrySource.search,
      ),
    );
  }

  // ───────────────────── Screen 18: Weight Prediction ─────────────────────

  /// Runs the on-device ONNX weight prediction model (`weight_model.onnx`) with
  /// live user features (falling back to Edge `weight-predict` or energy-balance)
  /// and persists a snapshot in `public.weight_predictions`.
  static Future<void> recordWeightPredictionSnapshot({
    required double currentWeightKg,
    required double targetWeightKg,
    required int dailyDeficitKcal,
    WeightForecastResult? precomputedForecast,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) return;

    try {
      WeightForecastResult? forecast = precomputedForecast;
      if (forecast == null) {
        final WeightPredictionFeatures features =
            await HealthProgressRepository.fetchWeightPredictionFeatures(
          overrideDeficitKcal: dailyDeficitKcal,
        );
        forecast = await OnDeviceWeightPredictor.predictTrajectory(features);
      }

      double predictedWeight;
      String modelVersion;
      double uncertainty;
      List<dynamic> points;

      if (forecast != null) {
        predictedWeight = forecast.predictedWeightKg;
        modelVersion = forecast.modelVersion;
        uncertainty = forecast.uncertaintyMarginKg;
        points = forecast.trajectoryPoints
            .map((WeightTrajectoryPoint p) => p.toJson())
            .toList(growable: false);
      } else {
        final double weeklyDelta = (dailyDeficitKcal * 7) / 7700.0;
        final double direction = targetWeightKg < currentWeightKg
            ? -1.0
            : (targetWeightKg > currentWeightKg ? 1.0 : 0.0);
        predictedWeight = double.parse(
          (currentWeightKg + direction * weeklyDelta * 4).toStringAsFixed(1),
        );
        modelVersion = 'sehati-energy-balance-v1';
        uncertainty = 0.4;
        points = <Map<String, dynamic>>[
          for (int w = 0; w <= 4; w++)
            <String, dynamic>{
              'week': w,
              'weight_kg': double.parse(
                (currentWeightKg + direction * weeklyDelta * w)
                    .toStringAsFixed(1),
              ),
            },
        ];

        try {
          final FunctionResponse fnResp = await client.functions.invoke(
            'weight-predict',
            body: <String, dynamic>{
              'current_weight_kg': currentWeightKg,
              'target_weight_kg': targetWeightKg,
              'daily_deficit_kcal': dailyDeficitKcal,
            },
          );
          final dynamic data = fnResp.data;
          if (data is Map<String, dynamic> &&
              data['predicted_weight_kg'] != null) {
            predictedWeight =
                _asDouble(data['predicted_weight_kg']) ?? predictedWeight;
            modelVersion =
                (data['model_version'] as String?) ?? modelVersion;
            uncertainty =
                _asDouble(data['uncertainty_margin_kg']) ?? uncertainty;
            if (data['trajectory_points'] is List<dynamic>) {
              points = data['trajectory_points'] as List<dynamic>;
            }
          }
        } catch (error) {
          debugPrint('Edge weight-predict fallback used: $error');
        }
      }

      final DateTime targetDate = DateTime.now().add(const Duration(days: 28));
      await client.from('weight_predictions').insert(<String, dynamic>{
        'user_id': user.id,
        'model_version': modelVersion,
        'horizon_days': 28,
        'start_weight_kg': currentWeightKg,
        'predicted_weight_kg': predictedWeight,
        'uncertainty_margin_kg': uncertainty,
        'daily_deficit_kcal': dailyDeficitKcal,
        'target_date': DailyTrackingRepository.isoDate(targetDate),
        'trajectory_points': points,
      });
    } catch (error) {
      debugPrint('Weight prediction log skipped: $error');
    }
  }

  // ────────────────────── Screen 20: AI Nutrition Coach ──────────────────────

  /// Loads today's live balance context and recent `chat_messages` history.
  static Future<({DailyBalanceContext balance, List<AiChatMessage> messages})>
      fetchCoachSession() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return (
        balance: AiAssistantMockData.initialDailyBalance,
        messages: AiAssistantMockData.initialMessages(),
      );
    }

    try {
      final dash = await DailyTrackingRepository.fetchDashboardState();
      final DailyBalanceContext balance = DailyBalanceContext(
        consumedCalories: dash.caloriesConsumed,
        targetCalories: dash.calorieGoal,
        deficitKcal: dash.caloriesRemaining,
        consumedProteinGrams: dash.proteinConsumedGrams,
        targetProteinGrams: dash.proteinGoalGrams,
        waterLiters: dash.waterLoggedLiters,
        waterGoalLiters: dash.waterGoalLiters,
      );

      final List<dynamic> rows = await client
          .from('chat_messages')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: true)
          .limit(40);

      if (rows.isEmpty) {
        return (
          balance: balance,
          messages: <AiChatMessage>[
            AiChatMessage(
              id: 'welcome_coach',
              sender: ChatSender.coach,
              coachModeBadge: 'SEHATI AI Coach',
              text:
                  'Hi ${dash.userName}! You have ${balance.remainingCalories} kcal and ${balance.remainingProteinGrams}g protein remaining today. Ask me anything about your meals or goals.',
              timestampLabel: 'Now',
            ),
          ],
        );
      }

      final List<AiChatMessage> messages = rows
          .whereType<Map<String, dynamic>>()
          .map((Map<String, dynamic> row) {
        final String senderStr = (row['sender'] as String?) ?? 'assistant';
        final DateTime? created =
            DateTime.tryParse((row['created_at'] as String?) ?? '')?.toLocal();
        return AiChatMessage(
          id: row['id'].toString(),
          sender: senderStr == 'user' ? ChatSender.user : ChatSender.coach,
          text: (row['message_text'] as String?) ?? '',
          timestampLabel: created != null ? _formatTime(created) : 'Recent',
          coachModeBadge:
              senderStr == 'user' ? null : 'SEHATI AI Coach',
          isRead: true,
        );
      }).toList();

      return (balance: balance, messages: messages);
    } catch (error) {
      debugPrint('Failed to load chat history: $error');
      return (
        balance: AiAssistantMockData.initialDailyBalance,
        messages: AiAssistantMockData.initialMessages(),
      );
    }
  }

  /// Sends a user message, persists it to `public.chat_messages`, invokes
  /// `ai-coach` Edge Function (Gemini LLM with calibrated fallback), and saves
  /// the reply.
  static Future<AiChatMessage> sendCoachMessage({
    required String messageText,
    required DailyBalanceContext balance,
    bool isVoice = false,
    List<AiChatMessage> history = const <AiChatMessage>[],
    String language = 'en',
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;

    final Map<String, dynamic> snapshot = <String, dynamic>{
      'consumed_calories': balance.consumedCalories,
      'target_calories': balance.targetCalories,
      'remaining_calories': balance.remainingCalories,
      'consumed_protein_g': balance.consumedProteinGrams,
      'target_protein_g': balance.targetProteinGrams,
      'remaining_protein_g': balance.remainingProteinGrams,
      'water_liters': balance.waterLiters,
      'water_target_liters': balance.waterGoalLiters,
    };

    if (client == null || user == null) {
      return AiAssistantMockData.buildCoachReply(
        userQuery: messageText,
        balance: balance,
      );
    }

    await client.from('chat_messages').insert(<String, dynamic>{
      'user_id': user.id,
      'sender': 'user',
      'input_mode': isVoice ? 'voice' : 'text',
      'message_text': messageText.trim(),
      'context_snapshot': snapshot,
    });

    final List<Map<String, String>> formattedHistory = history
        .where((AiChatMessage m) => m.text.trim().isNotEmpty)
        .take(8)
        .map(
          (AiChatMessage m) => <String, String>{
            'role': m.sender == ChatSender.user ? 'user' : 'model',
            'text': m.text.trim(),
          },
        )
        .toList(growable: false);

    String replyText = '';
    String modeBadge = 'SEHATI AI Coach';
    try {
      final FunctionResponse fnResp = await client.functions.invoke(
        'ai-coach',
        body: <String, dynamic>{
          'action': 'chat',
          'message': messageText.trim(),
          'language': language,
          'history': formattedHistory,
          'context_snapshot': snapshot,
        },
      );
      final dynamic data = fnResp.data;
      if (data is Map<String, dynamic> && data['reply'] != null) {
        replyText = data['reply'].toString();
        if (data['mode'] == 'gemini') {
          modeBadge = 'SEHATI Gemini Coach';
        }
      }
    } catch (error) {
      debugPrint('Edge ai-coach fallback used: $error');
    }

    AiChatMessage? localTemplate;
    if (replyText.trim().isEmpty) {
      localTemplate = AiAssistantMockData.buildCoachReply(
        userQuery: messageText,
        balance: balance,
      );
      replyText = localTemplate.text;
    }

    final Map<String, dynamic> insertedReply = await client
        .from('chat_messages')
        .insert(<String, dynamic>{
          'user_id': user.id,
          'sender': 'assistant',
          'input_mode': 'text',
          'message_text': replyText,
          'context_snapshot': snapshot,
        })
        .select('id')
        .single();

    return AiChatMessage(
      id: insertedReply['id'].toString(),
      sender: ChatSender.coach,
      coachModeBadge: modeBadge,
      text: replyText,
      timestampLabel: 'Just now',
      metabolicBreakdown: localTemplate?.metabolicBreakdown,
      recipeRecommendation: localTemplate?.recipeRecommendation,
    );
  }

  /// Sends recorded WAV/audio bytes to `ai-coach` (`action: 'stt'`) backed by
  /// Deepgram Speech-to-Text. Returns the recognized transcript, or `null`.
  static Future<String?> transcribeVoiceAudio(
    Uint8List audioBytes, {
    String mimeType = 'audio/wav',
    String language = 'en',
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null || audioBytes.isEmpty) return null;

    try {
      final FunctionResponse fnResp = await client.functions.invoke(
        'ai-coach',
        body: <String, dynamic>{
          'action': 'stt',
          'audio_base64': base64Encode(audioBytes),
          'mime_type': mimeType,
          'language': language,
        },
      );
      final dynamic data = fnResp.data;
      if (data is Map<String, dynamic> && data['transcript'] != null) {
        final String text = data['transcript'].toString().trim();
        return text.isEmpty ? null : text;
      }
    } catch (error) {
      debugPrint('Voice STT skipped: $error');
    }
    return null;
  }

  /// Requests Deepgram Aura TTS MP3 audio from `ai-coach` (`action: 'tts'`).
  static Future<Uint8List?> synthesizeCoachSpeech(String text) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null || text.trim().isEmpty) return null;

    try {
      final FunctionResponse fnResp = await client.functions.invoke(
        'ai-coach',
        body: <String, dynamic>{
          'action': 'tts',
          'text': text.trim(),
        },
      );
      final dynamic data = fnResp.data;
      if (data is Map<String, dynamic> && data['audio_base64'] is String) {
        return base64Decode(data['audio_base64'] as String);
      }
    } catch (error) {
      debugPrint('Voice TTS skipped: $error');
    }
    return null;
  }

  /// Logs a coach-recommended recipe to `public.food_logs`.
  static Future<void> logCoachRecipeToDiary(RecipeRecommendation recipe) async {
    await DailyTrackingRepository.addFoodLog(
      LoggedFoodEntry(
        id: recipe.id,
        name: recipe.title,
        servingText: '1 AI Coach recipe',
        servingGrams: 340,
        baseCalories: recipe.calories,
        baseProteinGrams: recipe.proteinGrams.toDouble(),
        baseCarbsGrams: ((recipe.calories * 0.35) / 4).roundToDouble(),
        baseFatGrams: ((recipe.calories * 0.25) / 9).roundToDouble(),
        mealType: MealType.dinner,
        source: FoodEntrySource.search,
      ),
    );
  }

  // ──────────────────────── Screen 21: Notifications ────────────────────────

  /// Fetches live notifications from `public.notifications`, returning starter
  /// notifications synced with the user's current streak/hydration when empty.
  static Future<List<NotificationItem>> fetchNotifications() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return AiAssistantMockData.initialNotifications();
    }

    try {
      final List<dynamic> rows = await client
          .from('notifications')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(20);

      if (rows.isEmpty) {
        final dash = await DailyTrackingRepository.fetchDashboardState();
        return <NotificationItem>[
          NotificationItem(
            id: 'live_hydration',
            title: 'Hydration Reminder',
            timestampLabel: 'Today',
            category: NotificationCategory.hydration,
            waterCurrentLiters: dash.waterLoggedLiters,
            waterGoalLiters: dash.waterGoalLiters,
            badgeLabel: '${dash.waterLoggedLiters.toStringAsFixed(1)}L / ${dash.waterGoalLiters.toStringAsFixed(1)}L',
          ),
          NotificationItem(
            id: 'live_dinner',
            title: 'Log Your Next Meal',
            timestampLabel: 'Today',
            category: NotificationCategory.mealReminder,
            targetKcal: dash.calorieGoal,
            consumedKcal: dash.caloriesConsumed,
            remainingKcal: dash.caloriesRemaining,
            streakDays: dash.streakDays,
            badgeLabel: '${dash.caloriesRemaining} kcal left',
          ),
        ];
      }

      return rows.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
        final String catStr = (row['category'] as String?) ?? 'ai_insight';
        final NotificationCategory category = switch (catStr) {
          'meal_reminder' => NotificationCategory.mealReminder,
          'hydration' => NotificationCategory.hydration,
          _ => NotificationCategory.aiInsight,
        };
        final DateTime? created =
            DateTime.tryParse((row['created_at'] as String?) ?? '')?.toLocal();

        return NotificationItem(
          id: row['id'].toString(),
          title: (row['title'] as String?) ?? 'SEHATI Reminder',
          timestampLabel: created != null ? _formatTime(created) : 'Recent',
          category: category,
          isUnread: !((row['is_read'] as bool?) ?? false),
          isSnoozed: (row['is_snoozed'] as bool?) ?? false,
          insightSummary: row['body'] as String?,
        );
      }).toList();
    } catch (error) {
      debugPrint('Failed to fetch notifications: $error');
      return AiAssistantMockData.initialNotifications();
    }
  }

  /// Marks all user notifications as read in `public.notifications`.
  static Future<void> markAllNotificationsRead() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) return;

    await client
        .from('notifications')
        .update(<String, dynamic>{'is_read': true})
        .eq('user_id', user.id)
        .eq('is_read', false);
  }

  /// Updates read / snooze flags for a single `public.notifications` row.
  static Future<void> updateNotificationState(
    String id, {
    bool? isRead,
    bool? isSnoozed,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final int? dbId = int.tryParse(id);
    if (client == null || dbId == null) return;

    await client.from('notifications').update(<String, dynamic>{
      'is_read': ?isRead,
      'is_snoozed': ?isSnoozed,
    }).eq('id', dbId);
  }

  static PlannedMeal _templateMealFor(MealSlotType slot) {
    final List<PlannedMeal> dayMeals =
        NutritionPlannerMockData.createInitialMealPlanDays().first.meals;
    for (final PlannedMeal meal in dayMeals) {
      if (meal.slotType == slot) return meal;
    }
    return dayMeals.first;
  }

  static String _slotToDb(MealSlotType slot) => switch (slot) {
        MealSlotType.breakfast => 'breakfast',
        MealSlotType.lunch => 'lunch',
        MealSlotType.snack => 'snack',
        MealSlotType.dinner => 'dinner',
      };

  static MealSlotType _slotFromDb(String? value) => switch (value) {
        'breakfast' => MealSlotType.breakfast,
        'snack' => MealSlotType.snack,
        'dinner' => MealSlotType.dinner,
        _ => MealSlotType.lunch,
      };

  static String _slotLabel(MealSlotType slot) => switch (slot) {
        MealSlotType.breakfast => 'Breakfast',
        MealSlotType.lunch => 'Lunch',
        MealSlotType.snack => 'Snack',
        MealSlotType.dinner => 'Dinner',
      };

  static MealType _diarySlotFromPlanner(MealSlotType slot) => switch (slot) {
        MealSlotType.breakfast => MealType.breakfast,
        MealSlotType.lunch => MealType.lunch,
        MealSlotType.snack => MealType.snack,
        MealSlotType.dinner => MealType.dinner,
      };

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
