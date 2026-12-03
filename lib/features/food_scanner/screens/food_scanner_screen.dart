import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../data/food_analysis_mock_data.dart';
import '../data/food_scanner_mock_data.dart';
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
  ScannerPresetMeal _activeMeal = FoodScannerMockData.presetMeals.first;
  bool _isFlashOn = true;
  bool _showShutterFlash = false;
  bool _isScanning = false;
  Timer? _flashTimer;
  Timer? _scanTimer;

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
    if (_isScanning || meal.id == _activeMeal.id) return;
    setState(() {
      _activeMeal = meal;
    });
  }

  void _triggerScanSimulation([FoodAnalysisResult? overrideResult]) {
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

    _scanTimer?.cancel();
    _scanTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() {
        _isScanning = false;
      });
      widget.onAnalyzeComplete?.call(targetResult);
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
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  'Choose Meal Photo from Gallery',
                  style: AppTextStyles.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.space4),
                const Text(
                  'Select a sample food photo to load into the AI scanner.',
                  style: AppTextStyles.bodySmall,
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
      backgroundColor: AppColors.background,
      appBar: FoodAnalysisHeader(
        title: 'Food Scanner',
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
                          ? 'Scanning Nutritional Profile...'
                          : 'Analyze Meal & Calculate Macros',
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
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.65),
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: AppColors.border, width: 1.0),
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
              'Keep plate well-lit and centered. SEHATI AI extracts estimated portion weights; all nutrient values can be adjusted in the next confirmation step before logging.',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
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
    return AlertDialog(
      title: const Text('Scan or Enter Barcode'),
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
                decoration: const InputDecoration(
                  labelText: 'EAN / UPC Barcode',
                  hintText: 'e.g., 6221039004128',
                  prefixIcon: Icon(Icons.qr_code_rounded),
                ),
                validator: (String? value) {
                  final String trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Please enter a barcode number';
                  }
                  if (!RegExp(r'^\d{8,14}$').hasMatch(trimmed)) {
                    return 'Enter 8 to 14 digits';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: AppSpacing.space16),
            Text(
              'DEMO BARCODES',
              style: AppTextStyles.labelChip.copyWith(
                color: AppColors.textMuted,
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
                  side: const BorderSide(color: AppColors.border),
                ),
                title: Text(preset.name, style: AppTextStyles.labelButton),
                subtitle: Text(
                  '${preset.barcode} · ${preset.subtitle}',
                  style: AppTextStyles.bodySmall,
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
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _lookupCode,
          child: const Text('Lookup'),
        ),
      ],
    );
  }
}
