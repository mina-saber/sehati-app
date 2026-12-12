import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sehati_app/app/app.dart';
import 'package:sehati_app/app/app_routes.dart';
import 'package:sehati_app/core/supabase/supabase_service.dart';
import 'package:sehati_app/core/theme/app_colors.dart';
import 'package:sehati_app/core/theme/app_theme.dart';
import 'package:sehati_app/features/dashboard/data/dashboard_mock_data.dart';
import 'package:sehati_app/features/onboarding/screens/screen_01_splash_screen.dart';
import 'package:sehati_app/features/onboarding/screens/screen_02_onboarding.dart';
import 'package:sehati_app/features/profile/data/profile_mock_data.dart';
import 'package:sehati_app/features/user_setup/data/user_setup_mock_data.dart';
import 'package:sehati_app/features/user_setup/data/user_setup_models.dart';
import 'package:sehati_app/shared/repositories/auth_repository.dart';
import 'package:sehati_app/shared/repositories/daily_sync_notifier.dart';
import 'package:sehati_app/shared/repositories/daily_tracking_repository.dart';
import 'package:sehati_app/shared/repositories/health_progress_repository.dart';
import 'package:sehati_app/shared/repositories/user_profile_repository.dart';

Future<void> _loadBundleFonts() async {
  Future<void> loadFamily(String family, List<String> paths) async {
    final FontLoader loader = FontLoader(family);
    for (final String path in paths) {
      final Uint8List bytes = await File(path).readAsBytes();
      loader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await loadFamily('PlusJakartaSans', <String>[
    'assets/fonts/PlusJakartaSans-Regular.ttf',
    'assets/fonts/PlusJakartaSans-Medium.ttf',
    'assets/fonts/PlusJakartaSans-SemiBold.ttf',
    'assets/fonts/PlusJakartaSans-Bold.ttf',
  ]);
  await loadFamily('Inter', <String>[
    'assets/fonts/Inter-Regular.ttf',
    'assets/fonts/Inter-Medium.ttf',
    'assets/fonts/Inter-SemiBold.ttf',
  ]);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadBundleFonts();
  });
  testWidgets('SehatiApp boots on SplashScreen with unified theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SehatiApp());
    await tester.pump(const Duration(milliseconds: 100));

    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    expect(app.theme?.colorScheme.primary, AppColors.primary);
    expect(app.theme?.scaffoldBackgroundColor, AppColors.background);
    expect(find.byType(Screen01SplashScreen), findsOneWidget);

    await tester.tap(find.textContaining('Get Started'));
    await tester.pumpAndSettle();
    expect(find.byType(Screen02Onboarding), findsOneWidget);
  });

  group('All 23 routes build cleanly without overflow on compact & standard phones', () {
    const List<String> allRoutes = <String>[
      AppRoutes.splash,
      AppRoutes.onboarding,
      AppRoutes.signIn,
      AppRoutes.signUp,
      AppRoutes.forgotPassword,
      AppRoutes.personalProfileSetup,
      AppRoutes.healthAndGoalsSetup,
      AppRoutes.aiPersonalizedPlan,
      AppRoutes.homeDashboard,
      AppRoutes.foodScanner,
      AppRoutes.foodAnalysisResult,
      AppRoutes.addFoodManually,
      AppRoutes.foodDiary,
      AppRoutes.nutritionDetails,
      AppRoutes.mealPlanner,
      AppRoutes.healthyAlternatives,
      AppRoutes.weightTracker,
      AppRoutes.progressAndPrediction,
      AppRoutes.activityTracker,
      AppRoutes.aiNutritionAssistant,
      AppRoutes.notifications,
      AppRoutes.profileAndSettings,
      AppRoutes.settings,
    ];

    for (final Size screenSize in const <Size>[
      Size(360, 740),
      Size(412, 915),
    ]) {
      for (final String routeName in allRoutes) {
        testWidgets(
          'Route $routeName renders without error at ${screenSize.width.toInt()}x${screenSize.height.toInt()}',
          (WidgetTester tester) async {
            tester.view.physicalSize = screenSize;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);

            await tester.pumpWidget(
              MaterialApp(
                theme: AppTheme.lightTheme,
                initialRoute: routeName,
                onGenerateRoute: AppRoutes.onGenerateRoute,
              ),
            );
            await tester.pump(const Duration(milliseconds: 300));
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });

  group('Supabase repositories offline safety & plan computation', () {
    test('SupabaseService & AuthRepository fail safely when uninitialized', () async {
      expect(SupabaseService.isInitialized, isFalse);
      expect(SupabaseService.clientOrNull, isNull);
      expect(await AuthRepository.hasCompletedSetup(), isFalse);

      final ProfileOverviewData fallbackProfile =
          await UserProfileRepository.fetchProfileOverview();
      expect(fallbackProfile.fullName, ProfileMockData.initialProfileOverview.fullName);
    });

    test('buildPlanFromSetup computes dynamic TDEE and calorie targets', () {
      const UserProfileSetupData profile = UserProfileSetupData(
        unitSystem: MeasurementUnit.metric,
        biologicalSex: BiologicalSex.male,
        age: 30,
        heightCm: 180,
        weightKg: 85,
        activityLevel: ActivityLevel.moderate,
        estimatedBmr: 1825,
      );
      final HealthGoalsSetupData goals = HealthGoalsSetupData(
        goalFocus: HealthGoalFocus.lose,
        unitSystem: MeasurementUnit.metric,
        currentWeightKg: 85,
        targetWeightKg: 78,
        dietaryPreferenceId: 'balanced',
        selectedAllergies: const <String>[],
        mealCadenceId: '3m1s',
        paceSummary: UserSetupMockData.computePaceSummary(
          goal: HealthGoalFocus.lose,
          currentWeightKg: 85,
          targetWeightKg: 78,
          unitSystem: MeasurementUnit.metric,
        ),
      );

      final PersonalizedPlanModel plan =
          UserProfileRepository.buildPlanFromSetup(
        firstName: 'Mina',
        profile: profile,
        goals: goals,
      );

      expect(plan.userName, 'Mina');
      expect(plan.maintenanceTdeeKcal, greaterThan(2500));
      expect(plan.calorieDeficitKcal, 400);
      expect(
        plan.dailyCalorieTarget,
        plan.maintenanceTdeeKcal - plan.calorieDeficitKcal,
      );
      expect(plan.proteinGrams, greaterThan(100));
    });

    test('Daily & Health repositories degrade safely when offline', () async {
      final dashboard = await DailyTrackingRepository.fetchDashboardState();
      expect(dashboard.meals, isNotEmpty);

      final diaryDays = await DailyTrackingRepository.fetchFoodDiaryDays();
      expect(diaryDays.length, greaterThanOrEqualTo(3));

      final weights = await HealthProgressRepository.fetchWeightHistory();
      expect(weights.entries, isNotEmpty);

      final workouts = await HealthProgressRepository.fetchTodayWorkouts();
      expect(workouts, isNotEmpty);

      expect(
        DailyTrackingRepository.greetingForHour(9, 'Mina'),
        'Good morning, Mina',
      );
      expect(
        DailyTrackingRepository.greetingForHour(14, 'Kero'),
        'Good afternoon, Kero',
      );
      expect(
        DailyTrackingRepository.greetingForHour(20, 'Mina'),
        'Good evening, Mina',
      );

      final int before = DailySyncNotifier.instance.version;
      DailySyncNotifier.instance.notifyFoodChanged();
      expect(DailySyncNotifier.instance.version, before + 1);
    });
  });
}
