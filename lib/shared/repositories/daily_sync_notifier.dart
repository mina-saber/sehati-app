import 'package:flutter/foundation.dart';

/// Lightweight cross-tab event bus notifying synced daily tracking screens
/// (`Screen09HomeDashboard`, `FoodDiaryScreen`, `Screen18ProgressAndPrediction`,
/// `Screen14NutritionDetails`) when meals, hydration, weight, or workouts change.
class DailySyncNotifier extends ChangeNotifier {
  DailySyncNotifier._();

  static final DailySyncNotifier instance = DailySyncNotifier._();

  int _version = 0;
  int get version => _version;

  void notifyFoodChanged() => _bump();
  void notifyHydrationChanged() => _bump();
  void notifyWeightChanged() => _bump();
  void notifyActivityChanged() => _bump();
  void notifyGoalsChanged() => _bump();

  void _bump() {
    _version++;
    notifyListeners();
  }
}
