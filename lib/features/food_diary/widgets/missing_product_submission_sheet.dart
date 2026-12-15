import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/daily_tracking_repository.dart';
import '../../food_diary/data/food_diary_models.dart';

/// Full missing-product submission bottom sheet allowing users to enter full
/// nutrition facts + optional packaging photo for Admin moderation in
/// `public.product_submissions`, and optionally log the meal immediately.
class MissingProductSubmissionSheet extends StatefulWidget {
  const MissingProductSubmissionSheet({
    super.key,
    this.initialBarcode,
    this.defaultMealType = MealType.snack,
    this.onSubmitted,
  });

  final String? initialBarcode;
  final MealType defaultMealType;
  final void Function({required bool loggedToDiary, required String productName})?
      onSubmitted;

  static Future<bool?> show(
    BuildContext context, {
    String? initialBarcode,
    MealType defaultMealType = MealType.snack,
    void Function({required bool loggedToDiary, required String productName})?
        onSubmitted,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => MissingProductSubmissionSheet(
        initialBarcode: initialBarcode,
        defaultMealType: defaultMealType,
        onSubmitted: onSubmitted,
      ),
    );
  }

  @override
  State<MissingProductSubmissionSheet> createState() =>
      _MissingProductSubmissionSheetState();
}

class _MissingProductSubmissionSheetState
    extends State<MissingProductSubmissionSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _brandCtrl;
  late final TextEditingController _barcodeCtrl;
  late final TextEditingController _servingDescCtrl;
  late final TextEditingController _servingGramsCtrl;
  late final TextEditingController _caloriesCtrl;
  late final TextEditingController _proteinCtrl;
  late final TextEditingController _carbsCtrl;
  late final TextEditingController _fatCtrl;

  Uint8List? _imageBytes;
  bool _alsoLogToDiary = true;
  late MealType _selectedMealType;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _brandCtrl = TextEditingController();
    _barcodeCtrl = TextEditingController(text: widget.initialBarcode ?? '');
    _servingDescCtrl = TextEditingController(text: '1 serving');
    _servingGramsCtrl = TextEditingController(text: '100');
    _caloriesCtrl = TextEditingController();
    _proteinCtrl = TextEditingController(text: '0');
    _carbsCtrl = TextEditingController(text: '0');
    _fatCtrl = TextEditingController(text: '0');
    _selectedMealType = widget.defaultMealType;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _barcodeCtrl.dispose();
    _servingDescCtrl.dispose();
    _servingGramsCtrl.dispose();
    _caloriesCtrl.dispose();
    _proteinCtrl.dispose();
    _carbsCtrl.dispose();
    _fatCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 82,
      );
      if (file == null) return;
      final Uint8List bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _imageBytes = bytes);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthRepository.friendlyErrorMessage(error))),
      );
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _isSubmitting) return;

    setState(() => _isSubmitting = true);
    try {
      final String name = _nameCtrl.text.trim();
      final String brand = _brandCtrl.text.trim();
      final String barcode = _barcodeCtrl.text.trim();
      final String servingDesc = _servingDescCtrl.text.trim().isEmpty
          ? '1 serving'
          : _servingDescCtrl.text.trim();
      final double servingGrams =
          double.tryParse(_servingGramsCtrl.text.trim()) ?? 100.0;
      final int calories = int.parse(_caloriesCtrl.text.trim());
      final double proteinG = double.tryParse(_proteinCtrl.text.trim()) ?? 0.0;
      final double carbsG = double.tryParse(_carbsCtrl.text.trim()) ?? 0.0;
      final double fatG = double.tryParse(_fatCtrl.text.trim()) ?? 0.0;

      String? imageUrl;
      if (_imageBytes != null && _imageBytes!.isNotEmpty) {
        imageUrl = await DailyTrackingRepository.uploadProductSubmissionImage(
          _imageBytes!,
        );
      }

      await DailyTrackingRepository.submitProductRequest(
        productName: name,
        barcode: barcode,
        brand: brand,
        servingDescription: servingDesc,
        servingGrams: servingGrams,
        calories: calories,
        proteinG: proteinG,
        carbsG: carbsG,
        fatG: fatG,
        imageUrl: imageUrl,
      );

      if (_alsoLogToDiary) {
        await DailyTrackingRepository.addFoodLog(
          LoggedFoodEntry(
            id: 'sub_${DateTime.now().microsecondsSinceEpoch}',
            name: brand.isEmpty ? name : '$name ($brand)',
            servingText: '$servingDesc (${servingGrams.round()}g)',
            servingGrams: servingGrams,
            baseCalories: calories,
            baseProteinGrams: proteinG,
            baseCarbsGrams: carbsG,
            baseFatGrams: fatG,
            mealType: _selectedMealType,
            source: barcode.isEmpty
                ? FoodEntrySource.custom
                : FoodEntrySource.barcode,
          ),
        );
      }

      widget.onSubmitted?.call(
        loggedToDiary: _alsoLogToDiary,
        productName: name,
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AuthRepository.friendlyErrorMessage(error)),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenMargin,
        AppSpacing.space4,
        AppSpacing.screenMargin,
        bottomInset + AppSpacing.space24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                context.tr(
                  'Submit Missing Product',
                  'إضافة منتج غير موجود',
                ),
                style: AppTextStyles.headlineMedium.copyWith(
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.tr(
                  'Enter nutrition facts so SEHATI admins can review and publish this product to the catalog.',
                  'أدخل القيم الغذائية ليتم مراجعتها واعتمادها في قاعدة البيانات بواسطة الإدارة.',
                ),
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.space12),
              TextFormField(
                controller: _barcodeCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: context.tr(
                    'Barcode (EAN / UPC)',
                    'رقم الباركود',
                  ),
                  prefixIcon: const Icon(Icons.qr_code_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.space8),
              TextFormField(
                controller: _nameCtrl,
                decoration: InputDecoration(
                  labelText: context.tr('Product Name *', 'اسم المنتج *'),
                  hintText: context.tr(
                    'e.g. Juhayna Greek Yogurt',
                    'مثال: زبادي يوناني جهينة',
                  ),
                ),
                validator: (String? v) => (v == null || v.trim().length < 2)
                    ? context.tr('Enter product name', 'أدخل اسم المنتج')
                    : null,
              ),
              const SizedBox(height: AppSpacing.space8),
              TextFormField(
                controller: _brandCtrl,
                decoration: InputDecoration(
                  labelText: context.tr(
                    'Brand (optional)',
                    'العلامة التجارية (اختياري)',
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space8),
              Row(
                children: <Widget>[
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _servingDescCtrl,
                      decoration: InputDecoration(
                        labelText: context.tr(
                          'Serving Label *',
                          'وصف الحصة *',
                        ),
                      ),
                      validator: (String? v) =>
                          (v == null || v.trim().isEmpty)
                              ? context.tr('Required', 'مطلوب')
                              : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Expanded(
                    child: TextFormField(
                      controller: _servingGramsCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: context.tr('Grams (g)', 'الوزن (جم)'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space8),
              TextFormField(
                controller: _caloriesCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: context.tr(
                    'Calories per serving (kcal) *',
                    'السعرات لكل حصة (kcal) *',
                  ),
                ),
                validator: (String? v) {
                  final int? parsed = int.tryParse((v ?? '').trim());
                  if (parsed == null || parsed < 0 || parsed > 5000) {
                    return context.tr(
                      'Enter valid calories (0–5000)',
                      'أدخل سعرات صحيحة (0–5000)',
                    );
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.space8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _proteinCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: context.tr('Protein (g)', 'بروتين (جم)'),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Expanded(
                    child: TextFormField(
                      controller: _carbsCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: context.tr('Carbs (g)', 'كارب (جم)'),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Expanded(
                    child: TextFormField(
                      controller: _fatCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: context.tr('Fat (g)', 'دهون (جم)'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isSubmitting
                          ? null
                          : () => _pickPhoto(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined, size: 18),
                      label: Text(
                        context.tr('Label Photo', 'صورة العبوة'),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isSubmitting
                          ? null
                          : () => _pickPhoto(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: Text(
                        context.tr('From Gallery', 'من المعرض'),
                      ),
                    ),
                  ),
                ],
              ),
              if (_imageBytes != null) ...<Widget>[
                const SizedBox(height: AppSpacing.space8),
                Stack(
                  alignment: Alignment.topRight,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: AppRadius.thumbnailBorderRadius,
                      child: Image.memory(
                        _imageBytes!,
                        height: 110,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _imageBytes = null),
                      icon: const Icon(Icons.close_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.space8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _alsoLogToDiary,
                onChanged: _isSubmitting
                    ? null
                    : (bool val) => setState(() => _alsoLogToDiary = val),
                title: Text(
                  context.tr(
                    'Also log this product to my diary now',
                    'تسجيل المنتج في يومياتي الآن أيضاً',
                  ),
                  style: AppTextStyles.labelButton.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
              if (_alsoLogToDiary) ...<Widget>[
                Wrap(
                  spacing: 6,
                  children: MealType.values.map((MealType type) {
                    final bool selected = type == _selectedMealType;
                    return ChoiceChip(
                      label: Text(_mealTypeLabel(context, type)),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedMealType = type),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.space8),
              ],
              const SizedBox(height: AppSpacing.space8),
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : const Icon(Icons.cloud_upload_outlined, size: 18),
                  label: Text(
                    _isSubmitting
                        ? context.tr('Submitting...', 'جاري الإرسال...')
                        : context.tr(
                            'Submit for Admin Review',
                            'إرسال لمراجعة الإدارة',
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _mealTypeLabel(BuildContext context, MealType type) {
    return switch (type) {
      MealType.breakfast => context.tr('Breakfast', 'فطار'),
      MealType.lunch => context.tr('Lunch', 'غداء'),
      MealType.dinner => context.tr('Dinner', 'عشاء'),
      MealType.snack => context.tr('Snack', 'سناك'),
    };
  }
}
