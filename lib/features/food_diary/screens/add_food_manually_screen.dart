import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/disposables_scope.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/daily_tracking_repository.dart';
import '../data/food_diary_mock_data.dart';
import '../data/food_diary_models.dart';
import '../widgets/add_food_barcode_tab.dart';
import '../widgets/add_food_custom_tab.dart';
import '../widgets/add_food_preview_tray.dart';
import '../widgets/add_food_search_tab.dart';
import '../widgets/food_diary_formatters.dart';

/// Screen 12 (`screen_12_add_food_manually`): Add Food Manually / Search / Barcode.
class AddFoodManuallyScreen extends StatefulWidget {
  const AddFoodManuallyScreen({
    super.key,
    this.initialMealType = MealType.lunch,
    this.currentDailyCalories = FoodDiaryMockData.defaultCurrentCalories,
    this.dailyCalorieBudget = FoodDiaryMockData.defaultCalorieBudget,
    this.targetDate,
    this.popOnAdd = false,
    this.onFoodAdded,
    this.onBackTap,
    this.onProfileTap,
  });

  final MealType initialMealType;
  final int currentDailyCalories;
  final int dailyCalorieBudget;
  final DateTime? targetDate;
  final bool popOnAdd;
  final ValueChanged<LoggedFoodEntry>? onFoodAdded;
  final VoidCallback? onBackTap;
  final VoidCallback? onProfileTap;

  @override
  State<AddFoodManuallyScreen> createState() => _AddFoodManuallyScreenState();
}

class _AddFoodManuallyScreenState extends State<AddFoodManuallyScreen> {
  late MealType _targetMeal;
  AddFoodInputMode _inputMode = AddFoodInputMode.search;

  late final TextEditingController _searchController;
  FoodFilterChip? _activeFilter = FoodFilterChip.highProtein;
  bool _isInitialShowcaseState = true;

  late FoodCatalogItem _selectedFood;
  double _portionFactor = 1.0;
  bool _justLogged = false;
  bool _isSaving = false;
  List<FoodCatalogItem> _supabaseCatalog = const <FoodCatalogItem>[];

  // Barcode tab state
  int _barcodeIndex = 0;
  bool _flashlightOn = false;
  bool _isLookingUpBarcode = false;
  BarcodeProductItem? _lookedUpBarcodeProduct;
  String? _notFoundBarcode;

