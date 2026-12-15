import 'dart:convert';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:image/image.dart' as img;

/// Single ranked food recognition candidate from [OnDeviceFoodClassifier].
@immutable
class FoodClassCandidate {
  const FoodClassCandidate({
    required this.modelLabel,
    required this.confidence,
  });

  final String modelLabel;
  final double confidence;
}

/// Top prediction plus top-k candidates from the on-device EfficientNet-B0 model.
@immutable
class FoodClassificationResult {
  const FoodClassificationResult({
    required this.modelLabel,
    required this.confidence,
    required this.candidates,
    required this.modelVersion,
  });

  final String modelLabel;
  final double confidence;
  final List<FoodClassCandidate> candidates;
  final String modelVersion;
}

/// On-device Egyptian food image classifier backed by `food_model.onnx`
/// (EfficientNet-B0, 24 classes) using `flutter_onnxruntime`.
///
/// Image preprocessing replicates the training / evaluation pipeline:
/// 1. EXIF bake + RGB decode
/// 2. Resize shorter edge to `256` (bilinear)
/// 3. Center crop `224 x 224`
/// 4. NCHW Float32 normalization with ImageNet mean/std
abstract final class OnDeviceFoodClassifier {
  static const String modelAssetPath = 'assets/models/food_model.onnx';
  static const String classesAssetPath = 'assets/models/classes.json';
  static const String modelVersion = 'sehati-efficientnet-b0-onnx-v1';

  static const int resizeTarget = 256;
  static const int cropSize = 224;
  static const List<double> imageNetMean = <double>[0.485, 0.456, 0.406];
  static const List<double> imageNetStd = <double>[0.229, 0.224, 0.225];

  static Future<OrtSession>? _sessionFuture;
  static Future<List<String>>? _classesFuture;

