import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../shared/repositories/ai_scanner_repository.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/daily_tracking_repository.dart';
import '../../food_diary/data/food_diary_models.dart';
import '../../food_diary/widgets/missing_product_submission_sheet.dart';
import '../data/food_analysis_mock_data.dart';
import '../data/food_scanner_mock_data.dart';
import '../services/on_device_food_classifier.dart';
import '../widgets/barcode_live_scanner_sheet.dart';
import '../widgets/food_analysis_header.dart';
import '../widgets/scanner_capture_controls.dart';
import '../widgets/scanner_preset_selector.dart';
import '../widgets/scanner_viewfinder.dart';

/// Screen 10: AI Food Scanner with live camera feed, direct gallery import,
/// barcode scanner, and optional quick presets.
class FoodScannerScreen extends StatefulWidget {
  const FoodScannerScreen({
    super.key,
    this.onBackPressed,
    this.onAnalyzeComplete,
    this.onProfileTap,
  });

  final VoidCallback? onBackPressed;
  final ValueChanged<FoodAnalysisResult>? onAnalyzeComplete;
  final VoidCallback? onProfileTap;

  @override
  State<FoodScannerScreen> createState() => _FoodScannerScreenState();
}

class _FoodScannerScreenState extends State<FoodScannerScreen>
    with WidgetsBindingObserver {
  final ImagePicker _imagePicker = ImagePicker();
  ScannerPresetMeal _activeMeal = FoodScannerMockData.presetMeals.first;
  Uint8List? _capturedImageBytes;

  CameraController? _cameraController;
  bool _isCameraMode = true;
  bool _isInitializingCamera = false;
  bool _isBarcodeSheetOpen = false;
  bool _isDisposed = false;
  String? _cameraError;

  bool _isFlashOn = false;
  bool _showShutterFlash = false;
  bool _isScanning = false;
  Timer? _flashTimer;
  Timer? _scanTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    OnDeviceFoodClassifier.warmUp();
    _initLiveCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      unawaited(_disposeCamera());
    } else if (state == AppLifecycleState.resumed &&
        _isCameraMode &&
        _capturedImageBytes == null &&
        !_isBarcodeSheetOpen) {
      unawaited(_initLiveCamera());
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _flashTimer?.cancel();
    _scanTimer?.cancel();
    unawaited(_disposeCamera());
    super.dispose();
  }

  Future<void> _initLiveCamera() async {
    if (_isDisposed || _isInitializingCamera || !_isCameraMode) return;
    _isInitializingCamera = true;
    try {
      final List<CameraDescription> cameras = await availableCameras();
      if (_isDisposed || !mounted) return;
      if (cameras.isEmpty) {
        setState(() {
          _cameraError = context.tr(
            'No camera detected on this device. Use Gallery or Demo presets below.',
            'لم يتم العثور على كاميرا. يمكنك استخدام المعرض أو الوجبات التجريبية بالأسفل.',
          );
        });
        return;
      }

      final CameraDescription backCamera = cameras.firstWhere(
        (CameraDescription c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final CameraController controller = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await controller.initialize();
      if (_isDisposed || !mounted || !_isCameraMode || _isBarcodeSheetOpen) {
        await controller.dispose();
        return;
      }

      try {
        await controller.setFlashMode(
          _isFlashOn ? FlashMode.torch : FlashMode.off,
        );
      } catch (_) {}

      final CameraController? previous = _cameraController;
      setState(() {
        _cameraController = controller;
        _cameraError = null;
      });
      await previous?.dispose();
    } catch (error) {
      if (_isDisposed || !mounted) return;
      setState(() {
        _cameraError = context.tr(
          'Live camera unavailable here. Tap Gallery or the Camera button to pick/capture a photo.',
          'الكاميرا المباشرة غير متاحة هنا. اضغط المعرض أو زر الكاميرا لاختيار صورة.',
        );
      });
    } finally {
      _isInitializingCamera = false;
    }
  }

  Future<void> _disposeCamera() async {
    final CameraController? ctrl = _cameraController;
    _cameraController = null;
    if (ctrl != null) {
      try {
        await ctrl.dispose();
      } catch (_) {}
    }
  }

  Future<void> _toggleFlash() async {
    final bool next = !_isFlashOn;
    setState(() {
      _isFlashOn = next;
    });
    try {
      await _cameraController?.setFlashMode(
        next ? FlashMode.torch : FlashMode.off,
      );
    } catch (_) {}
  }

  void _selectPreset(ScannerPresetMeal meal) {
    if (_isScanning) return;
    setState(() {
      _isCameraMode = false;
      _capturedImageBytes = null;
      _activeMeal = meal;
    });
  }

  void _returnToLiveCamera() {
    if (_isScanning) return;
    setState(() {
      _capturedImageBytes = null;
      _isCameraMode = true;
      _cameraError = null;
    });
    unawaited(_initLiveCamera());
  }

  Future<void> _pickFromGalleryDirect() async {
    if (_isScanning) return;
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        imageQuality: 85,
      );
      if (file == null) return;
      final Uint8List bytes = await file.readAsBytes();
      if (!mounted || bytes.isEmpty) return;
      await _disposeCamera();
      if (!mounted) return;
      setState(() {
        _isCameraMode = false;
        _capturedImageBytes = bytes;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              context.tr(
                'Could not open gallery: $error',
                'تعذر فتح المعرض: $error',
              ),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  Future<void> _handleGreenShutterTap() async {
    if (_isScanning) return;

    // If user already loaded a gallery photo, predict on that photo directly.
    if (_capturedImageBytes != null) {
      await _runAnalysis(capturedBytes: _capturedImageBytes);
      return;
    }

    // If live camera is initialized, capture a real frame then run prediction.
    final CameraController? cam = _cameraController;
    if (_isCameraMode && cam != null && cam.value.isInitialized) {
      _triggerFlashOverlay();
      try {
        final XFile shot = await cam.takePicture();
        final Uint8List bytes = await shot.readAsBytes();
        if (!mounted) return;
        if (bytes.isNotEmpty) {
          setState(() {
            _capturedImageBytes = bytes;
            _isCameraMode = false;
          });
          await _disposeCamera();
          await _runAnalysis(capturedBytes: bytes);
          return;
        }
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                context.tr(
                  'Failed to capture photo: $error',
                  'تعذر التقاط الصورة: $error',
                ),
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    }

    // Fallback on devices/emulators without live CameraX preview:
    // if in camera mode, open system camera; if in preset mode, analyze preset.
    if (_isCameraMode) {
      try {
        final XFile? file = await _imagePicker.pickImage(
          source: ImageSource.camera,
          maxWidth: 1280,
          imageQuality: 85,
        );
        if (file == null) return;
        final Uint8List bytes = await file.readAsBytes();
        if (!mounted || bytes.isEmpty) return;
        setState(() {
          _capturedImageBytes = bytes;
          _isCameraMode = false;
        });
        await _runAnalysis(capturedBytes: bytes);
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                context.tr(
                  'Camera unavailable here. Please pick a photo from Gallery.',
                  'الكاميرا غير متاحة هنا. اختر صورة من المعرض.',
                ),
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
      return;
    }

    await _runAnalysis();
  }

  void _triggerFlashOverlay() {
    setState(() {
      _showShutterFlash = true;
    });
    _flashTimer?.cancel();
    _flashTimer = Timer(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      setState(() {
        _showShutterFlash = false;
      });
    });
  }

  Future<void> _runAnalysis({
    Uint8List? capturedBytes,
    FoodAnalysisResult? overrideResult,
  }) async {
    if (_isScanning) return;

    final Uint8List? effectiveBytes = capturedBytes ?? _capturedImageBytes;
    final FoodAnalysisResult targetResult =
        overrideResult ?? _activeMeal.analysisResult;

    setState(() {
      _isScanning = true;
    });
    _triggerFlashOverlay();

    final bool hasRealPhoto = overrideResult == null && effectiveBytes != null;
    if (hasRealPhoto ||
        (SupabaseService.isInitialized && AuthRepository.currentUser != null)) {
      try {
        final FoodAnalysisResult analyzed =
            await AiScannerRepository.analyzeAndRecordScan(
          presetResult: targetResult,
          capturedImageBytes: hasRealPhoto ? effectiveBytes : null,
          presetHint: hasRealPhoto ? null : targetResult.mealTitle,
        );
        if (!mounted) return;
        setState(() => _isScanning = false);
        widget.onAnalyzeComplete?.call(analyzed);
      } catch (error) {
        if (!mounted) return;
        setState(() => _isScanning = false);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(AuthRepository.friendlyErrorMessage(error)),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
      return;
    }

    _scanTimer?.cancel();
    _scanTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() => _isScanning = false);
      widget.onAnalyzeComplete?.call(
        targetResult.copyWith(capturedImageBytes: effectiveBytes),
      );
    });
  }

  Future<void> _openBarcodeLookupDialog() async {
    if (_isScanning) return;
    _isBarcodeSheetOpen = true;
    await _disposeCamera();
    if (!mounted) return;

    final String? code = await BarcodeLiveScannerSheet.show(context);
    _isBarcodeSheetOpen = false;
    if (!mounted) return;
    if (code == null || code.trim().isEmpty) {
      if (_isCameraMode && _capturedImageBytes == null) {
        unawaited(_initLiveCamera());
      }
      return;
    }

    setState(() => _isScanning = true);
    BarcodeProductItem? found;
    try {
      found = await DailyTrackingRepository.lookupBarcode(code);
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
    if (!mounted) return;

    if (found != null) {
      final FoodCatalogItem item = found.item;
      final String resolvedImage =
          (item.imageAssetPath != null && item.imageAssetPath!.trim().isNotEmpty)
              ? item.imageAssetPath!.trim()
              : FoodAnalysisMockData.wellnessBowlImagePath;
      final FoodAnalysisResult result = FoodAnalysisResult(
        mealTitle: item.name,
        mealCategory: found.subtitle.toUpperCase(),
        mealTimeLabel: 'Snack',
        confidencePercent: item.isVerified ? 99 : 92,
        visionModelVersion: 'Barcode Lookup (${found.upc})',
        isUsdaLinked: item.isVerified,
        imageAssetPath: resolvedImage,
        baseGrams: item.servingGrams.round(),
        baseCalories: item.calories,
        baseProteinGrams: item.proteinGrams.round(),
        baseCarbsGrams: item.carbsGrams.round(),
        baseFatGrams: item.fatGrams.round(),
        dailyCalorieGoal:
            FoodAnalysisMockData.defaultAnalysisResult.dailyCalorieGoal,
        ingredients: <DetectedIngredient>[
          DetectedIngredient(
            id: item.id,
            name: '${item.name} (${item.servingDescription})',
            grams: item.servingGrams.round(),
            calories: item.calories,
            proteinGrams: item.proteinGrams.round(),
            carbsGrams: item.carbsGrams.round(),
            fatGrams: item.fatGrams.round(),
            icon: Icons.qr_code_2_rounded,
            iconColor: AppColors.primary,
            iconBackgroundColor: AppColors.primaryContainer,
          ),
        ],
      );
      widget.onAnalyzeComplete?.call(result);
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              'Barcode "$code" not found in database. Enter product facts for admin review.',
              'الباركود "$code" غير موجود في قاعدة البيانات. أدخل بياناته لإرسالها لمراجعة الإدارة.',
            ),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

    await MissingProductSubmissionSheet.show(
      context,
      initialBarcode: code,
      onSubmitted: ({required bool loggedToDiary, required String productName}) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                loggedToDiary
                    ? context.tr(
                        '"$productName" logged to diary & sent for admin review!',
                        'تم تسجيل "$productName" في يومياتك وإرساله لمراجعة الإدارة!',
                      )
                    : context.tr(
                        '"$productName" submitted for admin review!',
                        'تم إرسال "$productName" لمراجعة الإدارة!',
                      ),
              ),
              backgroundColor: AppColors.primaryDark,
              behavior: SnackBarBehavior.floating,
            ),
          );
      },
    );

    if (mounted && _isCameraMode && _capturedImageBytes == null) {
      unawaited(_initLiveCamera());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: FoodAnalysisHeader(
        title: context.tr('Food Scanner', 'ماسح الطعام الذكي'),
        showSlashSeparator: true,
        onBackPressed: widget.onBackPressed,
        onProfileTap: widget.onProfileTap,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.space24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ScannerViewfinder(
                activeMeal: _activeMeal,
                capturedImageBytes: _capturedImageBytes,
                cameraController: _cameraController,
                isCameraMode: _isCameraMode,
                cameraError: _cameraError,
                isFlashOn: _isFlashOn,
                showShutterFlash: _showShutterFlash,
                onToggleFlash: _toggleFlash,
                onReturnToCamera: _returnToLiveCamera,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenMargin,
                  AppSpacing.space16,
                  AppSpacing.screenMargin,
                  0.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ScannerPresetSelector(
                      presets: FoodScannerMockData.presetMeals,
                      selectedMealId:
                          (!_isCameraMode && _capturedImageBytes == null)
                              ? _activeMeal.id
                              : '',
                      onSelectPreset: _selectPreset,
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    ScannerCaptureControls(
                      onGalleryTap: _pickFromGalleryDirect,
                      onShutterTap: _handleGreenShutterTap,
                      onBarcodeTap: _openBarcodeLookupDialog,
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    CustomButton(
                      text: _isScanning
                          ? context.tr(
                              'Scanning Nutritional Profile...',
                              'جارٍ تحليل القيم الغذائية...',
                            )
                          : context.tr(
                              'Analyze Meal & Calculate Macros',
                              'تحليل الوجبة وحساب الماكروز',
                            ),
                      height: 56.0,
                      leadingIcon: const Icon(Icons.auto_awesome_rounded),
                      trailingIcon: const Icon(Icons.arrow_forward_rounded),
                      isLoading: _isScanning,
                      onPressed: _handleGreenShutterTap,
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    const _ScannerGuidanceCard(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScannerGuidanceCard extends StatelessWidget {
  const _ScannerGuidanceCard();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.65),
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: colors.outline, width: 1.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(top: 2.0),
            child: Icon(
              Icons.lightbulb_outline_rounded,
              size: 20.0,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Text(
              context.tr(
                'Point the live camera at your meal and tap the green camera button to capture & predict, or tap Gallery to load a photo directly.',
                'وجّه الكاميرا المباشرة نحو وجبتك واضغط زر الكاميرا الأخضر للتصوير والتحليل، أو اضغط المعرض لتحميل صورة مباشرة.',
              ),
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
