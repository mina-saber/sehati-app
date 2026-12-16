import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/daily_sync_notifier.dart';
import '../../../shared/repositories/daily_tracking_repository.dart';
import '../data/food_diary_mock_data.dart';
import '../data/food_diary_models.dart';
import '../widgets/food_diary_bottom_nav.dart';
import '../widgets/food_diary_formatters.dart';
import '../widgets/hydration_card.dart';
import '../widgets/macro_summary_card.dart';
import '../widgets/meal_section_card.dart';
import 'add_food_manually_screen.dart';

/// Signature for requesting external navigation to Screen 12 (`AddFoodManually`).
typedef AddFoodCallback = void Function(
  MealType mealType,
  int currentCalories,
  int calorieBudget,
);

/// Screen 13 (`screen_13_food_diary`): Daily Food Diary & Hydration Overview.
class FoodDiaryScreen extends StatefulWidget {
  const FoodDiaryScreen({
    super.key,
    this.showBottomNav = true,
    this.onAddFoodTap,
    this.onNotificationsTap,
    this.onProfileTap,
    this.onHomeTap,
    this.onScanAiTap,
    this.onGoalsTap,
    this.onNutritionDetailsTap,
  });

  final bool showBottomNav;
  final AddFoodCallback? onAddFoodTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onHomeTap;
  final VoidCallback? onScanAiTap;
  final VoidCallback? onGoalsTap;
  final VoidCallback? onNutritionDetailsTap;

  @override
  State<FoodDiaryScreen> createState() => _FoodDiaryScreenState();
}

class _FoodDiaryScreenState extends State<FoodDiaryScreen> {
  late List<DayDiaryData> _days;
  int _selectedDayIndex = 1; // Default to Today
  late bool _isInitialLoading;
  bool _isSyncInFlight = false;
  bool _pendingResync = false;

  @override
  void initState() {
    super.initState();
    _days = FoodDiaryMockData.createInitialDays();
    _isInitialLoading =
        SupabaseService.isInitialized && AuthRepository.currentUser != null;
    DailySyncNotifier.instance.addListener(_onDailySync);
    _loadLiveDiary();
  }

  @override
  void dispose() {
    DailySyncNotifier.instance.removeListener(_onDailySync);
    super.dispose();
  }

  void _onDailySync() {
    if (!DailySyncNotifier.instance.affects(const <DailySyncScope>{
      DailySyncScope.food,
      DailySyncScope.hydration,
      DailySyncScope.goals,
    })) {
      return;
    }
    _loadLiveDiary();
  }

  DateTime _dateForSelectedDay() {
    final DateTime now = DateTime.now();
    final int offset = _selectedDayIndex - 1;
    return DateTime(now.year, now.month, now.day + offset);
  }

  Future<void> _loadLiveDiary() async {
    if (!SupabaseService.isInitialized || AuthRepository.currentUser == null) {
      if (_isInitialLoading && mounted) {
        setState(() => _isInitialLoading = false);
      }
      return;
    }
    if (_isSyncInFlight) {
      _pendingResync = true;
      return;
    }
    _isSyncInFlight = true;
    try {
      final List<DayDiaryData> liveDays =
          await DailyTrackingRepository.fetchFoodDiaryDays();
      if (!mounted) return;
      setState(() {
        if (liveDays.isNotEmpty) {
          _days = liveDays;
          if (_selectedDayIndex >= _days.length) {
            _selectedDayIndex = _days.length - 1;
          }
        }
        _isInitialLoading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _isInitialLoading = false);
      }
    } finally {
      _isSyncInFlight = false;
      if (_pendingResync && mounted) {
        _pendingResync = false;
        _loadLiveDiary();
      }
    }
  }

  DayDiaryData get _currentDay => _days[_selectedDayIndex];

  void _updateCurrentDay(DayDiaryData updated) {
    setState(() {
      _days[_selectedDayIndex] = updated;
    });
  }

  void _previousDay() {
    if (_selectedDayIndex > 0) {
      setState(() {
        _selectedDayIndex--;
      });
    } else {
      _showInfoSnackBar('Showing earliest logged day');
    }
  }

  void _nextDay() {
    if (_selectedDayIndex < _days.length - 1) {
      setState(() {
        _selectedDayIndex++;
      });
    } else {
      _showInfoSnackBar('Showing latest scheduled day');
    }
  }

