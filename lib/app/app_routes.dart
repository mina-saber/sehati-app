import 'package:flutter/material.dart';

import '../features/ai_assistant/screens/ai_nutrition_assistant_screen.dart';
import '../features/ai_assistant/screens/notifications_screen.dart';
import '../features/authentication/screens/forgot_password_screen.dart';
import '../features/authentication/screens/sign_in_screen.dart';
import '../features/authentication/screens/sign_up_screen.dart';
import '../features/dashboard/screens/screen_08_ai_personalized_plan.dart';
import '../features/food_diary/data/food_diary_models.dart';
import '../features/food_diary/screens/add_food_manually_screen.dart';
import '../features/food_scanner/data/food_analysis_mock_data.dart';
import '../features/food_scanner/screens/food_analysis_result_screen.dart';
import '../features/food_scanner/screens/food_scanner_screen.dart';
import '../features/health_tracking/screens/screen_16_healthy_alternatives.dart';
import '../features/health_tracking/screens/screen_17_weight_tracker.dart';
import '../features/nutrition_planner/screens/screen_14_nutrition_details.dart';
import '../features/nutrition_planner/screens/screen_15_meal_planner.dart';
import '../features/onboarding/screens/screen_01_splash_screen.dart';
import '../features/onboarding/screens/screen_02_onboarding.dart';
import '../features/profile/screens/screen_23_settings.dart';
import '../features/progress_tracking/screens/screen_19_activity_tracker.dart';
import '../features/user_setup/data/user_setup_models.dart';
import '../features/user_setup/screens/screen_06_personal_profile_setup.dart';
import '../features/user_setup/screens/screen_07_health_and_goals_setup.dart';
import '../shared/repositories/auth_repository.dart';
import '../presentation/screens/watch_connectivity_screen.dart';
import 'app_shell.dart';

/// Route arguments passed from Screen 07 (`HealthAndGoalsSetupScreen`)
/// to Screen 08 (`Screen08AiPersonalizedPlan`).
class SetupPlanFlowArgs {
  const SetupPlanFlowArgs({
    this.profile,
    required this.goals,
  });

  final UserProfileSetupData? profile;
  final HealthGoalsSetupData goals;
}

