import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';

/// Input feature vector matching the 21 raw columns trained in
/// `weight_model.joblib` (`HistGradientBoostingRegressor`).
@immutable
class WeightPredictionFeatures {
  const WeightPredictionFeatures({
    required this.age,
    required this.biologicalSex,
    required this.heightCm,
    required this.activityLevel,
    required this.currentWeightKg,
    required this.weightAvg7dKg,
    required this.weightTrend7dKg,
    required this.targetWeightKg,
    required this.dailyCalorieTarget,
    required this.maintenanceTdeeKcal,
    required this.calorieDeficitKcal,
    required this.loggedDaysCount,
    required this.avgDailyCalories,
    required this.avgProteinG,
    required this.avgCarbsG,
    required this.avgFatG,
    required this.avgBurnedCalories,
    required this.avgActiveMinutes,
    required this.avgSteps,
    required this.dailyDeficitKcal,
  });

  final double age;
  final String biologicalSex;
  final double heightCm;
  final String activityLevel;
  final double currentWeightKg;
  final double weightAvg7dKg;
  final double? weightTrend7dKg;
  final double targetWeightKg;
  final double dailyCalorieTarget;
  final double maintenanceTdeeKcal;
  final double calorieDeficitKcal;
  final double loggedDaysCount;
  final double avgDailyCalories;
  final double avgProteinG;
  final double avgCarbsG;
  final double avgFatG;
  final double avgBurnedCalories;
  final double avgActiveMinutes;
  final double avgSteps;
  final double dailyDeficitKcal;

  /// Normalizes app `user_profiles.gender` values to model categories (`male`/`female`).
  static String normalizeBiologicalSex(String? raw) {
    final String lower = (raw ?? '').trim().toLowerCase();
    if (lower.startsWith('m')) return 'male';
    return 'female';
  }

  /// Maps app `user_profiles.activity_level` IDs (`sedentary`, `light`,
  /// `moderate`, `very`) to the trained model categories.
  static String normalizeActivityLevel(String? raw) {
    final String lower = (raw ?? '').trim().toLowerCase();
    return switch (lower) {
      'sedentary' => 'sedentary',
      'light' || 'lightly_active' => 'lightly_active',
      'moderate' || 'moderately_active' => 'moderately_active',
      'active' => 'active',
      'very' || 'very_active' => 'very_active',
      _ => 'lightly_active',
    };
  }

  /// Returns a copy with an overridden daily deficit (e.g. from Screen 18 slider).
  WeightPredictionFeatures withDeficitOverride(int deficitKcal) {
    final double absDeficit = deficitKcal.abs().toDouble();
    final bool isLoss = targetWeightKg <= currentWeightKg;
    final double signedDeficit = isLoss ? absDeficit : -absDeficit;
    final double updatedTargetCalories =
        (maintenanceTdeeKcal - signedDeficit).clamp(1100.0, 4500.0);
    return WeightPredictionFeatures(
      age: age,
      biologicalSex: biologicalSex,
      heightCm: heightCm,
      activityLevel: activityLevel,
      currentWeightKg: currentWeightKg,
      weightAvg7dKg: weightAvg7dKg,
      weightTrend7dKg: weightTrend7dKg,
      targetWeightKg: targetWeightKg,
      dailyCalorieTarget: updatedTargetCalories,
      maintenanceTdeeKcal: maintenanceTdeeKcal,
      calorieDeficitKcal: signedDeficit,
      loggedDaysCount: loggedDaysCount,
      avgDailyCalories: loggedDaysCount > 0
          ? avgDailyCalories
          : updatedTargetCalories,
      avgProteinG: avgProteinG,
      avgCarbsG: avgCarbsG,
      avgFatG: avgFatG,
      avgBurnedCalories: avgBurnedCalories,
      avgActiveMinutes: avgActiveMinutes,
      avgSteps: avgSteps,
      dailyDeficitKcal: loggedDaysCount > 0 ? dailyDeficitKcal : signedDeficit,
    );
  }

