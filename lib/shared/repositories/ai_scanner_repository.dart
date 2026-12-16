import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_service.dart';
import '../../core/theme/app_colors.dart';
import '../../features/food_diary/data/food_diary_models.dart';
import '../../features/food_scanner/data/egyptian_food_catalog.dart';
import '../../features/food_scanner/data/food_analysis_mock_data.dart';
import '../../features/food_scanner/services/on_device_food_classifier.dart';
import 'daily_sync_notifier.dart';
import 'daily_tracking_repository.dart';

/// Repository backing Screens 10–11:
/// - Uploads captured meal photos to Supabase Storage (`food-scans`)
/// - Invokes `food-analyze` Edge Function (with calibrated fallback)
/// - Persists `ai_scan_sessions`, user corrections, `food_logs` (`ai_scan`),
///   and inaccurate-result flags (`user_reports`).
abstract final class AiScannerRepository {
  static const String bucketName = 'food-scans';

  /// Uploads captured photo bytes to `food-scans/{uid}/scan_<ts>.jpg` and
  /// returns the storage path, or `null` if unavailable/unauthenticated.
  static Future<String?> uploadScanImage(
    Uint8List imageBytes, {
    String extension = 'jpg',
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) return null;

    final String cleanExt =
        extension.toLowerCase().replaceAll('.', '').isEmpty
            ? 'jpg'
            : extension.toLowerCase().replaceAll('.', '');
    final String storagePath =
        '${user.id}/scan_${DateTime.now().millisecondsSinceEpoch}.$cleanExt';

    try {
      await client.storage.from(bucketName).uploadBinary(
            storagePath,
            imageBytes,
            fileOptions: FileOptions(
              contentType: cleanExt == 'png' ? 'image/png' : 'image/jpeg',
              upsert: true,
            ),
          );
      return storagePath;
    } catch (error) {
      debugPrint('Food scan upload skipped: $error');
      return null;
    }
  }

