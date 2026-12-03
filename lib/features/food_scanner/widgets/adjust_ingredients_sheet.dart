import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../data/food_analysis_mock_data.dart';

/// Bottom sheet allowing users to fine-tune ingredient weights or add extras.
class AdjustIngredientsSheet extends StatefulWidget {
  const AdjustIngredientsSheet({
    required this.initialIngredients,
    super.key,
  });

  final List<DetectedIngredient> initialIngredients;

  @override
  State<AdjustIngredientsSheet> createState() => _AdjustIngredientsSheetState();
}

class _AdjustIngredientsSheetState extends State<AdjustIngredientsSheet> {
  late List<DetectedIngredient> _items;
  final GlobalKey<FormState> _addFormKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _gramsController = TextEditingController();
  final TextEditingController _caloriesController = TextEditingController();
  bool _showCustomForm = false;

  @override
  void initState() {
    super.initState();
    _items = List<DetectedIngredient>.from(widget.initialIngredients);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _gramsController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  int get _totalCalories =>
      _items.fold<int>(0, (int sum, DetectedIngredient item) => sum + item.calories);

  int get _totalGrams =>
      _items.fold<int>(0, (int sum, DetectedIngredient item) => sum + item.grams);

  void _updateWeight(int index, int deltaGrams) {
    final DetectedIngredient item = _items[index];
    final int nextGrams = (item.grams + deltaGrams).clamp(10, 1500);
    setState(() {
      _items[index] = item.withUpdatedGrams(nextGrams);
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _addSuggested(DetectedIngredient suggestion) {
    final int existingIndex =
        _items.indexWhere((DetectedIngredient item) => item.id == suggestion.id);
    setState(() {
      if (existingIndex >= 0) {
        final DetectedIngredient current = _items[existingIndex];
        _items[existingIndex] =
            current.withUpdatedGrams(current.grams + suggestion.grams);
      } else {
        _items.add(suggestion);
      }
    });
  }

  void _submitCustomIngredient() {
    if (!(_addFormKey.currentState?.validate() ?? false)) {
      return;
    }

    final String name = _nameController.text.trim();
    final int grams = int.parse(_gramsController.text.trim());
    final int calories = int.parse(_caloriesController.text.trim());

    // Estimate a balanced macro split when the user enters quick custom values.
    final int protein = ((calories * 0.25) / 4).round();
    final int carbs = ((calories * 0.45) / 4).round();
    final int fat = ((calories * 0.30) / 9).round();

    setState(() {
      _items.add(
        DetectedIngredient(
          id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
          name: name,
          grams: grams,
          calories: calories,
          proteinGrams: protein,
          carbsGrams: carbs,
          fatGrams: fat,
          icon: Icons.restaurant_rounded,
          iconColor: AppColors.primary,
          iconBackgroundColor: AppColors.primaryContainer,
        ),
      );
      _nameController.clear();
      _gramsController.clear();
      _caloriesController.clear();
      _showCustomForm = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: AppSpacing.space12),
              Center(
                child: Container(
                  width: 40.0,
                  height: 4.0,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: AppRadius.pillBorderRadius,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space20,
                  AppSpacing.space16,
                  AppSpacing.space12,
                  AppSpacing.space8,
                ),
                child: Row(
                  children: <Widget>[
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Adjust Ingredients & Weight',
                            style: AppTextStyles.headlineMedium,
                          ),
                          SizedBox(height: 2.0),
                          Text(
                            'Fine-tune gram weights or add extra oils and toppings.',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      tooltip: 'Close',
                    ),
                  ],
                ),
              ),
              const Divider(),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(AppSpacing.space20),
                  children: <Widget>[
                    for (int i = 0; i < _items.length; i++) ...<Widget>[
                      _EditableIngredientRow(
                        ingredient: _items[i],
                        onDecrement: () => _updateWeight(i, -10),
                        onIncrement: () => _updateWeight(i, 10),
                        onRemove: () => _removeItem(i),
                      ),
                      const SizedBox(height: AppSpacing.space8),
                    ],
                    const SizedBox(height: AppSpacing.space12),
                    Text(
                      'QUICK ADD-ONS',
                      style: AppTextStyles.labelChip.copyWith(
                        color: AppColors.textMuted,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    Wrap(
                      spacing: AppSpacing.space8,
                      runSpacing: AppSpacing.space8,
                      children: FoodAnalysisMockData.suggestedAddOns
                          .map((DetectedIngredient addon) {
                        return ActionChip(
                          avatar: Icon(
                            Icons.add_rounded,
                            size: 16.0,
                            color: addon.iconColor,
                          ),
                          label: Text('${addon.name} (+${addon.calories} kcal)'),
                          onPressed: () => _addSuggested(addon),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    if (!_showCustomForm)
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() {
                            _showCustomForm = true;
                          });
                        },
                        icon: const Icon(Icons.add_circle_outline_rounded),
                        label: const Text('Add Custom Ingredient'),
                      )
                    else
                      Form(
                        key: _addFormKey,
                        child: Container(
                          padding: AppSpacing.cardPadding,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: AppRadius.cardBorderRadius,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              const Text(
                                'New Ingredient',
                                style: AppTextStyles.titleSmall,
                              ),
                              const SizedBox(height: AppSpacing.space12),
                              TextFormField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'Ingredient name',
                                  hintText: 'e.g., Tahini Dressing',
                                ),
                                validator: (String? value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter an ingredient name';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: AppSpacing.space12),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: TextFormField(
                                      controller: _gramsController,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        labelText: 'Weight (g)',
                                        hintText: '20',
                                      ),
                                      validator: (String? value) {
                                        final int? parsed =
                                            int.tryParse(value?.trim() ?? '');
                                        if (parsed == null || parsed <= 0) {
                                          return 'Enter valid g';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.space12),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _caloriesController,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        labelText: 'Calories (kcal)',
                                        hintText: '90',
                                      ),
                                      validator: (String? value) {
                                        final int? parsed =
                                            int.tryParse(value?.trim() ?? '');
                                        if (parsed == null || parsed < 0) {
                                          return 'Enter valid kcal';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.space12),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: TextButton(
                                      onPressed: () {
                                        setState(() {
                                          _showCustomForm = false;
                                        });
                                      },
                                      child: const Text('Cancel'),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.space8),
                                  Expanded(
                                    child: CustomButton(
                                      text: 'Add Item',
                                      height: 44.0,
                                      onPressed: _submitCustomIngredient,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space20,
                  AppSpacing.space12,
                  AppSpacing.space20,
                  AppSpacing.space16,
                ),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          'Updated Total ($_totalGrams g)',
                          style: AppTextStyles.bodyMediumStrong,
                        ),
                        Text(
                          '$_totalCalories kcal',
                          style: AppTextStyles.tabular(AppTextStyles.titleMedium)
                              .copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    CustomButton(
                      text: 'Apply Nutrition Changes',
                      onPressed: () => Navigator.of(context).pop(_items),
                    ),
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

class _EditableIngredientRow extends StatelessWidget {
  const _EditableIngredientRow({
    required this.ingredient,
    required this.onDecrement,
    required this.onIncrement,
    required this.onRemove,
  });

  final DetectedIngredient ingredient;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space12,
        vertical: AppSpacing.space12,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.thumbnailBorderRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 36.0,
            height: 36.0,
            decoration: BoxDecoration(
              color: ingredient.iconBackgroundColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              ingredient.icon,
              size: 18.0,
              color: ingredient.iconColor,
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  ingredient.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelButton,
                ),
                Text(
                  '${ingredient.calories} kcal',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDecrement,
            icon: const Icon(Icons.remove_circle_outline_rounded, size: 20.0),
            color: AppColors.textSecondary,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32.0, minHeight: 32.0),
          ),
          SizedBox(
            width: 48.0,
            child: Text(
              '${ingredient.grams}g',
              textAlign: TextAlign.center,
              style: AppTextStyles.tabular(AppTextStyles.labelButton),
            ),
          ),
          IconButton(
            onPressed: onIncrement,
            icon: const Icon(Icons.add_circle_outline_rounded, size: 20.0),
            color: AppColors.primary,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32.0, minHeight: 32.0),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline_rounded, size: 19.0),
            color: AppColors.error,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32.0, minHeight: 32.0),
          ),
        ],
      ),
    );
  }
}