  /// Looks up a numeric feature value by training column name.
  double numericValue(String column, int horizonDays) {
    return switch (column) {
      'age' => age,
      'height_cm' => heightCm,
      'current_weight_kg' => currentWeightKg,
      'weight_avg_7d_kg' => weightAvg7dKg,
      'weight_trend_7d_kg' => weightTrend7dKg ?? double.nan,
      'horizon_days' => horizonDays.toDouble(),
      'target_weight_kg' => targetWeightKg,
      'daily_calorie_target' => dailyCalorieTarget,
      'maintenance_tdee_kcal' => maintenanceTdeeKcal,
      'calorie_deficit_kcal' => calorieDeficitKcal,
      'logged_days_count' => loggedDaysCount,
      'avg_daily_calories' => avgDailyCalories,
      'avg_protein_g' => avgProteinG,
      'avg_carbs_g' => avgCarbsG,
      'avg_fat_g' => avgFatG,
      'avg_burned_calories' => avgBurnedCalories,
      'avg_active_minutes' => avgActiveMinutes,
      'avg_steps' => avgSteps,
      'daily_deficit_kcal' => dailyDeficitKcal,
      _ => double.nan,
    };
  }

  /// Looks up a categorical feature value by training column name.
  String categoricalValue(String column) {
    return switch (column) {
      'biological_sex' => normalizeBiologicalSex(biologicalSex),
      'activity_level' => normalizeActivityLevel(activityLevel),
      _ => '',
    };
  }
}

/// Single trajectory point for weekly weight forecasts.
@immutable
class WeightTrajectoryPoint {
  const WeightTrajectoryPoint({
    required this.week,
    required this.horizonDays,
    required this.deltaKg,
    required this.weightKg,
  });

  final int week;
  final int horizonDays;
  final double deltaKg;
  final double weightKg;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'week': week,
        'horizon_days': horizonDays,
        'delta_kg': double.parse(deltaKg.toStringAsFixed(2)),
        'weight_kg': double.parse(weightKg.toStringAsFixed(1)),
      };
}

/// Output produced by [OnDeviceWeightPredictor].
@immutable
class WeightForecastResult {
  const WeightForecastResult({
    required this.horizonDays,
    required this.predictedDeltaKg,
    required this.predictedWeightKg,
    required this.weeklyRateKg,
    required this.uncertaintyMarginKg,
    required this.trajectoryPoints,
    required this.modelVersion,
    required this.isOnDeviceMl,
  });

  final int horizonDays;
  final double predictedDeltaKg;
  final double predictedWeightKg;

  /// Signed predicted weekly change (`kg/week`; negative means weight loss).
  final double weeklyRateKg;
  final double uncertaintyMarginKg;
  final List<WeightTrajectoryPoint> trajectoryPoints;
  final String modelVersion;
  final bool isOnDeviceMl;
}

/// Parsed preprocessing parameters exported from `ColumnTransformer`.
@immutable
class WeightModelMeta {
  const WeightModelMeta({
    required this.modelVersion,
    required this.transformedDim,
    required this.numericFeatures,
    required this.numericMedians,
    required this.numericMeans,
    required this.numericScales,
    required this.categoricalFeatures,
    required this.categoricalMostFrequent,
    required this.categoricalCategories,
  });

  final String modelVersion;
  final int transformedDim;
  final List<String> numericFeatures;
  final List<double> numericMedians;
  final List<double> numericMeans;
  final List<double> numericScales;
  final List<String> categoricalFeatures;
  final List<String> categoricalMostFrequent;
  final List<List<String>> categoricalCategories;

  factory WeightModelMeta.fromJson(Map<String, dynamic> json) {
    return WeightModelMeta(
      modelVersion:
          (json['model_version'] as String?) ?? 'sehati-hgb-weight-onnx-v1',
      transformedDim: (json['transformed_dim'] as num).toInt(),
      numericFeatures: (json['numeric_features'] as List<dynamic>)
          .map((dynamic e) => e.toString())
          .toList(growable: false),
      numericMedians: (json['numeric_medians'] as List<dynamic>)
          .map((dynamic e) => (e as num).toDouble())
          .toList(growable: false),
      numericMeans: (json['numeric_means'] as List<dynamic>)
          .map((dynamic e) => (e as num).toDouble())
          .toList(growable: false),
      numericScales: (json['numeric_scales'] as List<dynamic>)
          .map((dynamic e) => (e as num).toDouble())
          .toList(growable: false),
      categoricalFeatures: (json['categorical_features'] as List<dynamic>)
          .map((dynamic e) => e.toString())
          .toList(growable: false),
      categoricalMostFrequent:
          (json['categorical_most_frequent'] as List<dynamic>)
              .map((dynamic e) => e.toString())
              .toList(growable: false),
      categoricalCategories: (json['categorical_categories'] as List<dynamic>)
          .map(
            (dynamic group) => (group as List<dynamic>)
                .map((dynamic item) => item.toString())
                .toList(growable: false),
          )
          .toList(growable: false),
    );
  }