  Future<void> _handleAddFood(MealType mealType) async {
    if (widget.onAddFoodTap != null) {
      widget.onAddFoodTap!(
        mealType,
        _currentDay.consumedCalories,
        _currentDay.calorieBudget,
      );
      return;
    }

    final LoggedFoodEntry? addedEntry =
        await Navigator.of(context).push<LoggedFoodEntry>(
      MaterialPageRoute<LoggedFoodEntry>(
        builder: (_) => AddFoodManuallyScreen(
          initialMealType: mealType,
          currentDailyCalories: _currentDay.consumedCalories,
          dailyCalorieBudget: _currentDay.calorieBudget,
          targetDate: _dateForSelectedDay(),
          popOnAdd: true,
        ),
      ),
    );

    if (addedEntry != null && mounted) {
      final bool alreadySynced =
          SupabaseService.isInitialized && AuthRepository.currentUser != null;
      if (!alreadySynced) {
        final List<LoggedFoodEntry> updatedEntries = List<LoggedFoodEntry>.from(
          _currentDay.entries,
        )..add(addedEntry);
        _updateCurrentDay(_currentDay.copyWith(entries: updatedEntries));
      } else {
        await _loadLiveDiary();
      }
      if (!mounted) return;
      _showInfoSnackBar(
        'Added ${addedEntry.name} to ${addedEntry.mealType.label}',
      );
    }
  }