  /// Creates an `ai_scan_sessions` row in Supabase using the on-device
  /// EfficientNet-B0 ONNX classifier when [capturedImageBytes] is present
  /// (resolving nutrition from `public.meals` by `model_label`, with Edge
  /// Function / offline catalog fallback).
  static Future<FoodAnalysisResult> analyzeAndRecordScan({
    FoodAnalysisResult? presetResult,
    Uint8List? capturedImageBytes,
    String? presetHint,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;

    FoodAnalysisResult baseResult =
        presetResult ?? FoodAnalysisMockData.defaultAnalysisResult;
    String? storagePath;
    bool classifiedOnDevice = false;

    if (capturedImageBytes != null) {
      final FoodClassificationResult? prediction =
          await OnDeviceFoodClassifier.classify(capturedImageBytes);

      if (prediction != null) {
        classifiedOnDevice = true;
        Map<String, dynamic>? mealRow;
        if (client != null) {
          try {
            mealRow = await client
                .from('meals')
                .select()
                .eq('model_label', prediction.modelLabel)
                .maybeSingle();
          } catch (error) {
            debugPrint('Supabase meals lookup skipped: $error');
          }
        }

        baseResult = EgyptianFoodCatalog.buildResult(
          fallbackTemplate: baseResult,
          modelLabel: prediction.modelLabel,
          confidence: prediction.confidence,
          modelVersion: prediction.modelVersion,
          supabaseMealRow: mealRow,
        );
      }
    }

    if (capturedImageBytes != null && client != null && user != null) {
      storagePath = await uploadScanImage(capturedImageBytes);
      if (!classifiedOnDevice) {
        try {
          final FunctionResponse fnResp = await client.functions.invoke(
            'food-analyze',
            body: <String, dynamic>{
              'image_path': ?storagePath,
              'preset_hint': ?presetHint,
            },
          );
          final dynamic data = fnResp.data;
          if (data is Map<String, dynamic> && data['detected_title'] != null) {
            final List<DetectedIngredient> parsedIngredients =
                _parseIngredients(data['ingredients']);
            baseResult = baseResult.copyWith(
              mealTitle: data['detected_title'].toString(),
              confidencePercent:
                  ((_asDouble(data['confidence_score']) ?? 0.86) * 100).round(),
              visionModelVersion:
                  (data['model_version'] as String?) ?? 'SEHATI Vision Core',
              baseGrams: _asInt(data['estimated_grams']) ?? baseResult.baseGrams,
              baseCalories: _asInt(data['calories']) ?? baseResult.baseCalories,
              baseProteinGrams:
                  _asInt(data['protein_g']) ?? baseResult.baseProteinGrams,
              baseCarbsGrams:
                  _asInt(data['carbs_g']) ?? baseResult.baseCarbsGrams,
              baseFatGrams: _asInt(data['fat_g']) ?? baseResult.baseFatGrams,
              ingredients: parsedIngredients.isNotEmpty
                  ? parsedIngredients
                  : baseResult.ingredients,
            );
          }
        } catch (error) {
          debugPrint('Edge food-analyze fallback used: $error');
        }
      }
    }

    if (client == null || user == null) {
      return baseResult.copyWith(
        capturedImageBytes: capturedImageBytes,
        uploadedImageUrl: storagePath,
      );
    }

    try {
      final int dailyGoal = await _fetchActiveCalorieGoal(client, user.id);
      final Map<String, dynamic> inserted = await client
          .from('ai_scan_sessions')
          .insert(<String, dynamic>{
            'user_id': user.id,
            'image_url': ?storagePath,
            'model_version': baseResult.visionModelVersion,
            'detected_title': baseResult.mealTitle,
            'confidence_score': double.parse(
              (baseResult.confidencePercent / 100.0).toStringAsFixed(2),
            ),
            'estimated_grams': baseResult.baseGrams,
            'calories': baseResult.baseCalories,
            'protein_g': baseResult.baseProteinGrams,
            'carbs_g': baseResult.baseCarbsGrams,
            'fat_g': baseResult.baseFatGrams,
            'detected_ingredients': baseResult.ingredients
                .map(
                  (DetectedIngredient e) => <String, dynamic>{
                    'name': e.name,
                    'grams': e.grams,
                    'calories': e.calories,
                    'protein_g': e.proteinGrams,
                    'carbs_g': e.carbsGrams,
                    'fat_g': e.fatGrams,
                  },
                )
                .toList(),
            'user_corrected': false,
            'status': 'completed',
          })
          .select('id')
          .single();

      return baseResult.copyWith(
        scanSessionId: _asInt(inserted['id']),
        dailyCalorieGoal: dailyGoal,
        capturedImageBytes: capturedImageBytes,
        uploadedImageUrl: storagePath,
      );
    } catch (error) {
      debugPrint('Failed to persist ai_scan_sessions: $error');
      return baseResult.copyWith(
        capturedImageBytes: capturedImageBytes,
        uploadedImageUrl: storagePath,
      );
    }
  }

  /// Logs an analyzed (and optionally user-adjusted) meal into `public.food_logs`
  /// (`source_type = 'ai_scan'`), updating `ai_scan_sessions` if modified.
  static Future<void> logAnalysisResultToDiary(
    FoodAnalysisResult result,
  ) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) return;

    if (result.scanSessionId != null) {
      try {
        await client.from('ai_scan_sessions').update(<String, dynamic>{
          'user_corrected': true,
          'corrected_payload': <String, dynamic>{
            'meal_title': result.mealTitle,
            'grams': result.baseGrams,
            'calories': result.baseCalories,
            'protein_g': result.baseProteinGrams,
            'carbs_g': result.baseCarbsGrams,
            'fat_g': result.baseFatGrams,
          },
        }).eq('id', result.scanSessionId!);
      } catch (error) {
        debugPrint('Scan correction update skipped: $error');
      }
    }