  // Custom tab form state
  final GlobalKey<FormState> _customFormKey = GlobalKey<FormState>();
  final TextEditingController _customNameController = TextEditingController();
  final TextEditingController _customServingController = TextEditingController();
  final TextEditingController _customCaloriesController =
      TextEditingController();
  final TextEditingController _customProteinController = TextEditingController();
  final TextEditingController _customCarbsController = TextEditingController();
  final TextEditingController _customFatController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _targetMeal = widget.initialMealType;
    _searchController = TextEditingController(
      text: FoodDiaryMockData.initialSearchQuery,
    );
    _selectedFood = FoodDiaryMockData.catalogItems.first;
    _loadSupabaseCatalog();
  }

  Future<void> _loadSupabaseCatalog() async {
    if (!SupabaseService.isInitialized) return;
    final List<FoodCatalogItem> liveItems =
        await DailyTrackingRepository.fetchSupabaseCatalog();
    if (!mounted || liveItems.isEmpty) return;
    setState(() {
      _supabaseCatalog = liveItems;
    });
  }

  List<FoodCatalogItem> get _mergedCatalog {
    if (_supabaseCatalog.isEmpty) return FoodDiaryMockData.catalogItems;
    final Set<String> seenNames = _supabaseCatalog
        .map((FoodCatalogItem item) => item.name.toLowerCase())
        .toSet();
    return <FoodCatalogItem>[
      ..._supabaseCatalog,
      ...FoodDiaryMockData.catalogItems.where(
        (FoodCatalogItem item) => !seenNames.contains(item.name.toLowerCase()),
      ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    _customNameController.dispose();
    _customServingController.dispose();
    _customCaloriesController.dispose();
    _customProteinController.dispose();
    _customCarbsController.dispose();
    _customFatController.dispose();
    super.dispose();
  }

  List<FoodCatalogItem> get _filteredCatalog {
    final List<FoodCatalogItem> sourceList = _mergedCatalog;
    if (_isInitialShowcaseState &&
        _searchController.text.trim() == FoodDiaryMockData.initialSearchQuery &&
        _activeFilter == FoodFilterChip.highProtein) {
      final List<FoodCatalogItem> liveMatches = _supabaseCatalog
          .where(
            (FoodCatalogItem item) =>
                item.name.toLowerCase().contains('chicken') &&
                item.isHighProtein,
          )
          .toList(growable: false);
      final List<FoodCatalogItem> defaults = FoodDiaryMockData.catalogItems
          .where((FoodCatalogItem item) => item.isShowcaseDefault)
          .toList(growable: false);
      if (liveMatches.isEmpty) return defaults;
      final Set<String> names =
          liveMatches.map((FoodCatalogItem e) => e.name.toLowerCase()).toSet();
      return <FoodCatalogItem>[
        ...liveMatches,
        ...defaults.where(
          (FoodCatalogItem e) => !names.contains(e.name.toLowerCase()),
        ),
      ];
    }

    final String query = _searchController.text.trim().toLowerCase();
    return sourceList.where((FoodCatalogItem item) {
      final bool matchesQuery = query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.servingDescription.toLowerCase().contains(query);
      if (!matchesQuery) return false;

      return switch (_activeFilter) {
        FoodFilterChip.highProtein => item.isHighProtein,
        FoodFilterChip.lowCarb => item.isLowCarb,
        FoodFilterChip.recentFavorites => item.isFavorite,
        FoodFilterChip.verifiedOnly => item.isVerified,
        null => true,
      };
    }).toList(growable: false);
  }

  void _onQueryChanged(String value) {
    setState(() {
      _isInitialShowcaseState = false;
    });
  }

  void _onClearSearch() {
    _searchController.clear();
    setState(() {
      _isInitialShowcaseState = false;
      _activeFilter = null;
    });
  }

  void _onFilterToggled(FoodFilterChip chip) {
    setState(() {
      _isInitialShowcaseState = false;
      _activeFilter = _activeFilter == chip ? null : chip;
    });
  }

  void _selectFoodItem(FoodCatalogItem item) {
    setState(() {
      _selectedFood = item;
      _portionFactor = 1.0;
      _justLogged = false;
    });
  }

  void _quickAddFoodItem(FoodCatalogItem item) {
    setState(() {
      _selectedFood = item;
      _portionFactor = 1.0;
    });
    _commitSelectedFood();
  }

  void _applyCustomFood() {
    if (!(_customFormKey.currentState?.validate() ?? false)) {
      return;
    }

    final String name = _customNameController.text.trim();
    final double serving =
        double.tryParse(_customServingController.text.trim()) ?? 100.0;
    final int calories =
        int.tryParse(_customCaloriesController.text.trim()) ?? 150;
    final double protein =
        double.tryParse(_customProteinController.text.trim()) ?? 0.0;
    final double carbs =
        double.tryParse(_customCarbsController.text.trim()) ?? 0.0;
    final double fat =
        double.tryParse(_customFatController.text.trim()) ?? 0.0;

    final FoodCatalogItem customItem = FoodCatalogItem(
      id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      servingDescription: '${serving.round()}g custom serving',
      servingGrams: serving,
      calories: calories,
      proteinGrams: protein,
      carbsGrams: carbs,
      fatGrams: fat,
      emoji: '🍲',
    );

    setState(() {
      _selectedFood = customItem;
      _portionFactor = 1.0;
      _justLogged = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Loaded "$name" into preview tray'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _commitSelectedFood() async {
    if (_isSaving) return;
    final FoodEntrySource source = switch (_inputMode) {
      AddFoodInputMode.search => FoodEntrySource.search,
      AddFoodInputMode.barcode => FoodEntrySource.barcode,
      AddFoodInputMode.custom => FoodEntrySource.custom,
    };

    LoggedFoodEntry entry = _selectedFood.toLoggedEntry(
      mealType: _targetMeal,
      portionFactor: _portionFactor,
      source: source,
    );

    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
      setState(() => _isSaving = true);
      try {
        entry = await DailyTrackingRepository.addFoodLog(
          entry,
          date: widget.targetDate,
        );
      } catch (error) {
        if (!mounted) return;
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(AuthRepository.friendlyErrorMessage(error)),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        return;
      }
      if (!mounted) return;
      setState(() => _isSaving = false);
    }

    widget.onFoodAdded?.call(entry);

    if (widget.popOnAdd && Navigator.of(context).canPop()) {
      Navigator.of(context).pop(entry);
      return;
    }

    setState(() {
      _justLogged = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Added ${entry.name} (+${entry.calories} kcal) to ${_targetMeal.label}',
        ),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
      ),
    );

    Future<void>.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      setState(() {
        _justLogged = false;
      });
    });
  }

  Future<void> _lookupBarcode(String barcode) async {
    setState(() {
      _isLookingUpBarcode = true;
      _notFoundBarcode = null;
    });
    final BarcodeProductItem? found =
        await DailyTrackingRepository.lookupBarcode(barcode);
    if (!mounted) return;
    setState(() {
      _isLookingUpBarcode = false;
      if (found != null) {
        _lookedUpBarcodeProduct = found;
        _selectedFood = found.item;
        _portionFactor = 1.0;
      } else {
        _notFoundBarcode = barcode;
      }
    });
  }

  Future<void> _openMissingProductSheet() async {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController nameCtrl = TextEditingController();
    final TextEditingController brandCtrl = TextEditingController();
    final TextEditingController barcodeCtrl = TextEditingController(
      text: _notFoundBarcode ?? '',
    );
    final TextEditingController calCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return DisposablesScope(
          disposables: <ChangeNotifier>[
            nameCtrl,
            brandCtrl,
            barcodeCtrl,
            calCtrl,
          ],
          child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            AppSpacing.space20,
            AppSpacing.screenMargin,
            MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.space24,
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    sheetContext.tr('Request Missing Product', 'طلب إضافة منتج غير موجود'),
                    style: AppTextStyles.headlineMedium.copyWith(
                      color: Theme.of(sheetContext).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    sheetContext.tr(
                      'Submitted products are reviewed by SEHATI admins before joining the verified catalog.',
                      'تتم مراجعة المنتجات المرسلة من قِبل إدارة SEHATI قبل اعتمادها في القاعدة الرسمية.',
                    ),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  TextFormField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: sheetContext.tr('Product Name *', 'اسم المنتج *'),
                      hintText: sheetContext.tr(
                        'e.g. Almarai Greek Yogurt',
                        'مثال: زبادي يوناني المراعي',
                      ),
                    ),
                    validator: (String? v) => (v == null || v.trim().length < 2)
                        ? sheetContext.tr('Enter product name', 'أدخل اسم المنتج')
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  TextFormField(
                    controller: brandCtrl,
                    decoration: InputDecoration(
                      labelText: sheetContext.tr('Brand (optional)', 'العلامة التجارية (اختياري)'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  TextFormField(
                    controller: barcodeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: sheetContext.tr('Barcode (optional)', 'الباركود (اختياري)'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  TextFormField(
                    controller: calCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: sheetContext.tr(
                        'Calories per serving (optional)',
                        'السعرات لكل حصة (اختياري)',
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  FilledButton(
                    onPressed: () async {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      try {
                        await DailyTrackingRepository.submitProductRequest(
                          productName: nameCtrl.text.trim(),
                          brand: brandCtrl.text.trim(),
                          barcode: barcodeCtrl.text.trim(),
                          calories: int.tryParse(calCtrl.text.trim()),
                        );
                        if (!sheetContext.mounted) return;
                        Navigator.of(sheetContext).pop();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.tr(
                                'Product request submitted for admin review!',
                                'تم إرسال طلب إضافة المنتج للمراجعة!',
                              ),
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      } catch (error) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text(AuthRepository.friendlyErrorMessage(error)),
                            backgroundColor: AppColors.error,
                          ),
                        );
                      }
                    },
                    child: const Text('Submit Request'),
                  ),
                ],
              ),
            ),
          ),
          ),
        );
      },
    );
  }

  Future<void> _showMealSelectorSheet() async {
    final MealType? chosen = await showModalBottomSheet<MealType>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.tr('Select Target Meal', 'اختر الوجبة المستهدفة'),
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space12),
                ...MealType.values.map((MealType meal) {
                  final bool isCurrent = meal == _targetMeal;
                  return ListTile(
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: meal.iconBackgroundColor,
                        borderRadius: AppRadius.thumbnailBorderRadius,
                      ),
                      child: Icon(
                        meal.icon,
                        color: meal.iconForegroundColor,
                        size: 20,
                      ),
                    ),
                    title: Text(meal.label, style: AppTextStyles.titleSmall),
                    trailing: isCurrent
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(meal),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (chosen != null && mounted) {
      setState(() {
        _targetMeal = chosen;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final BarcodeProductItem scannedProduct = _lookedUpBarcodeProduct ??
        FoodDiaryMockData.barcodeProducts[_barcodeIndex];

    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: widget.onBackTap ?? () => Navigator.of(context).maybePop(),
          tooltip: context.tr('Go back', 'رجوع'),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        titleSpacing: 0,
        title: Text(
          context.tr('Add Food', 'إضافة طعام'),
          style: AppTextStyles.titleLarge.copyWith(color: colors.onSurface),
        ),
        actions: <Widget>[
          PopupMenuButton<String>(
            tooltip: context.tr('More options', 'خيارات إضافية'),
            icon: Icon(
              Icons.more_vert_rounded,
              color: colors.onSurfaceVariant,
              size: 22,
            ),
            onSelected: (String value) {
              if (value == 'meal') {
                _showMealSelectorSheet();
              } else if (value == 'reset') {
                _onClearSearch();
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'meal',
                child: Text(context.tr('Switch Target Meal', 'تغيير الوجبة المستهدفة')),
              ),
              PopupMenuItem<String>(
                value: 'reset',
                child: Text(context.tr('Show All Catalog Foods', 'عرض كل الأطعمة')),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.space16),
            child: InkWell(
              onTap: widget.onProfileTap ??
                  () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Profile navigation pending integration'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
              customBorder: const CircleBorder(),
              child: const CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary,
                child: Icon(
                  Icons.person_outline_rounded,
                  color: AppColors.onPrimary,
                  size: 18,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space16,
                  AppSpacing.space4,
                  AppSpacing.space16,
                  AppSpacing.space16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _MealContextBanner(
                      targetMeal: _targetMeal,
                      currentCalories: widget.currentDailyCalories,
                      dailyBudget: widget.dailyCalorieBudget,
                      onTap: _showMealSelectorSheet,
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    _EntryModeSegmentedControl(
                      activeMode: _inputMode,
                      onModeChanged: (AddFoodInputMode mode) {
                        setState(() {
                          _inputMode = mode;
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    switch (_inputMode) {
                      AddFoodInputMode.search => AddFoodSearchTab(
                          searchController: _searchController,
                          activeFilter: _activeFilter,
                          results: _filteredCatalog,
                          selectedFoodId: _selectedFood.id,
                          onQueryChanged: _onQueryChanged,
                          onClearSearch: _onClearSearch,
                          onFilterToggled: _onFilterToggled,
                          onSelectFood: _selectFoodItem,
                          onQuickAddFood: _quickAddFoodItem,
                        ),
                      AddFoodInputMode.barcode => AddFoodBarcodeTab(
                          scannedProduct: scannedProduct,
                          flashlightOn: _flashlightOn,
                          isLookingUp: _isLookingUpBarcode,
                          notFoundBarcode: _notFoundBarcode,
                          onToggleFlashlight: () {
                            setState(() {
                              _flashlightOn = !_flashlightOn;
                            });
                          },
                          onSimulateNextScan: () {
                            setState(() {
                              _lookedUpBarcodeProduct = null;
                              _notFoundBarcode = null;
                              _barcodeIndex = (_barcodeIndex + 1) %
                                  FoodDiaryMockData.barcodeProducts.length;
                            });
                          },
                          onLookupBarcode: _lookupBarcode,
                          onRequestMissingProduct: _openMissingProductSheet,
                          onUseScannedProduct: () {
                            _selectFoodItem(scannedProduct.item);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Selected ${scannedProduct.item.name}',
                                ),
                                behavior: SnackBarBehavior.floating,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                      AddFoodInputMode.custom => AddFoodCustomTab(
                          formKey: _customFormKey,
                          nameController: _customNameController,
                          servingController: _customServingController,
                          caloriesController: _customCaloriesController,
                          proteinController: _customProteinController,
                          carbsController: _customCarbsController,
                          fatController: _customFatController,
                          onApplyCustomFood: _applyCustomFood,
                        ),
                    },
                    const SizedBox(height: AppSpacing.space16),
                    AddFoodPreviewTray(
                      selectedFood: _selectedFood,
                      portionFactor: _portionFactor,
                      targetMeal: _targetMeal,
                      currentDailyCalories: widget.currentDailyCalories,
                      dailyCalorieBudget: widget.dailyCalorieBudget,
                      justLogged: _justLogged,
                      onPortionChanged: (double factor) {
                        setState(() {
                          _portionFactor = factor;
                          _justLogged = false;
                        });
                      },
                      onCommitPressed: _commitSelectedFood,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MealContextBanner extends StatelessWidget {
  const _MealContextBanner({
    required this.targetMeal,
    required this.currentCalories,
    required this.dailyBudget,
    required this.onTap,
  });

  final MealType targetMeal;
  final int currentCalories;
  final int dailyBudget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String mealLabel = context.tr(
      targetMeal.shortLabel,
      switch (targetMeal) {
        MealType.breakfast => 'إفطار',
        MealType.lunch => 'غداء',
        MealType.dinner => 'عشاء',
        MealType.snack => 'سناك',
      },
    );
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.thumbnailBorderRadius,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space16,
          vertical: AppSpacing.space12,
        ),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest.withValues(alpha: 0.65),
          borderRadius: AppRadius.thumbnailBorderRadius,
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            Expanded(
              flex: 3,
              child: Text(
                context.tr(
                  'Target Diary:\n${targetMeal.shortLabel}',
                  'الوجبة المستهدفة:\n$mealLabel',
                ),
                style: AppTextStyles.labelChip.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.25,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            Expanded(
              flex: 4,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      context.tr('Daily\nBalance:', 'الرصيد\nاليومي:'),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Text(
                      '${FoodDiaryFormatters.formatCommaInt(currentCalories)} / '
                      '${FoodDiaryFormatters.formatCommaInt(dailyBudget)}\n${context.tr('kcal', 'سعرة')}',
                      style: AppTextStyles.tabular(
                        AppTextStyles.titleSmall.copyWith(
                          color: AppColors.primary,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryModeSegmentedControl extends StatelessWidget {
  const _EntryModeSegmentedControl({
    required this.activeMode,
    required this.onModeChanged,
  });

  final AddFoodInputMode activeMode;
  final ValueChanged<AddFoodInputMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.8),
        borderRadius: AppRadius.thumbnailBorderRadius,
      ),
      child: Row(
        children: <Widget>[
          _SegmentButton(
            icon: Icons.search_rounded,
            label: context.tr('Search', 'بحث'),
            isSelected: activeMode == AddFoodInputMode.search,
            onTap: () => onModeChanged(AddFoodInputMode.search),
          ),
          _SegmentButton(
            icon: Icons.qr_code_scanner_rounded,
            label: context.tr('Barcode', 'باركود'),
            isSelected: activeMode == AddFoodInputMode.barcode,
            onTap: () => onModeChanged(AddFoodInputMode.barcode),
          ),
          _SegmentButton(
            icon: Icons.edit_note_rounded,
            label: context.tr('Custom', 'مخصص'),
            isSelected: activeMode == AddFoodInputMode.custom,
            onTap: () => onModeChanged(AddFoodInputMode.custom),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppConstants.shortAnimation,
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.space8,
            horizontal: AppSpacing.space8,
          ),
          decoration: BoxDecoration(
            color: isSelected ? colors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.xs),
            boxShadow: isSelected ? AppShadows.level1 : AppShadows.level0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 18,
                color: isSelected ? AppColors.primary : colors.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelButton.copyWith(
                    color: isSelected
                        ? AppColors.primary
                        : colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
