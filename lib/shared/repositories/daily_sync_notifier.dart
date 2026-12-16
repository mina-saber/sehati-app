import 'package:flutter/foundation.dart';

/// Identifies which domain triggered a [DailySyncNotifier] event so screens
/// only reload when relevant data changed.
enum DailySyncScope {
  food,
  hydration,
  weight,
  activity,
  goals,
}

/// Lightweight cross-tab event bus notifying synced daily tracking screens
/// (`Screen09HomeDashboard`, `FoodDiaryScreen`, `Screen18ProgressAndPrediction`,
/// `Screen14NutritionDetails`) when meals, hydration, weight, or workouts change.
class DailySyncNotifier extends ChangeNotifier {
  DailySyncNotifier._();

  static final DailySyncNotifier instance = DailySyncNotifier._();

  int _version = 0;
  int get version => _version;

  DailySyncScope _lastScope = DailySyncScope.goals;
  DailySyncScope get lastScope => _lastScope;

  bool affects(Set<DailySyncScope> scopes) => scopes.contains(_lastScope);

  void notifyFoodChanged() => _bump(DailySyncScope.food);
  void notifyHydrationChanged() => _bump(DailySyncScope.hydration);
  void notifyWeightChanged() => _bump(DailySyncScope.weight);
  void notifyActivityChanged() => _bump(DailySyncScope.activity);
  void notifyGoalsChanged() => _bump(DailySyncScope.goals);

  void _bump(DailySyncScope scope) {
    _version++;
    _lastScope = scope;
    notifyListeners();
  }
}