    final MealType slot = _mealTypeFromLabel(result.mealTimeLabel);
    await client.from('food_logs').insert(<String, dynamic>{
      'user_id': user.id,
      'logged_date': DailyTrackingRepository.isoDate(DateTime.now()),
      'meal_type': _mealTypeToDb(slot),
      'source_type': 'ai_scan',
      if (result.scanSessionId != null) 'ai_scan_id': result.scanSessionId,
      'custom_name': result.mealTitle,
      'portion_factor': 1.0,
      'grams': result.baseGrams.toDouble(),
      'calories': result.baseCalories,
      'protein_g': result.baseProteinGrams.toDouble(),
      'carbs_g': result.baseCarbsGrams.toDouble(),
      'fat_g': result.baseFatGrams.toDouble(),
    });

    DailySyncNotifier.instance.notifyFoodChanged();
  }

  /// Reports an inaccurate AI recognition result into `public.user_reports`.
  static Future<void> reportInaccurateAnalysis({
    required FoodAnalysisResult result,
    required String description,
    String? expectedMealName,
    int? expectedCalories,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) return;

    await client.from('user_reports').insert(<String, dynamic>{
      'reporter_user_id': user.id,
      'report_type': 'ai_food_inaccuracy',
      'severity': 'medium',
      'target_entity': 'ai_scan_sessions',
      if (result.scanSessionId != null) ...<String, dynamic>{
        'target_id': result.scanSessionId.toString(),
        'ai_scan_id': result.scanSessionId,
      },
      'description': description.trim(),
      if (expectedMealName != null || expectedCalories != null)
        'expected_values': <String, dynamic>{
          if (expectedMealName != null && expectedMealName.trim().isNotEmpty)
            'meal_title': expectedMealName.trim(),
          'calories': ?expectedCalories,
        },
      'status': 'pending',
    });
  }

  static Future<int> _fetchActiveCalorieGoal(
    SupabaseClient client,
    String userId,
  ) async {
    try {
      final Map<String, dynamic>? goalRow = await client
          .from('user_goals')
          .select('daily_calorie_target')
          .eq('user_id', userId)
          .eq('is_active', true)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      return _asInt(goalRow?['daily_calorie_target']) ?? 2000;
    } catch (_) {
      return 2000;
    }
  }

  static List<DetectedIngredient> _parseIngredients(dynamic raw) {
    if (raw is! List<dynamic>) return const <DetectedIngredient>[];
    final List<DetectedIngredient> out = <DetectedIngredient>[];
    for (int i = 0; i < raw.length; i++) {
      final dynamic item = raw[i];
      if (item is Map<String, dynamic>) {
        out.add(
          DetectedIngredient(
            id: 'ing_$i',
            name: (item['name'] as String?) ?? 'Ingredient ${i + 1}',
            grams: _asInt(item['grams']) ?? 100,
            calories: _asInt(item['calories']) ?? 120,
            proteinGrams: _asInt(item['protein_g']) ?? 8,
            carbsGrams: _asInt(item['carbs_g']) ?? 10,
            fatGrams: _asInt(item['fat_g']) ?? 4,
            icon: Icons.restaurant_rounded,
            iconColor: AppColors.primary,
            iconBackgroundColor: AppColors.primaryContainer,
          ),
        );
      }
    }
    return out;
  }

  static MealType _mealTypeFromLabel(String label) {
    final String lower = label.toLowerCase();
    if (lower.contains('breakfast')) return MealType.breakfast;
    if (lower.contains('snack')) return MealType.snack;
    if (lower.contains('dinner')) return MealType.dinner;
    return MealType.lunch;
  }

  static String _mealTypeToDb(MealType slot) => switch (slot) {
        MealType.breakfast => 'breakfast',
        MealType.lunch => 'lunch',
        MealType.snack => 'snack',
        MealType.dinner => 'dinner',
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
}
