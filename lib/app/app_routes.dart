import 'package:flutter/material.dart';

/// Centralized route definitions for SEHATI.
///
/// Individual feature teams should NOT modify this file directly; request
/// navigation wiring through the Integration / Navigation Owner.
abstract final class AppRoutes {
  static const String setupShell = '/';

  // Onboarding
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';

  // Authentication
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String forgotPassword = '/forgot-password';

  // User Setup
  static const String personalProfileSetup = '/personal-profile-setup';
  static const String healthAndGoalsSetup = '/health-and-goals-setup';

  // Dashboard
  static const String aiPersonalizedPlan = '/ai-personalized-plan';
  static const String homeDashboard = '/home-dashboard';

  // Food Scanner
  static const String foodScanner = '/food-scanner';
  static const String foodAnalysisResult = '/food-analysis-result';

  // Food Diary
  static const String addFoodManually = '/add-food-manually';
  static const String foodDiary = '/food-diary';

  // Nutrition Planner
  static const String nutritionDetails = '/nutrition-details';
  static const String mealPlanner = '/meal-planner';

  // Health Tracking
  static const String healthyAlternatives = '/healthy-alternatives';
  static const String weightTracker = '/weight-tracker';

  // Progress Tracking
  static const String progressAndPrediction = '/progress-and-prediction';
  static const String activityTracker = '/activity-tracker';

  // AI Assistant
  static const String aiNutritionAssistant = '/ai-nutrition-assistant';
  static const String notifications = '/notifications';

  // Profile
  static const String profileAndSettings = '/profile-and-settings';
  static const String settings = '/settings';

  /// Placeholder route generator until feature screens are integrated.
  static Route<dynamic> onGenerateRoute(
    RouteSettings routeSettings, {
    required WidgetBuilder homeBuilder,
  }) {
    if (routeSettings.name == setupShell) {
      return MaterialPageRoute<void>(
        settings: routeSettings,
        builder: homeBuilder,
      );
    }

    return MaterialPageRoute<void>(
      settings: routeSettings,
      builder: (BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Route Pending Integration')),
        body: Center(
          child: Text(
            'Screen "${routeSettings.name}" has not been connected yet.',
          ),
        ),
      ),
    );
  }
}