  /// Pre-loads the ONNX session and class list so the first scan is instant.
  static Future<void> warmUp() async {
    try {
      await Future.wait<void>(<Future<void>>[
        _getClasses(),
        _getSession(),
      ]);
    } catch (error) {
      debugPrint('OnDeviceFoodClassifier warmUp skipped: $error');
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

  /// Classifies raw encoded image bytes (`JPG` / `PNG` / `WebP`) on-device.
  ///
  /// Returns `null` cleanly if decoding fails or ONNX Runtime is unavailable in
  /// the current host environment (e.g. unit/widget tests).
  static Future<FoodClassificationResult?> classify(
    Uint8List imageBytes,
  ) async {
    if (imageBytes.isEmpty) return null;

    try {
      final (List<String> classes, OrtSession session) = await (
        _getClasses(),
        _getSession(),
      ).wait;

      if (classes.isEmpty) return null;

      final Float32List? inputTensorData = await Isolate.run<Float32List?>(
        () => preprocessImageToNchwFloat32(imageBytes),
      );
      if (inputTensorData == null) return null;

      final String inputName =
          session.inputNames.isNotEmpty ? session.inputNames.first : 'input';
      final OrtValue inputTensor = await OrtValue.fromList(
        inputTensorData,
        const <int>[1, 3, cropSize, cropSize],
      );

      Map<String, OrtValue> outputs = const <String, OrtValue>{};
      try {
        outputs = await session.run(<String, OrtValue>{inputName: inputTensor});
        if (outputs.isEmpty) return null;

        final String outputName = session.outputNames.isNotEmpty &&
                outputs.containsKey(session.outputNames.first)
            ? session.outputNames.first
            : outputs.keys.first;
        final OrtValue? outputTensor = outputs[outputName];
        if (outputTensor == null) return null;

        final List<dynamic> rawLogits = await outputTensor.asFlattenedList();
        final List<double> logits = rawLogits
            .map((dynamic v) => (v as num).toDouble())
            .toList(growable: false);
        if (logits.length < classes.length) return null;

        final List<FoodClassCandidate> ranked = rankCandidatesFromLogits(
          logits: logits.sublist(0, classes.length),
          classes: classes,
          topK: 3,
        );
        if (ranked.isEmpty) return null;

        return FoodClassificationResult(
          modelLabel: ranked.first.modelLabel,
          confidence: ranked.first.confidence,
          candidates: ranked,
          modelVersion: modelVersion,
        );
      } finally {
        await inputTensor.dispose();
        for (final OrtValue value in outputs.values) {
          await value.dispose();
        }
      }
    } catch (error) {
      debugPrint('On-device food classification skipped: $error');
      return null;
    }
  }

  /// Pure-Dart preprocessing exposed for unit testing:
  /// EXIF orient -> Resize shorter side to 256 -> CenterCrop 224x224 ->
  /// Float32 NCHW normalized with ImageNet mean & std.
  static Float32List? preprocessImageToNchwFloat32(Uint8List imageBytes) {
    final img.Image? decoded = img.decodeImage(imageBytes);
    if (decoded == null) return null;

    final img.Image oriented = img.bakeOrientation(decoded);
    final int srcW = oriented.width;
    final int srcH = oriented.height;
    if (srcW <= 0 || srcH <= 0) return null;

    final int resizedW;
    final int resizedH;
    if (srcW <= srcH) {
      resizedW = resizeTarget;
      resizedH = math.max(resizeTarget, (srcH * resizeTarget / srcW).round());
    } else {
      resizedH = resizeTarget;
      resizedW = math.max(resizeTarget, (srcW * resizeTarget / srcH).round());
    }

    final img.Image resized = img.copyResize(
      oriented,
      width: resizedW,
      height: resizedH,
      interpolation: img.Interpolation.linear,
    );

    final int cropX = ((resized.width - cropSize) / 2).round().clamp(
          0,
          math.max(0, resized.width - cropSize),
        );
    final int cropY = ((resized.height - cropSize) / 2).round().clamp(
          0,
          math.max(0, resized.height - cropSize),
        );

    final img.Image cropped = img.copyCrop(
      resized,
      x: cropX,
      y: cropY,
      width: cropSize,
      height: cropSize,
    );

    const int planeSize = cropSize * cropSize;
    final Float32List tensor = Float32List(3 * planeSize);

    final double meanR = imageNetMean[0];
    final double meanG = imageNetMean[1];
    final double meanB = imageNetMean[2];
    final double stdR = imageNetStd[0];
    final double stdG = imageNetStd[1];
    final double stdB = imageNetStd[2];

    for (int y = 0; y < cropSize; y++) {
      final int rowOffset = y * cropSize;
      for (int x = 0; x < cropSize; x++) {
        final img.Pixel pixel = cropped.getPixel(x, y);
        final int idx = rowOffset + x;
        tensor[idx] = (pixel.rNormalized - meanR) / stdR;
        tensor[planeSize + idx] = (pixel.gNormalized - meanG) / stdG;
        tensor[(2 * planeSize) + idx] = (pixel.bNormalized - meanB) / stdB;
      }
    }

    return tensor;
  }

  /// Computes numerically stable softmax probabilities from raw model logits.
  static List<double> softmax(List<double> logits) {
    if (logits.isEmpty) return const <double>[];
    final double maxLogit = logits.reduce(math.max);
    final List<double> exps = List<double>.filled(logits.length, 0.0);
    double sum = 0.0;
    for (int i = 0; i < logits.length; i++) {
      final double e = math.exp(logits[i] - maxLogit);
      exps[i] = e;
      sum += e;
    }
    if (sum <= 0.0) {
      return List<double>.filled(logits.length, 1.0 / logits.length);
    }
    return List<double>.generate(
      logits.length,
      (int i) => exps[i] / sum,
      growable: false,
    );
  }

  /// Converts logits and ordered class labels into ranked [FoodClassCandidate]s.
  static List<FoodClassCandidate> rankCandidatesFromLogits({
    required List<double> logits,
    required List<String> classes,
    int topK = 3,
  }) {
    if (logits.isEmpty || classes.isEmpty) return const <FoodClassCandidate>[];
    final int count = math.min(logits.length, classes.length);
    final List<double> probs = softmax(logits.sublist(0, count));
    final List<FoodClassCandidate> all = List<FoodClassCandidate>.generate(
      count,
      (int i) => FoodClassCandidate(
        modelLabel: classes[i],
        confidence: probs[i],
      ),
      growable: false,
    );
    all.sort(
      (FoodClassCandidate a, FoodClassCandidate b) =>
          b.confidence.compareTo(a.confidence),
    );
    return all.take(math.min(topK, all.length)).toList(growable: false);
  }

  static Future<List<String>> _getClasses() {
    return _classesFuture ??= _loadClasses();
  }

  static Future<List<String>> _loadClasses() async {
    final String raw = await rootBundle.loadString(classesAssetPath);
    final dynamic decoded = jsonDecode(raw);
    if (decoded is! List<dynamic>) return const <String>[];
    return decoded.map((dynamic e) => e.toString()).toList(growable: false);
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