/// Centralized route definitions and user-flow wiring for all 23 SEHATI screens.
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
  static const String watchConnectivity = '/watch-connectivity';

  // AI Assistant
  static const String aiNutritionAssistant = '/ai-nutrition-assistant';
  static const String notifications = '/notifications';

  // Profile
  static const String profileAndSettings = '/profile-and-settings';
  static const String settings = '/settings';

  static void _navigateToShellTab(BuildContext context, int tabIndex) {
    final String targetRoute = switch (tabIndex) {
      0 => homeDashboard,
      1 => foodDiary,
      3 => progressAndPrediction,
      4 => profileAndSettings,
      _ => homeDashboard,
    };
    Navigator.of(context)
        .pushNamedAndRemoveUntil(targetRoute, (Route<dynamic> route) => false);
  }

  static void _handleBottomNavTab(BuildContext context, int tabIndex) {
    if (tabIndex == 2) {
      Navigator.of(context).pushNamed(foodScanner);
      return;
    }
    _navigateToShellTab(context, tabIndex);
  }

  /// Central route generator connecting all 23 SEHATI screens.
  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case setupShell:
      case splash:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => Screen01SplashScreen(
            onGetStarted: () => Navigator.of(context).pushNamed(onboarding),
            onSignIn: () => Navigator.of(context).pushNamed(signIn),
            onAuthenticatedSession: (bool hasSetup) =>
                Navigator.of(context).pushNamedAndRemoveUntil(
              hasSetup ? homeDashboard : personalProfileSetup,
              (Route<dynamic> route) => false,
            ),
          ),
        );

      case onboarding:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => Screen02Onboarding(
            onGetStarted: () => Navigator.of(context).pushNamed(signUp),
            onSkip: () => Navigator.of(context).pushNamed(signUp),
            onSignIn: () => Navigator.of(context).pushNamed(signIn),
          ),
        );

      case signIn:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => SignInScreen(
            onAuthenticated: (bool hasSetup) =>
                Navigator.of(context).pushNamedAndRemoveUntil(
              hasSetup ? homeDashboard : personalProfileSetup,
              (Route<dynamic> route) => false,
            ),
            onSignInSuccess: (_) =>
                Navigator.of(context).pushNamedAndRemoveUntil(
              homeDashboard,
              (Route<dynamic> route) => false,
            ),
            onSocialSignIn: (_) =>
                Navigator.of(context).pushNamedAndRemoveUntil(
              homeDashboard,
              (Route<dynamic> route) => false,
            ),
            onForgotPasswordTap: () =>
                Navigator.of(context).pushNamed(forgotPassword),
            onCreateAccountTap: () => Navigator.of(context).pushNamed(signUp),
          ),
        );

      case signUp:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => SignUpScreen(
            onSignUpSuccess: (_) =>
                Navigator.of(context).pushNamedAndRemoveUntil(
              personalProfileSetup,
              (Route<dynamic> route) => false,
            ),
            onSignInTap: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                Navigator.of(context).pushReplacementNamed(signIn);
              }
            },
          ),
        );

      case forgotPassword:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => ForgotPasswordScreen(
            onBackPressed: () => Navigator.of(context).maybePop(),
            onReturnToSignInTap: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                Navigator.of(context).pushReplacementNamed(signIn);
              }
            },
          ),
        );

      case personalProfileSetup:
        final UserProfileSetupData? initialProfile =
            routeSettings.arguments is UserProfileSetupData
            ? routeSettings.arguments as UserProfileSetupData
            : null;
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => PersonalProfileSetupScreen(
            initialData: initialProfile,
            onBack: () => Navigator.of(context).maybePop(),
            onContinue: (UserProfileSetupData data) =>
                Navigator.of(context)
                    .pushNamed(healthAndGoalsSetup, arguments: data),
          ),
        );

      case healthAndGoalsSetup:
        final UserProfileSetupData? profileData =
            routeSettings.arguments is UserProfileSetupData
            ? routeSettings.arguments as UserProfileSetupData
            : null;
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => HealthAndGoalsSetupScreen(
            profileData: profileData,
            onBack: () => Navigator.of(context).maybePop(),
            onGeneratePlan: (HealthGoalsSetupData goals) =>
                Navigator.of(context).pushNamed(
              aiPersonalizedPlan,
              arguments: SetupPlanFlowArgs(
                profile: profileData,
                goals: goals,
              ),
            ),
          ),
        );

      case aiPersonalizedPlan:
        final SetupPlanFlowArgs? flowArgs =
            routeSettings.arguments is SetupPlanFlowArgs
                ? routeSettings.arguments as SetupPlanFlowArgs
                : null;
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => Screen08AiPersonalizedPlan(
            profileSetup: flowArgs?.profile,
            goalsSetup: flowArgs?.goals,
            onBack: () => Navigator.of(context).maybePop(),
            onEditProfile: () => Navigator.of(context).maybePop(),
            onAcceptPlan: (_) => Navigator.of(context).pushNamedAndRemoveUntil(
              homeDashboard,
              (Route<dynamic> route) => false,
            ),
          ),
        );

      case homeDashboard:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const SehatiMainShell(initialTabIndex: 0),
        );

      case foodDiary:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const SehatiMainShell(initialTabIndex: 1),
        );

      case progressAndPrediction:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const SehatiMainShell(initialTabIndex: 3),
        );

      case profileAndSettings:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const SehatiMainShell(initialTabIndex: 4),
        );

      case foodScanner:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => FoodScannerScreen(
            onBackPressed: () => Navigator.of(context).maybePop(),
            onProfileTap: () =>
                Navigator.of(context).pushNamed(profileAndSettings),
            onAnalyzeComplete: (FoodAnalysisResult result) =>
                Navigator.of(context)
                    .pushNamed(foodAnalysisResult, arguments: result),
          ),
        );

      case foodAnalysisResult:
        final FoodAnalysisResult result =
            routeSettings.arguments is FoodAnalysisResult
            ? routeSettings.arguments as FoodAnalysisResult
            : FoodAnalysisMockData.defaultAnalysisResult;
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => FoodAnalysisResultScreen(
            initialResult: result,
            onBackPressed: () => Navigator.of(context).maybePop(),
            onProfileTap: () =>
                Navigator.of(context).pushNamed(profileAndSettings),
            onScanAnotherFood: () =>
                Navigator.of(context).pushReplacementNamed(foodScanner),
            onLogFood: (_) => _navigateToShellTab(context, 1),
          ),
        );

      case addFoodManually:
        final MealType initialMeal = routeSettings.arguments is MealType
            ? routeSettings.arguments as MealType
            : MealType.lunch;
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => AddFoodManuallyScreen(
            initialMealType: initialMeal,
            onBackTap: () => Navigator.of(context).maybePop(),
            onProfileTap: () =>
                Navigator.of(context).pushNamed(profileAndSettings),
            onFoodAdded: (_) {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                _navigateToShellTab(context, 1);
              }
            },
          ),
        );

      case nutritionDetails:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => Screen14NutritionDetails(
            onBack: () => Navigator.of(context).maybePop(),
            onOpenFoodDiary: () => _navigateToShellTab(context, 1),
            onOpenMealPlanner: () =>
                Navigator.of(context).pushNamed(mealPlanner),
          ),
        );

      case mealPlanner:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => Screen15MealPlanner(
            onBack: () => Navigator.of(context).maybePop(),
            onProfileTap: () =>
                Navigator.of(context).pushNamed(profileAndSettings),
            onOpenNutritionDetails: () =>
                Navigator.of(context).pushNamed(nutritionDetails),
          ),
        );

      case healthyAlternatives:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => Screen16HealthyAlternatives(
            onBack: () => Navigator.of(context).maybePop(),
            onProfileTap: () =>
                Navigator.of(context).pushNamed(profileAndSettings),
            onLogDiary: (_) => _navigateToShellTab(context, 1),
          ),
        );

      case weightTracker:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => Screen17WeightTracker(
            onBack: () => Navigator.of(context).maybePop(),
            onForecastTap: () => _navigateToShellTab(context, 3),
            onNavigationSelected: (String destination) {
              switch (destination) {
                case 'home':
                  _navigateToShellTab(context, 0);
                case 'diary':
                  _navigateToShellTab(context, 1);
                case 'scan-ai':
                  Navigator.of(context).pushNamed(foodScanner);
                case 'goals':
                  _navigateToShellTab(context, 3);
                case 'profile':
                  _navigateToShellTab(context, 4);
              }
            },
          ),
        );

      case activityTracker:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => Screen19ActivityTracker(
            title: 'Activity Tracker',
            onBack: () => Navigator.of(context).maybePop(),
            onProfileTap: () =>
                Navigator.of(context).pushNamed(profileAndSettings),
          ),
        );

      case watchConnectivity:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const WatchConnectivityScreen(),
        );

      case aiNutritionAssistant:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => AiNutritionAssistantScreen(
            onNotificationsTap: () =>
                Navigator.of(context).pushNamed(notifications),
            onProfileTap: () =>
                Navigator.of(context).pushNamed(profileAndSettings),
            onAddMealToDiary: (_) => _navigateToShellTab(context, 1),
            onBottomTabSelected: (int index) =>
                _handleBottomNavTab(context, index),
          ),
        );

      case notifications:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => NotificationsScreen(
            onBackPressed: () => Navigator.of(context).maybePop(),
            onProfileTap: () =>
                Navigator.of(context).pushNamed(profileAndSettings),
            onLogDinnerTap: () =>
                Navigator.of(context).pushNamed(addFoodManually),
            onViewReportTap: () => _navigateToShellTab(context, 3),
          ),
        );

      case settings:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => Screen23Settings(
            onHomeTap: () => _navigateToShellTab(context, 0),
            onDiaryTap: () => _navigateToShellTab(context, 1),
            onScanAiTap: () => Navigator.of(context).pushNamed(foodScanner),
            onAnalyticsTap: () => _navigateToShellTab(context, 3),
            onNotificationsTap: () =>
                Navigator.of(context).pushNamed(notifications),
            onSignOut: () async {
              await AuthRepository.signOut();
              if (!context.mounted) return;
              Navigator.of(context).pushNamedAndRemoveUntil(
                signIn,
                (Route<dynamic> route) => false,
              );
            },
            onAccountDeleted: () async {
              await AuthRepository.signOut();
              if (!context.mounted) return;
              Navigator.of(context).pushNamedAndRemoveUntil(
                splash,
                (Route<dynamic> route) => false,
              );
            },
          ),
        );

      default:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) => Screen01SplashScreen(
            onGetStarted: () => Navigator.of(context).pushNamed(onboarding),
            onSignIn: () => Navigator.of(context).pushNamed(signIn),
            onAuthenticatedSession: (bool hasSetup) =>
                Navigator.of(context).pushNamedAndRemoveUntil(
              hasSetup ? homeDashboard : personalProfileSetup,
              (Route<dynamic> route) => false,
            ),
          ),
        );
    }
  }
}
