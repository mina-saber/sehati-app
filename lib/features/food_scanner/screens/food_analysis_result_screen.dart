import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../data/food_analysis_mock_data.dart';
import '../widgets/adjust_ingredients_sheet.dart';
import '../widgets/ai_confidence_banner.dart';
import '../widgets/detected_ingredients_section.dart';
import '../widgets/energy_breakdown_card.dart';
import '../widgets/food_analysis_header.dart';
import '../widgets/meal_hero_card.dart';

/// Screen 11: AI Food Analysis Result & Food Diary Logging screen.
class FoodAnalysisResultScreen extends StatefulWidget {
  const FoodAnalysisResultScreen({
    super.key,
    this.initialResult = FoodAnalysisMockData.defaultAnalysisResult,
    this.onBackPressed,
    this.onLogFood,
    this.onScanAnotherFood,
    this.onProfileTap,
  });

  final FoodAnalysisResult initialResult;
  final VoidCallback? onBackPressed;
  final ValueChanged<FoodAnalysisResult>? onLogFood;
  final VoidCallback? onScanAnotherFood;
  final VoidCallback? onProfileTap;

  @override
  State<FoodAnalysisResultScreen> createState() =>
      _FoodAnalysisResultScreenState();
}

class _FoodAnalysisResultScreenState extends State<FoodAnalysisResultScreen> {
  static const double _minMultiplier = 0.25;
  static const double _maxMultiplier = 3.0;
  static const double _stepMultiplier = 0.25;

  late FoodAnalysisResult _result;
  double _servingMultiplier = 1.0;
  bool _isLogging = false;
  bool _showSuccessToast = false;
  Timer? _logFeedbackTimer;

  @override
  void initState() {
    super.initState();
    _result = widget.initialResult;
  }

  @override
  void dispose() {
    _logFeedbackTimer?.cancel();
    super.dispose();
  }

  int get _displayedCalories =>
      (_result.baseCalories * _servingMultiplier).round();
  int get _displayedProtein =>
      (_result.baseProteinGrams * _servingMultiplier).round();
  int get _displayedCarbs =>
      (_result.baseCarbsGrams * _servingMultiplier).round();
  int get _displayedFat => (_result.baseFatGrams * _servingMultiplier).round();
  int get _displayedGrams => (_result.baseGrams * _servingMultiplier).round();

  List<DetectedIngredient> get _scaledIngredients => _result.ingredients
      .map((DetectedIngredient item) => item.scaled(_servingMultiplier))
      .toList(growable: false);

  void _setServingMultiplier(double nextValue) {
    final double clamped = nextValue.clamp(_minMultiplier, _maxMultiplier);
    final double rounded = double.parse(clamped.toStringAsFixed(2));
    if (rounded == _servingMultiplier) return;
    setState(() {
      _servingMultiplier = rounded;
    });
  }