  Future<void> _handleEditEntry(LoggedFoodEntry entry) async {
    double draftPortion = entry.portionFactor;
    MealType draftMeal = entry.mealType;

    final LoggedFoodEntry? updated =
        await showModalBottomSheet<LoggedFoodEntry>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            final int previewCals = (entry.baseCalories * draftPortion).round();
            return SafeArea(
              child: Padding(
                padding: AppSpacing.heroCardPadding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.tr('Edit Food Entry', 'تعديل الوجبة المسجلة'),
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    Text(
                      '${entry.name} · $previewCals ${context.tr('kcal', 'سعرة')}',
                      style: AppTextStyles.tabular(
                        AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    Text(
                      context.tr('Portion Factor', 'حجم الحصة'),
                      style: AppTextStyles.labelButton,
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    Wrap(
                      spacing: AppSpacing.space8,
                      children: FoodDiaryMockData.portionFactors.map((
                        double factor,
                      ) {
                        final bool selected =
                            (factor - draftPortion).abs() < 0.01;
                        return ChoiceChip(
                          label: Text('${factor}x'),
                          selected: selected,
                          onSelected: (_) {
                            setSheetState(() {
                              draftPortion = factor;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    Text(
                      context.tr('Meal Slot', 'تصنيف الوجبة'),
                      style: AppTextStyles.labelButton,
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    Wrap(
                      spacing: AppSpacing.space8,
                      runSpacing: AppSpacing.space8,
                      children: MealType.values.map((MealType meal) {
                        return ChoiceChip(
                          label: Text(
                            context.tr(
                              meal.shortLabel,
                              switch (meal) {
                                MealType.breakfast => 'إفطار',
                                MealType.lunch => 'غداء',
                                MealType.dinner => 'عشاء',
                                MealType.snack => 'سناك',
                              },
                            ),
                          ),
                          selected: draftMeal == meal,
                          onSelected: (_) {
                            setSheetState(() {
                              draftMeal = meal;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.space24),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(context.tr('Cancel', 'إلغاء')),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop(
                                entry.copyWith(
                                  portionFactor: draftPortion,
                                  mealType: draftMeal,
                                ),
                              );
                            },
                            child: Text(context.tr('Save Changes', 'حفظ التعديلات')),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (updated != null && mounted) {
      final List<LoggedFoodEntry> updatedList = _currentDay.entries
          .map((LoggedFoodEntry e) => e.id == updated.id ? updated : e)
          .toList(growable: false);
      _updateCurrentDay(_currentDay.copyWith(entries: updatedList));
      if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
        try {
          await DailyTrackingRepository.updateFoodLog(updated);
        } catch (error) {
          if (mounted) {
            _showInfoSnackBar(AuthRepository.friendlyErrorMessage(error));
          }
        }
      }
    }
  }

  Future<void> _handleDeleteEntry(LoggedFoodEntry entry) async {
    final int index = _currentDay.entries.indexWhere(
      (LoggedFoodEntry e) => e.id == entry.id,
    );
    if (index == -1) return;

    final DateTime entryDate = _dateForSelectedDay();
    final List<LoggedFoodEntry> nextEntries = List<LoggedFoodEntry>.from(
      _currentDay.entries,
    )..removeAt(index);
    _updateCurrentDay(_currentDay.copyWith(entries: nextEntries));

    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
      try {
        await DailyTrackingRepository.deleteFoodLog(entry.id);
      } catch (error) {
        if (mounted) {
          _showInfoSnackBar(AuthRepository.friendlyErrorMessage(error));
        }
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed ${entry.name}'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            if (!mounted) return;
            if (SupabaseService.isInitialized &&
                AuthRepository.currentUser != null) {
              await DailyTrackingRepository.addFoodLog(entry, date: entryDate);
            } else {
              final List<LoggedFoodEntry> restored =
                  List<LoggedFoodEntry>.from(_currentDay.entries);
              restored.insert(index.clamp(0, restored.length), entry);
              _updateCurrentDay(_currentDay.copyWith(entries: restored));
            }
          },
        ),
      ),
    );
  }

  Future<void> _addWater(int mlDelta) async {
    final int nextHydration = (_currentDay.hydrationMl + mlDelta).clamp(0, 6000);
    _updateCurrentDay(_currentDay.copyWith(hydrationMl: nextHydration));
    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
      try {
        await DailyTrackingRepository.addWaterMl(
          mlDelta,
          date: _dateForSelectedDay(),
        );
      } catch (error) {
        if (mounted) {
          _showInfoSnackBar(AuthRepository.friendlyErrorMessage(error));
        }
      }
    }
  }

  Future<void> _showDayPickerSheet() async {
    final int? pickedIndex = await showModalBottomSheet<int>(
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
                  context.tr('Jump to Day', 'الانتقال ليوم آخر'),
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space12),
                for (int i = 0; i < _days.length; i++)
                  ListTile(
                    leading: const Icon(
                      Icons.calendar_today_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    title: Text(
                      '${_days[i].dayLabel} (${_days[i].dateBadge})',
                      style: AppTextStyles.titleSmall,
                    ),
                    subtitle: Text(
                      '${_days[i].weekdayLabel} · '
                      '${FoodDiaryFormatters.formatCommaInt(_days[i].consumedCalories)} kcal',
                      style: AppTextStyles.bodySmall,
                    ),
                    trailing: i == _selectedDayIndex
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(i),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (pickedIndex != null && mounted) {
      setState(() {
        _selectedDayIndex = pickedIndex;
      });
    }
  }

  Future<void> _showHydrationOptionsSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: AppSpacing.heroCardPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.tr('Adjust Daily Hydration', 'تعديل شرب الماء اليومي'),
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space8),
                Text(
                  context.tr(
                    'Current: ${FoodDiaryFormatters.formatCommaInt(_currentDay.hydrationMl)} ml / '
                    '${FoodDiaryFormatters.formatCommaInt(_currentDay.hydrationGoalMl)} ml',
                    'الحالي: ${FoodDiaryFormatters.formatCommaInt(_currentDay.hydrationMl)} مل / '
                    '${FoodDiaryFormatters.formatCommaInt(_currentDay.hydrationGoalMl)} مل',
                  ),
                  style: AppTextStyles.tabular(AppTextStyles.bodyMedium),
                ),
                const SizedBox(height: AppSpacing.space16),
                Wrap(
                  spacing: AppSpacing.space8,
                  runSpacing: AppSpacing.space8,
                  children: <Widget>[
                    OutlinedButton(
                      onPressed: () {
                        _addWater(-250);
                        Navigator.of(context).pop();
                      },
                      child: const Text('- 250 ml'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        _addWater(250);
                        Navigator.of(context).pop();
                      },
                      child: const Text('+ 250 ml'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        _addWater(500);
                        Navigator.of(context).pop();
                      },
                      child: const Text('+ 500 ml'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showInfoSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final DayDiaryData day = _currentDay;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: _FoodDiaryTopHeader(
          onNotificationsTap: widget.onNotificationsTap ??
              () => _showInfoSnackBar('Notifications pending integration'),
          onProfileTap: widget.onProfileTap ??
              () => _showInfoSnackBar('Profile navigation pending integration'),
        ),
      ),
      body: SafeArea(
        top: false,
        child: _isInitialLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
          onRefresh: _loadLiveDiary,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.space8,
              AppSpacing.screenMargin,
              AppSpacing.space32,
            ),
            children: <Widget>[
            _DateNavigationStrip(
              dayLabel: day.dayLabel,
              dateBadge: day.dateBadge,
              weekdayLabel: day.weekdayLabel,
              onPreviousDay: _previousDay,
              onNextDay: _nextDay,
              onDateTap: _showDayPickerSheet,
            ),
            const SizedBox(height: AppSpacing.space16),
            MacroSummaryCard(
              dayData: day,
              onTap: widget.onNutritionDetailsTap,
            ),
            const SizedBox(height: AppSpacing.space16),
            for (final MealType meal in MealType.values) ...<Widget>[
              MealSectionCard(
                mealType: meal,
                entries: day.entriesForMeal(meal),
                totalCalories: day.caloriesForMeal(meal),
                totalProtein: day.proteinForMeal(meal),
                totalCarbs: day.carbsForMeal(meal),
                totalFat: day.fatForMeal(meal),
                onAddPressed: () => _handleAddFood(meal),
                onEditEntry: _handleEditEntry,
                onDeleteEntry: _handleDeleteEntry,
              ),
              const SizedBox(height: AppSpacing.space16),
            ],
              HydrationCard(
                hydrationMl: day.hydrationMl,
                goalMl: day.hydrationGoalMl,
                onAddWater: () => _addWater(250),
                onTapCard: _showHydrationOptionsSheet,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: widget.showBottomNav
          ? FoodDiaryBottomNav(
              onHomeTap: widget.onHomeTap ??
                  () => _showInfoSnackBar('Home route pending integration'),
              onDiaryTap: () {},
              onScanAiTap: widget.onScanAiTap ??
                  () => _showInfoSnackBar('Scan AI route pending integration'),
              onGoalsTap: widget.onGoalsTap ??
                  () => _showInfoSnackBar('Goals route pending integration'),
              onProfileTap: widget.onProfileTap ??
                  () => _showInfoSnackBar('Profile route pending integration'),
            )
          : null,
    );
  }
}

class _FoodDiaryTopHeader extends StatelessWidget {
  const _FoodDiaryTopHeader({
    required this.onNotificationsTap,
    required this.onProfileTap,
  });

  final VoidCallback onNotificationsTap;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenMargin,
            vertical: AppSpacing.space8,
          ),
          child: Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xs),
                child: Image.asset(
                  AppConstants.sehatiLogoPath,
                  width: 34,
                  height: 34,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          AppConstants.appName,
                          style: AppTextStyles.titleLarge.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'PRO',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      context.tr('Food Diary', 'يوميات الطعام'),
                      style: AppTextStyles.labelChip.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onNotificationsTap,
                tooltip: context.tr('Notifications', 'الإشعارات'),
                icon: Icon(
                  Icons.notifications_none_rounded,
                  size: 22,
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 2),
              InkWell(
                onTap: onProfileTap,
                customBorder: const CircleBorder(),
                child: const CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.primaryContainer,
                  child: Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.primaryDark,
                    size: 20,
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

class _DateNavigationStrip extends StatelessWidget {
  const _DateNavigationStrip({
    required this.dayLabel,
    required this.dateBadge,
    required this.weekdayLabel,
    required this.onPreviousDay,
    required this.onNextDay,
    required this.onDateTap,
  });

  final String dayLabel;
  final String dateBadge;
  final String weekdayLabel;
  final VoidCallback onPreviousDay;
  final VoidCallback onNextDay;
  final VoidCallback onDateTap;

  @override
  Widget build(BuildContext context) {
    return SehatiCard(
      padding: const EdgeInsets.all(10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          _DayArrowButton(
            icon: Icons.chevron_left_rounded,
            tooltip: 'Previous day',
            onPressed: onPreviousDay,
          ),
          Flexible(
            child: InkWell(
              onTap: onDateTap,
              borderRadius: AppRadius.thumbnailBorderRadius,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space8,
                  vertical: 2,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: const Icon(
                        Icons.calendar_today_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  dayLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.titleSmall.copyWith(
                                    fontWeight: FontWeight.w700,
                                    height: 1.1,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer.withValues(
                                    alpha: 0.65,
                                  ),
                                  borderRadius: AppRadius.pillBorderRadius,
                                ),
                                child: Text(
                                  dateBadge,
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            weekdayLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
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
          _DayArrowButton(
            icon: Icons.chevron_right_rounded,
            tooltip: 'Next day',
            onPressed: onNextDay,
          ),
        ],
      ),
    );
  }
}

class _DayArrowButton extends StatelessWidget {
  const _DayArrowButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: AppRadius.thumbnailBorderRadius,
      child: InkWell(
        onTap: onPressed,
        borderRadius: AppRadius.thumbnailBorderRadius,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(
              icon,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