  /// Transforms one feature vector per horizon in [horizons] into a flat
  /// `[horizons.length, transformedDim]` Float32 tensor matching scikit-learn's
  /// `ColumnTransformer` (`SimpleImputer` + `StandardScaler` + `OneHotEncoder`).
  Float32List transformBatch(
    WeightPredictionFeatures features,
    List<int> horizons,
  ) {
    final Float32List out = Float32List(horizons.length * transformedDim);

    for (int rowIdx = 0; rowIdx < horizons.length; rowIdx++) {
      final int horizon = horizons[rowIdx];
      int offset = rowIdx * transformedDim;

      for (int i = 0; i < numericFeatures.length; i++) {
        final double raw = features.numericValue(numericFeatures[i], horizon);
        final double imputed = raw.isNaN || raw.isInfinite
            ? numericMedians[i]
            : raw;
        final double scale = numericScales[i] != 0.0 ? numericScales[i] : 1.0;
        out[offset++] = (imputed - numericMeans[i]) / scale;
      }

      for (int i = 0; i < categoricalFeatures.length; i++) {
        final String raw = features.categoricalValue(categoricalFeatures[i]);
        final String resolved =
            raw.isEmpty ? categoricalMostFrequent[i] : raw;
        final List<String> cats = categoricalCategories[i];
        for (int c = 0; c < cats.length; c++) {
          out[offset++] = resolved == cats[c] ? 1.0 : 0.0;
        }
      }
    }

    return out;
  }
}

/// On-device ML weight-trajectory predictor backed by `weight_model.onnx`
/// (`HistGradientBoostingRegressor` exported via `skl2onnx`).
abstract final class OnDeviceWeightPredictor {
  static const String modelAssetPath = 'assets/models/weight_model.onnx';
  static const String metaAssetPath = 'assets/models/weight_model_meta.json';
  static const String modelVersion = 'sehati-hgb-weight-onnx-v1';
  static const List<int> defaultHorizons = <int>[7, 14, 21, 28];

  static Future<OrtSession>? _sessionFuture;
  static Future<WeightModelMeta>? _metaFuture;

  /// Pre-loads the ONNX session and feature schema metadata.
  static Future<void> warmUp() async {
    try {
      await Future.wait<void>(<Future<void>>[
        _getMeta(),
        _getSession(),
      ]);
    } catch (error) {
      debugPrint('OnDeviceWeightPredictor warmUp skipped: $error');
    }
  }

  /// Releases the cached ONNX session if loaded.
  static Future<void> dispose() async {
    final Future<OrtSession>? pending = _sessionFuture;
    _sessionFuture = null;
    if (pending == null) return;
    try {
      final OrtSession session = await pending;
      await session.close();
    } catch (_) {}
  }