  Future<void> _openEditTitleDialog() async {
    final String? updatedTitle = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return _EditMealTitleDialog(initialTitle: _result.mealTitle);
      },
    );

    if (updatedTitle != null && updatedTitle.isNotEmpty && mounted) {
      setState(() {
        _result = _result.copyWith(mealTitle: updatedTitle);
      });
    }
  }

  Future<void> _openAdjustIngredientsSheet() async {
    final List<DetectedIngredient>? updatedIngredients =
        await showModalBottomSheet<List<DetectedIngredient>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.bottomSheetBorderRadius,
      ),
      builder: (BuildContext sheetContext) {
        return AdjustIngredientsSheet(
          initialIngredients: _result.ingredients,
        );
      },
    );

    if (updatedIngredients == null || !mounted) return;

    final int totalGrams = updatedIngredients.fold<int>(
      0,
      (int sum, DetectedIngredient item) => sum + item.grams,
    );
    final int totalCalories = updatedIngredients.fold<int>(
      0,
      (int sum, DetectedIngredient item) => sum + item.calories,
    );
    final int totalProtein = updatedIngredients.fold<int>(
      0,
      (int sum, DetectedIngredient item) => sum + item.proteinGrams,
    );
    final int totalCarbs = updatedIngredients.fold<int>(
      0,
      (int sum, DetectedIngredient item) => sum + item.carbsGrams,
    );
    final int totalFat = updatedIngredients.fold<int>(
      0,
      (int sum, DetectedIngredient item) => sum + item.fatGrams,
    );

    setState(() {
      _result = _result.copyWith(
        ingredients: updatedIngredients,
        baseGrams: totalGrams,
        baseCalories: totalCalories,
        baseProteinGrams: totalProtein,
        baseCarbsGrams: totalCarbs,
        baseFatGrams: totalFat,
      );
    });
  }

  void _handleLogFood() {
    if (_isLogging) return;

    setState(() {
      _isLogging = true;
      _showSuccessToast = true;
    });

    final FoodAnalysisResult loggedPayload = _result.copyWith(
      baseGrams: _displayedGrams,
      baseCalories: _displayedCalories,
      baseProteinGrams: _displayedProtein,
      baseCarbsGrams: _displayedCarbs,
      baseFatGrams: _displayedFat,
      ingredients: _scaledIngredients,
    );

    _logFeedbackTimer?.cancel();
    _logFeedbackTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      if (widget.onLogFood != null) {
        widget.onLogFood!(loggedPayload);
      } else {
        setState(() {
          _isLogging = false;
          _showSuccessToast = false;
        });
      }
    });
  }

  void _handleScanAnotherFood() {
    if (widget.onScanAnotherFood != null) {
      widget.onScanAnotherFood!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canDecrement = _servingMultiplier > _minMultiplier;
    final bool canIncrement = _servingMultiplier < _maxMultiplier;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: FoodAnalysisHeader(
        onBackPressed: widget.onBackPressed,
        onProfileTap: widget.onProfileTap,
      ),
      body: Stack(
        children: <Widget>[
          SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenMargin,
                AppSpacing.space12,
                AppSpacing.screenMargin,
                AppSpacing.space32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AiConfidenceBanner(
                    confidencePercent: _result.confidencePercent,
                    isUsdaLinked: _result.isUsdaLinked,
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  MealHeroCard(
                    imageAssetPath: _result.imageAssetPath,
                    visionModelVersion: _result.visionModelVersion,
                    mealCategory: _result.mealCategory,
                    mealTitle: _result.mealTitle,
                    servingMultiplier: _servingMultiplier,
                    estimatedGrams: _displayedGrams,
                    onEditTitle: _openEditTitleDialog,
                    onDecrementServing: canDecrement
                        ? () => _setServingMultiplier(
                              _servingMultiplier - _stepMultiplier,
                            )
                        : null,
                    onIncrementServing: canIncrement
                        ? () => _setServingMultiplier(
                              _servingMultiplier + _stepMultiplier,
                            )
                        : null,
                    onSelectPreset: _setServingMultiplier,
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  EnergyBreakdownCard(
                    calories: _displayedCalories,
                    dailyCalorieGoal: _result.dailyCalorieGoal,
                    proteinGrams: _displayedProtein,
                    carbsGrams: _displayedCarbs,
                    fatGrams: _displayedFat,
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  DetectedIngredientsSection(
                    ingredients: _scaledIngredients,
                    onAdjustPressed: _openAdjustIngredientsSheet,
                    onIngredientTap: (_) => _openAdjustIngredientsSheet(),
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  const _AiTransparencyDisclaimer(),
                  const SizedBox(height: AppSpacing.space20),
                  CustomButton(
                    text:
                        'Add to Food Diary & Log (+$_displayedCalories kcal)',
                    leadingIcon: const Icon(Icons.playlist_add_check_rounded),
                    trailingIcon: const Icon(Icons.arrow_forward_rounded),
                    isLoading: _isLogging,
                    onPressed: _handleLogFood,
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  _SecondaryScanButton(
                    onPressed: _handleScanAnotherFood,
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  Center(
                    child: TextButton(
                      onPressed: _openAdjustIngredientsSheet,
                      child: Text(
                        'Edit Ingredients & Weight Manually',
                        style: AppTextStyles.labelChip.copyWith(
                          color: AppColors.accentAI,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _FloatingLogSuccessToast(
            visible: _showSuccessToast,
            mealTimeLabel: _result.mealTimeLabel,
          ),
        ],
      ),
    );
  }
}

class _AiTransparencyDisclaimer extends StatelessWidget {
  const _AiTransparencyDisclaimer();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.65),
        borderRadius: AppRadius.thumbnailBorderRadius,
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(top: 2.0),
            child: Icon(
              Icons.info_outline_rounded,
              size: 20.0,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Text(
              'Nutritional metrics are AI estimations calibrated against USDA bio-marker databases. Actual nutritional values may fluctuate slightly depending on culinary oils, seasoning, and kitchen preparation.',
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

class _SecondaryScanButton extends StatelessWidget {
  const _SecondaryScanButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = AppRadius.buttonBorderRadius;
    return Container(
      width: double.infinity,
      height: 48.0,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: radius,
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.photo_camera_outlined,
                size: 20.0,
                color: AppColors.secondary,
              ),
              const SizedBox(width: AppSpacing.space8),
              Text(
                'Scan Another Food',
                style: AppTextStyles.labelButton.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingLogSuccessToast extends StatelessWidget {
  const _FloatingLogSuccessToast({
    required this.visible,
    required this.mealTimeLabel,
  });

  final bool visible;
  final String mealTimeLabel;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: AppSpacing.screenMargin,
      right: AppSpacing.screenMargin,
      bottom: AppSpacing.space24,
      child: SafeArea(
        top: false,
        child: IgnorePointer(
          ignoring: !visible,
          child: AnimatedSlide(
            duration: AppConstants.mediumAnimation,
            curve: Curves.easeOutCubic,
            offset: visible ? Offset.zero : const Offset(0, 1.4),
            child: AnimatedOpacity(
              duration: AppConstants.mediumAnimation,
              opacity: visible ? 1.0 : 0.0,
              child: Container(
                padding: AppSpacing.cardPadding,
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  borderRadius: AppRadius.cardBorderRadius,
                  boxShadow: AppShadows.level2,
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 36.0,
                      height: 36.0,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 20.0,
                        color: AppColors.onPrimary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            'Meal successfully recorded!',
                            style: AppTextStyles.labelButton.copyWith(
                              color: AppColors.onPrimary,
                            ),
                          ),
                          const SizedBox(height: 2.0),
                          Text(
                            'Added to $mealTimeLabel • Updating food diary...',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.onPrimary.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EditMealTitleDialog extends StatefulWidget {
  const _EditMealTitleDialog({required this.initialTitle});

  final String initialTitle;

  @override
  State<_EditMealTitleDialog> createState() => _EditMealTitleDialogState();
}

class _EditMealTitleDialogState extends State<_EditMealTitleDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialTitle);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Meal Title'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          maxLength: 80,
          decoration: const InputDecoration(
            labelText: 'Meal name',
            hintText: 'Enter meal title',
          ),
          validator: (String? value) {
            if (value == null || value.trim().isEmpty) {
              return 'Meal title cannot be empty';
            }
            return null;
          },
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop(_controller.text.trim());
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
