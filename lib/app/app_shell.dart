import 'package:flutter/material.dart';

import '../core/widgets/sehati_bottom_nav_bar.dart';
import '../features/dashboard/screens/screen_09_home_dashboard.dart';
import '../features/food_diary/screens/food_diary_screen.dart';
import '../features/profile/screens/screen_22_profile_and_settings.dart';
import '../features/progress_tracking/screens/screen_18_progress_and_prediction.dart';
import '../shared/repositories/auth_repository.dart';
import 'app_routes.dart';

/// Unified 5-tab main application shell using [SehatiBottomNavBar].
///
/// Hosts the primary tabs (Home, Diary, Goals, Profile) inside an
/// [IndexedStack] so local state is preserved across tab switches, while the
/// center Scan AI button launches Screen 10 (AI Food Scanner).
class SehatiMainShell extends StatefulWidget {
  const SehatiMainShell({
    super.key,
    this.initialTabIndex = 0,
  });

  /// Initial active tab index (0: Home, 1: Diary, 3: Goals, 4: Profile).
  final int initialTabIndex;

  @override
  State<SehatiMainShell> createState() => _SehatiMainShellState();
}

class _SehatiMainShellState extends State<SehatiMainShell> {
  late int _activeTabIndex;
  late final Set<int> _builtStackIndices;

  @override
  void initState() {
    super.initState();
    _activeTabIndex = _normalizeTabIndex(widget.initialTabIndex);
    _builtStackIndices = <int>{_stackIndexForTab(_activeTabIndex)};
  }

  int _normalizeTabIndex(int index) {
    if (index == 0 || index == 1 || index == 3 || index == 4) {
      return index;
    }
    return 0;
  }

  int _stackIndexForTab(int tabIndex) {
    return switch (tabIndex) {
      0 => 0,
      1 => 1,
      3 => 2,
      4 => 3,
      _ => 0,
    };
  }

  void _onTabSelected(int index) {
    if (index == 2) {
      Navigator.of(context).pushNamed(AppRoutes.foodScanner);
      return;
    }
    final int nextTab = _normalizeTabIndex(index);
    final int nextStackIndex = _stackIndexForTab(nextTab);
    if (nextTab == _activeTabIndex &&
        _builtStackIndices.contains(nextStackIndex)) {
      return;
    }
    setState(() {
      _activeTabIndex = nextTab;
      _builtStackIndices.add(nextStackIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _stackIndexForTab(_activeTabIndex),
        children: <Widget>[
          _builtStackIndices.contains(0)
              ? Screen09HomeDashboard(
                  showBottomNav: false,
                  onNotificationsTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.notifications),
                  onProfileTap: () => _onTabSelected(4),
                  onAiAssistantTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.aiNutritionAssistant),
                  onScanFoodTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.foodScanner),
                  onManualLogTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.addFoodManually),
                  onDiaryTap: () => _onTabSelected(1),
                  onGoalsTap: () => _onTabSelected(3),
                  onWeightTrackerTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.weightTracker),
                  onCalorieBudgetTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.nutritionDetails),
                )
              : const SizedBox.shrink(),
          _builtStackIndices.contains(1)
              ? FoodDiaryScreen(
                  showBottomNav: false,
                  onNotificationsTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.notifications),
                  onProfileTap: () => _onTabSelected(4),
                  onHomeTap: () => _onTabSelected(0),
                  onScanAiTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.foodScanner),
                  onGoalsTap: () => _onTabSelected(3),
                  onNutritionDetailsTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.nutritionDetails),
                )
              : const SizedBox.shrink(),
          _builtStackIndices.contains(2)
              ? Screen18ProgressAndPrediction(
                  showBottomNav: false,
                  onNotificationsTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.notifications),
                  onProfileTap: () => _onTabSelected(4),
                  onBottomNavTap: _onTabSelected,
                  onWeightTrackerTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.weightTracker),
                  onActivityTrackerTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.activityTracker),
                  onMealPlannerTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.mealPlanner),
                  onHealthyAlternativesTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.healthyAlternatives),
                )
              : const SizedBox.shrink(),
          _builtStackIndices.contains(3)
              ? Screen22ProfileAndSettings(
                  showBottomNav: false,
                  onHomeTap: () => _onTabSelected(0),
                  onDiaryTap: () => _onTabSelected(1),
                  onScanAiTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.foodScanner),
                  onGoalsTap: () => _onTabSelected(3),
                  onNotificationsTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.notifications),
                  onNotificationPreferencesTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.settings),
                  onSignOut: () async {
                    await AuthRepository.signOut();
                    if (!context.mounted) return;
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.signIn,
                      (Route<dynamic> route) => false,
                    );
                  },
                )
              : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: SehatiBottomNavBar(
        currentIndex: _activeTabIndex,
        onTabSelected: _onTabSelected,
      ),
    );
  }
}