  /// Runs a batched ONNX inference across [horizons] (`[7, 14, 21, 28]` days)
  /// and builds a complete [WeightForecastResult].
  ///
  /// Returns `null` when native ONNX Runtime is unavailable (e.g. unit tests)
  /// so callers can cleanly fall back to Edge Function / calibrated equation.
  static Future<WeightForecastResult?> predictTrajectory(
    WeightPredictionFeatures features, {
    List<int> horizons = defaultHorizons,
  }) async {
    if (horizons.isEmpty) return null;

    try {
      final (WeightModelMeta meta, OrtSession session) = await (
        _getMeta(),
        _getSession(),
      ).wait;

      final Float32List batchTensor = meta.transformBatch(features, horizons);
      final String inputName = session.inputNames.isNotEmpty
          ? session.inputNames.first
          : 'float_input';
      final OrtValue inputOrt = await OrtValue.fromList(
        batchTensor,
        <int>[horizons.length, meta.transformedDim],
      );

      Map<String, OrtValue> outputs = const <String, OrtValue>{};
      try {
        outputs = await session.run(<String, OrtValue>{inputName: inputOrt});
        if (outputs.isEmpty) return null;

        final String outputName = session.outputNames.isNotEmpty &&
                outputs.containsKey(session.outputNames.first)
            ? session.outputNames.first
            : outputs.keys.first;
        final OrtValue? outputTensor = outputs[outputName];
        if (outputTensor == null) return null;

        final List<dynamic> rawDeltas = await outputTensor.asFlattenedList();
        if (rawDeltas.length < horizons.length) return null;

        final List<double> deltas = rawDeltas
            .take(horizons.length)
            .map((dynamic v) => (v as num).toDouble())
            .toList(growable: false);

        return buildForecastFromDeltas(
          currentWeightKg: features.currentWeightKg,
          horizons: horizons,
          predictedDeltas: deltas,
          modelVersion: meta.modelVersion,
          isOnDeviceMl: true,
        );
      } finally {
        await inputOrt.dispose();
        for (final OrtValue value in outputs.values) {
          await value.dispose();
        }
      }
    } catch (error) {
      debugPrint('On-device weight prediction skipped: $error');
      return null;
    }
  }

  /// Converts predicted weight deltas for [horizons] into [WeightForecastResult].
  static WeightForecastResult buildForecastFromDeltas({
    required double currentWeightKg,
    required List<int> horizons,
    required List<double> predictedDeltas,
    String modelVersion = modelVersion,
    bool isOnDeviceMl = true,
  }) {
    final List<WeightTrajectoryPoint> points = <WeightTrajectoryPoint>[
      WeightTrajectoryPoint(
        week: 0,
        horizonDays: 0,
        deltaKg: 0.0,
        weightKg: double.parse(currentWeightKg.toStringAsFixed(1)),
      ),
    ];

    for (int i = 0; i < horizons.length; i++) {
      final int days = horizons[i];
      final double delta = predictedDeltas[i];
      final double weight = (currentWeightKg + delta).clamp(25.0, 350.0);
      points.add(
        WeightTrajectoryPoint(
          week: (days / 7).round(),
          horizonDays: days,
          deltaKg: delta,
          weightKg: double.parse(weight.toStringAsFixed(1)),
        ),
      );
    }

    final int finalHorizon = horizons.last;
    final double finalDelta = predictedDeltas.last;
    final double finalWeight =
        double.parse((currentWeightKg + finalDelta).clamp(25.0, 350.0).toStringAsFixed(1));
    final double weeksCount = (finalHorizon / 7.0).clamp(1.0, 52.0);
    final double weeklyRate = finalDelta / weeksCount;

    return WeightForecastResult(
      horizonDays: finalHorizon,
      predictedDeltaKg: double.parse(finalDelta.toStringAsFixed(2)),
      predictedWeightKg: finalWeight,
      weeklyRateKg: double.parse(weeklyRate.toStringAsFixed(2)),
      uncertaintyMarginKg: 0.35,
      trajectoryPoints: points,
      modelVersion: modelVersion,
      isOnDeviceMl: isOnDeviceMl,
    );
  }

  static Future<WeightModelMeta> _getMeta() {
    return _metaFuture ??= _loadMeta();
  }

  static Future<WeightModelMeta> _loadMeta() async {
    final String raw = await rootBundle.loadString(metaAssetPath);
    final dynamic decoded = jsonDecode(raw);
    return WeightModelMeta.fromJson(decoded as Map<String, dynamic>);
  }

  static Future<OrtSession> _getSession() {
    final Future<OrtSession>? existing = _sessionFuture;
    if (existing != null) return existing;

    final Future<OrtSession> created = OnnxRuntime().createSessionFromAsset(
      modelAssetPath,
    );
    _sessionFuture = created.catchError((Object error, StackTrace _) {
      _sessionFuture = null;
      throw error;
    });
    return _sessionFuture!;
  }
}
