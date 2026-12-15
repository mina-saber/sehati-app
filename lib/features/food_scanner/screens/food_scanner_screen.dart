import 'dart:async';
import 'dart:typed_data';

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
import '../data/food_analysis_mock_data.dart';
import '../data/food_scanner_mock_data.dart';
import '../services/on_device_food_classifier.dart';
import '../widgets/food_analysis_header.dart';
import '../widgets/scanner_capture_controls.dart';
import '../widgets/scanner_preset_selector.dart';
import '../widgets/scanner_viewfinder.dart';

/// Screen 10: AI Food Scanner with live reticle HUD, preset meals, and capture controls.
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

class _FoodScannerScreenState extends State<FoodScannerScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  ScannerPresetMeal _activeMeal = FoodScannerMockData.presetMeals.first;
  Uint8List? _capturedImageBytes;
  bool _isFlashOn = true;
  bool _showShutterFlash = false;
  bool _isScanning = false;
  Timer? _flashTimer;
  Timer? _scanTimer;

  @override
  void initState() {
    super.initState();
    OnDeviceFoodClassifier.warmUp();
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    _scanTimer?.cancel();
    super.dispose();
  }

  void _toggleFlash() {
    setState(() {
      _isFlashOn = !_isFlashOn;
    });
  }

  void _selectPreset(ScannerPresetMeal meal) {
    if (_isScanning) return;
    setState(() {
      _capturedImageBytes = null;
      _activeMeal = meal;
    });
  }

  Future<void> _pickRealPhoto(ImageSource source) async {
    if (_isScanning) return;
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 85,
      );
      if (file == null) return;
      final Uint8List bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _capturedImageBytes = bytes;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Camera/gallery unavailable here: $error'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  Future<void> _triggerScanSimulation([FoodAnalysisResult? overrideResult]) async {
    if (_isScanning) return;

    final FoodAnalysisResult targetResult =
        overrideResult ?? _activeMeal.analysisResult;

    setState(() {
      _isScanning = true;
      _showShutterFlash = true;
    });

    _flashTimer?.cancel();
    _flashTimer = Timer(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      setState(() {
        _showShutterFlash = false;
      });
    });

    final bool hasRealCapturedPhoto =
        overrideResult == null && _capturedImageBytes != null;
    if (hasRealCapturedPhoto ||
        (SupabaseService.isInitialized && AuthRepository.currentUser != null)) {
      try {
        final FoodAnalysisResult analyzed =
            await AiScannerRepository.analyzeAndRecordScan(
          presetResult: targetResult,
          capturedImageBytes: hasRealCapturedPhoto ? _capturedImageBytes : null,
          presetHint: hasRealCapturedPhoto ? null : targetResult.mealTitle,
        );
        if (!mounted) return;
        setState(() {
          _isScanning = false;
        });
        widget.onAnalyzeComplete?.call(analyzed);
      } catch (error) {
        if (!mounted) return;
        setState(() {
          _isScanning = false;
        });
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
      setState(() {
        _isScanning = false;
      });
      widget.onAnalyzeComplete?.call(
        targetResult.copyWith(capturedImageBytes: _capturedImageBytes),
      );
    });
  }

  Future<void> _openGalleryPickerSheet() async {
    if (_isScanning) return;
    final ScannerPresetMeal? pickedMeal =
        await showModalBottomSheet<ScannerPresetMeal>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.bottomSheetBorderRadius,
      ),
      builder: (BuildContext sheetContext) {
        final ColorScheme colors = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  sheetContext.tr(
                    'Choose or Capture Meal Photo',
                    'اختر أو التقط صورة الوجبة',
                  ),
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  sheetContext.tr(
                    'Capture a live photo, pick from gallery, or choose a quick test preset.',
                    'التقط صورة مباشرة بالكاميرا، اختر من المعرض، أو جرب وجبة جاهزة.',
                  ),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.space12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          _pickRealPhoto(ImageSource.camera);
                        },
                        icon: const Icon(Icons.camera_alt_outlined, size: 18),
                        label: Text(sheetContext.tr('Camera', 'الكاميرا')),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          _pickRealPhoto(ImageSource.gallery);
                        },
                        icon: const Icon(Icons.photo_library_outlined, size: 18),
                        label: Text(sheetContext.tr('Gallery', 'المعرض')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space16),
                for (final ScannerPresetMeal meal
                    in FoodScannerMockData.presetMeals) ...<Widget>[
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space12,
                      vertical: AppSpacing.space4,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.cardBorderRadius,
                      side: const BorderSide(color: AppColors.border),
                    ),
                    leading: ClipRRect(
                      borderRadius: AppRadius.thumbnailBorderRadius,
                      child: Image.asset(
                        meal.imageAssetPath,
                        width: 52.0,
                        height: 52.0,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      meal.analysisResult.mealTitle,
                      style: AppTextStyles.labelButton,
                    ),
                    subtitle: Text(
                      meal.subtitle,
                      style: AppTextStyles.bodySmall,
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.primary,
                    ),
                    onTap: () => Navigator.of(sheetContext).pop(meal),
                  ),
                  const SizedBox(height: AppSpacing.space8),
                ],
              ],
            ),
          ),
        );
      },
    );

    if (pickedMeal != null && mounted) {
      setState(() {
        _capturedImageBytes = null;
        _activeMeal = pickedMeal;
      });
    }
  }

  Future<void> _openBarcodeLookupDialog() async {
    if (_isScanning) return;
    final FoodAnalysisResult? result = await showDialog<FoodAnalysisResult>(
      context: context,
      builder: (BuildContext dialogContext) {
        return const _BarcodeLookupDialog();
      },
    );

    if (result != null && mounted) {
      _triggerScanSimulation(result);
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
                isFlashOn: _isFlashOn,
                showShutterFlash: _showShutterFlash,
                onToggleFlash: _toggleFlash,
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
                      selectedMealId: _activeMeal.id,
                      onSelectPreset: _selectPreset,
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    ScannerCaptureControls(
                      onGalleryTap: _openGalleryPickerSheet,
                      onShutterTap: () => _triggerScanSimulation(),
                      onBarcodeTap: _openBarcodeLookupDialog,
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    CustomButton(
                      text: _isScanning
                          ? context.tr('Scanning Nutritional Profile...', 'جارٍ تحليل القيم الغذائية...')
                          : context.tr('Analyze Meal & Calculate Macros', 'تحليل الوجبة وحساب الماكروز'),
                      height: 56.0,
                      leadingIcon: const Icon(Icons.auto_awesome_rounded),
                      trailingIcon: const Icon(Icons.arrow_forward_rounded),
                      isLoading: _isScanning,
                      onPressed: () => _triggerScanSimulation(),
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
                'Keep plate well-lit and centered. SEHATI AI extracts estimated portion weights; all nutrient values can be adjusted in the next confirmation step before logging.',
                'احرص على إضاءة الطبق وتوسيطه في الإطار. يستخرج الذكاء الاصطناعي الأوزان التقديرية، ويمكنك تعديل كل القيم في الخطوة التالية قبل الحفظ.',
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

class _BarcodeLookupDialog extends StatefulWidget {
  const _BarcodeLookupDialog();

  @override
  State<_BarcodeLookupDialog> createState() => _BarcodeLookupDialogState();
}

class _BarcodeLookupDialogState extends State<_BarcodeLookupDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _barcodeController = TextEditingController();

  @override
  void dispose() {
    _barcodeController.dispose();
    super.dispose();
  }

  void _lookupCode() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final String code = _barcodeController.text.trim();
    final BarcodeFoodPreset matched =
        FoodScannerMockData.barcodePresets.firstWhere(
      (BarcodeFoodPreset item) => item.barcode == code,
      orElse: () => FoodScannerMockData.barcodePresets.first,
    );
    Navigator.of(context).pop(matched.analysisResult);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(context.tr('Scan or Enter Barcode', 'امسح أو أدخل الباركود')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _barcodeController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: context.tr('EAN / UPC Barcode', 'رقم الباركود EAN / UPC'),
                  hintText: 'e.g., 6221039004128',
                  prefixIcon: const Icon(Icons.qr_code_rounded),
                ),
                validator: (String? value) {
                  final String trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return context.tr(
                      'Please enter a barcode number',
                      'أدخل رقم الباركود',
                    );
                  }
                  if (!RegExp(r'^\d{8,14}$').hasMatch(trimmed)) {
                    return context.tr(
                      'Enter 8 to 14 digits',
                      'أدخل من ٨ إلى ١٤ رقماً',
                    );
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: AppSpacing.space16),
            Text(
              context.tr('DEMO BARCODES', 'أكواد باركود للتجربة'),
              style: AppTextStyles.labelChip.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.space8),
            for (final BarcodeFoodPreset preset
                in FoodScannerMockData.barcodePresets) ...<Widget>[
              ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadius.thumbnailBorderRadius,
                  side: BorderSide(color: colors.outline),
                ),
                title: Text(
                  preset.name,
                  style: AppTextStyles.labelButton.copyWith(color: colors.onSurface),
                ),
                subtitle: Text(
                  '${preset.barcode} · ${preset.subtitle}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                onTap: () => Navigator.of(context).pop(preset.analysisResult),
              ),
              const SizedBox(height: AppSpacing.space8),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.tr('Cancel', 'إلغاء')),
        ),
        ElevatedButton(
          onPressed: _lookupCode,
          child: Text(context.tr('Lookup', 'بحث')),
        ),
      ],
    );
  }
}
