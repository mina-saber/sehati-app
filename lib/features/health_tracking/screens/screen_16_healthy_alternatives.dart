import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/planner_and_assistant_repository.dart';
import '../data/health_tracking_mock_data.dart';

part '../widgets/healthy_alternatives_widgets.dart';
part '../widgets/healthy_alternative_cards.dart';

class Screen16HealthyAlternatives extends StatefulWidget {
  const Screen16HealthyAlternatives({
    super.key,
    this.onBack,
    this.onProfileTap,
    this.onLogDiary,
  });

  final VoidCallback? onBack;
  final VoidCallback? onProfileTap;
  final ValueChanged<FoodAlternative>? onLogDiary;

  @override
  State<Screen16HealthyAlternatives> createState() =>
      _Screen16HealthyAlternativesState();
}

class _Screen16HealthyAlternativesState
    extends State<Screen16HealthyAlternatives> {
  int? _selectedAlternative;
  SwapTargetMeal _currentTarget = const SwapTargetMeal(
    title: 'Creamy Alfredo Fettuccine Pasta',
    subtitle: 'Standard Serving • High saturated fat',
    calories: 840,
    proteinGrams: 18,
    carbsGrams: 86,
    fatGrams: 48,
  );
  List<SwapTargetMeal> _switchableTargets = const <SwapTargetMeal>[];
  List<FoodAlternative> _alternatives = HealthTrackingMockData.foodAlternatives;
  late bool _isInitialLoading;

  @override
  void initState() {
    super.initState();
    _isInitialLoading =
        SupabaseService.isInitialized && AuthRepository.currentUser != null;
    _loadLiveAlternatives();
  }

  Future<void> _loadLiveAlternatives({SwapTargetMeal? overrideTarget}) async {
    if (!SupabaseService.isInitialized || AuthRepository.currentUser == null) {
      if (_isInitialLoading && mounted) {
        setState(() => _isInitialLoading = false);
      }
      return;
    }
    try {
      final res = await PlannerAndAssistantRepository.fetchHealthySwapsContext(
        overrideTarget: overrideTarget,
      );
      if (!mounted) return;
      setState(() {
        _currentTarget = res.currentTarget;
        _switchableTargets = res.switchableTargets;
        _alternatives = res.alternatives;
        _selectedAlternative = null;
        _isInitialLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isInitialLoading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _selectAlternative(int index) {
    setState(() => _selectedAlternative = index);
    _showMessage(
      context.tr(
        'Selected: ${_alternatives[index].title}',
        'تم اختيار: ${_alternatives[index].title}',
      ),
    );
  }

  Future<void> _logAlternative(FoodAlternative item) async {
    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
      await PlannerAndAssistantRepository.logAlternativeToDiary(item);
    }
    if (!mounted) return;
    widget.onLogDiary?.call(item);
    _showMessage(
      context.tr(
        'Logged ${item.title} to today’s diary (+${item.protein}g protein).',
        'تم تسجيل ${item.title} في يومياتك (+${item.protein} جم بروتين).',
      ),
    );
  }

  Future<void> _openTargetSwitcher() async {
    if (_switchableTargets.length <= 1) return;
    final SwapTargetMeal? chosen = await showModalBottomSheet<SwapTargetMeal>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        final ColorScheme colors = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              0,
              AppSpacing.screenMargin,
              AppSpacing.space20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  sheetContext.tr(
                    'Select Meal to Find Healthier Swaps',
                    'اختر الوجبة لعرض بدائل صحية لها',
                  ),
                  style: AppTextStyles.titleLarge.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _switchableTargets.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, int i) {
                      final SwapTargetMeal item = _switchableTargets[i];
                      final bool active = item.title == _currentTarget.title;
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          side: BorderSide(
                            color: active ? AppColors.primary : colors.outline,
                          ),
                        ),
                        leading: Icon(
                          item.isFromTodayLog
                              ? Icons.today_rounded
                              : Icons.restaurant_menu_rounded,
                          color: active ? AppColors.primary : colors.onSurfaceVariant,
                        ),
                        title: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${item.calories} kcal • ${item.proteinGrams}g P • ${item.subtitle}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => Navigator.of(sheetContext).pop(item),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (chosen != null && mounted) {
      await _loadLiveAlternatives(overrideTarget: chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<FoodAlternative> alternatives = _alternatives;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _HealthyAlternativesHeader(
              onBack: widget.onBack,
              onProfileTap: widget.onProfileTap,
              onMoreTap: () => showModalBottomSheet<void>(
                context: context,
                builder: (BuildContext sheetContext) => SafeArea(
                  child: ListTile(
                    leading: const Icon(Icons.verified_outlined),
                    title: Text(
                      sheetContext.tr(
                        'Swaps are calculated live from your food logs and SEHATI meal catalog.',
                        'يتم حساب البدائل مباشرة من يومياتك وقاعدة وجبات SEHATI المعتمدة.',
                      ),
                    ),
                    onTap: () => Navigator.pop(sheetContext),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _isInitialLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenMargin,
                        AppSpacing.space16,
                        AppSpacing.screenMargin,
                        AppSpacing.space32,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          const _GoalBanner(),
                          const SizedBox(height: AppSpacing.space16),
                          _CurrentMealCard(
                            target: _currentTarget,
                            canSwitch: _switchableTargets.length > 1,
                            onSwitchTap: _openTargetSwitcher,
                          ),
                          const SizedBox(height: AppSpacing.space24),
                          _AlternativesHeading(count: alternatives.length),
                          const SizedBox(height: AppSpacing.space12),
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: alternatives.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.space16),
                            itemBuilder: (BuildContext context, int index) {
                              final FoodAlternative item = alternatives[index];
                              if (index == 0) {
                                return _FeaturedAlternativeCard(
                                  alternative: item,
                                  isSelected: _selectedAlternative == index,
                                  onSelect: () => _selectAlternative(index),
                                  onLogDiary: () => _logAlternative(item),
                                );
                              }
                              return _CompactAlternativeCard(
                                alternative: item,
                                isSelected: _selectedAlternative == index,
                                onSelect: () => _selectAlternative(index),
                                onLogDiary: () => _logAlternative(item),
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.space24),
                          _LiveEngineNotice(count: alternatives.length),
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
