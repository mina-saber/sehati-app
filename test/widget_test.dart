import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:sehati_app/app/app.dart';
import 'package:sehati_app/app/app_routes.dart';
import 'package:sehati_app/core/localization/app_localizations.dart';
import 'package:sehati_app/core/supabase/supabase_service.dart';
import 'package:sehati_app/core/theme/app_colors.dart';
import 'package:sehati_app/core/theme/app_theme.dart';
import 'package:sehati_app/core/theme/app_theme_controller.dart';
import 'package:sehati_app/features/ai_assistant/screens/ai_nutrition_assistant_screen.dart';
import 'package:sehati_app/features/ai_assistant/services/ai_voice_service.dart';
import 'package:sehati_app/features/dashboard/data/dashboard_mock_data.dart';
import 'package:sehati_app/features/food_scanner/data/egyptian_food_catalog.dart';
import 'package:sehati_app/features/food_scanner/data/food_analysis_mock_data.dart';
import 'package:sehati_app/features/food_scanner/services/on_device_food_classifier.dart';
import 'package:sehati_app/features/progress_tracking/services/on_device_weight_predictor.dart';
import 'package:sehati_app/features/onboarding/screens/screen_01_splash_screen.dart';
import 'package:sehati_app/features/onboarding/screens/screen_02_onboarding.dart';
import 'package:sehati_app/features/profile/data/profile_mock_data.dart';
import 'package:sehati_app/features/profile/screens/screen_22_profile_and_settings.dart';
import 'package:sehati_app/features/profile/screens/screen_23_settings.dart';
import 'package:sehati_app/features/user_setup/data/user_setup_mock_data.dart';
import 'package:sehati_app/features/user_setup/data/user_setup_models.dart';
import 'package:sehati_app/shared/repositories/ai_scanner_repository.dart';
import 'package:sehati_app/shared/repositories/auth_repository.dart';
import 'package:sehati_app/shared/repositories/daily_sync_notifier.dart';
import 'package:sehati_app/shared/repositories/daily_tracking_repository.dart';
import 'package:sehati_app/shared/repositories/health_progress_repository.dart';
import 'package:sehati_app/shared/repositories/planner_and_assistant_repository.dart';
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

    test('AI Scanner, Planner & Assistant repositories degrade safely offline',
        () async {
      final scanResult = await AiScannerRepository.analyzeAndRecordScan();
      expect(scanResult.mealTitle, isNotEmpty);
      expect(scanResult.scanSessionId, isNull);

      final planDays = await PlannerAndAssistantRepository.fetchMealPlanDays();
      expect(planDays, isNotEmpty);

      final swaps =
          await PlannerAndAssistantRepository.fetchHealthyAlternatives();
      expect(swaps, isNotEmpty);

      final coach = await PlannerAndAssistantRepository.fetchCoachSession();
      expect(coach.messages, isNotEmpty);

      final reply = await PlannerAndAssistantRepository.sendCoachMessage(
        messageText: 'How much protein do I need for dinner?',
        balance: coach.balance,
      );
      expect(reply.text, isNotEmpty);

      final notifs = await PlannerAndAssistantRepository.fetchNotifications();
      expect(notifs, isNotEmpty);
    });
  });

  group('Modal sheet controller disposal regression', () {
    testWidgets(
      'Screen22 Edit Target sheet closes cleanly without disposed controller errors',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(412, 915));
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Screen22ProfileAndSettings(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Edit Target'));
        await tester.pumpAndSettle();
        expect(find.text('Edit Biological Targets'), findsOneWidget);

        await tester.tap(find.text('Save Target'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 120));
        await tester.pumpAndSettle();

        expect(find.text('Edit Biological Targets'), findsNothing);
      },
    );

    testWidgets(
      'Screen23 Edit Profile sheet closes cleanly without disposed controller errors',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(412, 915));
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Screen23Settings(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Edit Profile'));
        await tester.pumpAndSettle();
        expect(find.text('Edit Personal Information'), findsOneWidget);

        await tester.tap(find.text('Save Changes'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 120));
        await tester.pumpAndSettle();

        expect(find.text('Edit Personal Information'), findsNothing);
      },
    );
  });

  testWidgets(
    'AppLocaleController switches SehatiApp between EN (LTR) and AR (RTL)',
    (WidgetTester tester) async {
      await tester.pumpWidget(const SehatiApp());
      await tester.pump();
      expect(AppLocaleController.isArabic, isFalse);

      await AppLocaleController.setLocale(const Locale('ar'));
      await tester.pump();
      expect(AppLocaleController.isArabic, isTrue);
      expect(find.text('ابدأ الآن'), findsOneWidget);

      await AppLocaleController.setLocale(const Locale('en'));
      await tester.pump();
      expect(AppLocaleController.isArabic, isFalse);
    },
  );

  testWidgets(
    'AppThemeController switches SehatiApp between Light and Dark Mode',
    (WidgetTester tester) async {
      await tester.pumpWidget(const SehatiApp());
      await tester.pump();
      expect(AppThemeController.currentMode, ThemeMode.light);

      await AppThemeController.setAppearanceLabel('Dark Mode');
      await tester.pump();
      expect(AppThemeController.currentMode, ThemeMode.dark);
      final MaterialApp appDark = tester.widget<MaterialApp>(
        find.byType(MaterialApp),
      );
      expect(appDark.themeMode, ThemeMode.dark);
      expect(appDark.darkTheme?.brightness, Brightness.dark);

      await AppThemeController.setAppearanceLabel('Light Mode');
      await tester.pump();
      expect(AppThemeController.currentMode, ThemeMode.light);
    },
  );

  group('On-device food classifier & Egyptian food catalog', () {
    test(
      'preprocessImageToNchwFloat32 produces 1x3x224x224 normalized tensor',
      () {
        final img.Image solid = img.Image(width: 400, height: 300);
        img.fill(solid, color: img.ColorRgb8(255, 0, 0));
        final Uint8List pngBytes = Uint8List.fromList(img.encodePng(solid));

        final Float32List? tensor =
            OnDeviceFoodClassifier.preprocessImageToNchwFloat32(pngBytes);
        expect(tensor, isNotNull);
        expect(tensor!.length, 3 * 224 * 224);

        const int planeSize = 224 * 224;
        // Red pixel normalized: R=(1-0.485)/0.229, G=(0-0.456)/0.224, B=(0-0.406)/0.225
        expect(tensor[0], closeTo((1.0 - 0.485) / 0.229, 0.02));
        expect(tensor[planeSize], closeTo((0.0 - 0.456) / 0.224, 0.02));
        expect(tensor[2 * planeSize], closeTo((0.0 - 0.406) / 0.225, 0.02));
      },
    );

    test(
      'rankCandidatesFromLogits computes valid softmax probabilities & top-k',
      () {
        final List<String> classes = <String>[
          'bamia',
          'koshari',
          'molokhia',
        ];
        final List<FoodClassCandidate> ranked =
            OnDeviceFoodClassifier.rankCandidatesFromLogits(
          logits: const <double>[1.0, 5.0, 2.0],
          classes: classes,
          topK: 3,
        );
        expect(ranked.length, 3);
        expect(ranked.first.modelLabel, 'koshari');
        expect(ranked.first.confidence, greaterThan(0.9));
        final double sumProb = ranked.fold<double>(
          0.0,
          (double s, FoodClassCandidate c) => s + c.confidence,
        );
        expect(sumProb, closeTo(1.0, 1e-6));
      },
    );

    test(
      'EgyptianFoodCatalog maps all 24 classes and builds EN/AR results',
      () async {
        expect(EgyptianFoodCatalog.entries.length, 24);
        await AppLocaleController.setLocale(const Locale('en'));
        final FoodAnalysisResult enResult = EgyptianFoodCatalog.buildResult(
          fallbackTemplate: FoodAnalysisMockData.defaultAnalysisResult,
          modelLabel: 'koshari',
          confidence: 0.91,
          modelVersion: OnDeviceFoodClassifier.modelVersion,
        );
        expect(enResult.mealTitle, 'Egyptian Koshari');
        expect(enResult.baseCalories, 610);
        expect(enResult.confidencePercent, 91);

        await AppLocaleController.setLocale(const Locale('ar'));
        final FoodAnalysisResult arResult = EgyptianFoodCatalog.buildResult(
          fallbackTemplate: FoodAnalysisMockData.defaultAnalysisResult,
          modelLabel: 'koshari',
          confidence: 0.91,
          modelVersion: OnDeviceFoodClassifier.modelVersion,
        );
        expect(arResult.mealTitle, 'كشري مصري');
        await AppLocaleController.setLocale(const Locale('en'));
      },
    );
  });

  group('On-device ML weight prediction preprocessing & trajectory', () {
    test(
      'WeightModelMeta transforms 21 features including NaN trend into 26 floats',
      () async {
        final String rawMeta = await File(
          'assets/models/weight_model_meta.json',
        ).readAsString();
        final Map<String, dynamic> decoded =
            jsonDecode(rawMeta) as Map<String, dynamic>;
        final WeightModelMeta meta = WeightModelMeta.fromJson(decoded);
        expect(meta.transformedDim, 26);

        final WeightPredictionFeatures features =
            HealthProgressRepository.buildWeightPredictionFeatures(
          profileRow: <String, dynamic>{
            'age': 30,
            'biological_sex': 'male',
            'height_cm': 175,
            'activity_level': 'moderate',
            'current_weight_kg': 82.0,
          },
          goalRow: <String, dynamic>{
            'target_weight_kg': 75.0,
            'calorie_deficit_kcal': 450,
            'daily_calorie_target': 2100,
            'maintenance_tdee_kcal': 2550,
          },
        );
        expect(features.weightTrend7dKg, isNull);
        expect(features.activityLevel, 'moderately_active');

        final Float32List batch = meta.transformBatch(
          features,
          const <int>[7, 14, 21, 28],
        );
        expect(batch.length, 4 * 26);
        expect(batch.every((double v) => v.isFinite), isTrue);
      },
    );

    test(
      'buildForecastFromDeltas constructs 5-point weekly trajectory & rate',
      () {
        final WeightForecastResult forecast =
            OnDeviceWeightPredictor.buildForecastFromDeltas(
          currentWeightKg: 80.0,
          horizons: const <int>[7, 14, 21, 28],
          predictedDeltas: const <double>[-0.45, -0.92, -1.35, -1.80],
        );
        expect(forecast.predictedWeightKg, 78.2);
        expect(forecast.weeklyRateKg, -0.45);
        expect(forecast.trajectoryPoints.length, 5);
        expect(forecast.trajectoryPoints.first.weightKg, 80.0);
        expect(forecast.trajectoryPoints.last.weightKg, 78.2);
      },
    );
  });

  group('AI Coach voice & LLM helpers', () {
    test('containsArabic detects Arabic script cleanly', () {
      expect(AiVoiceService.containsArabic('مرحباً بك في صحتي'), isTrue);
      expect(AiVoiceService.containsArabic('Remaining 450 kcal'), isFalse);
    });

    test('voice STT/TTS methods degrade safely when offline', () async {
      expect(
        await PlannerAndAssistantRepository.transcribeVoiceAudio(
          Uint8List.fromList(<int>[1, 2, 3]),
        ),
        isNull,
      );
      expect(
        await PlannerAndAssistantRepository.synthesizeCoachSpeech('Hello'),
        isNull,
      );
    });
  });

  group('Health data export (PDF & CSV)', () {
    test('exportPersonalHealthData supports pdf and csv offline safely', () async {
      final HealthExportResult pdfResult =
          await UserProfileRepository.exportPersonalHealthData(format: 'pdf');
      expect(pdfResult.format, 'pdf');
      expect(pdfResult.fileName.endsWith('.pdf'), isTrue);
      expect(pdfResult.savedPath, isNotNull);
      final File pdfFile = File(pdfResult.savedPath!);
      expect(await pdfFile.exists(), isTrue);
      final Uint8List pdfBytes = await pdfFile.readAsBytes();
      expect(utf8.decode(pdfBytes.take(8).toList()), startsWith('%PDF-1.4'));

      final HealthExportResult csvResult =
          await UserProfileRepository.exportPersonalHealthData(format: 'csv');
      expect(csvResult.format, 'csv');
      expect(csvResult.fileName.endsWith('.csv'), isTrue);
      expect(csvResult.content, contains('SEHATI PROFILE & TARGETS'));
      expect(csvResult.savedPath, isNotNull);
      expect(await File(csvResult.savedPath!).exists(), isTrue);
    });
  });

  testWidgets(
    'AI Coach history sheet opens without overflow on compact 360x740 screens',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const AiNutritionAssistantScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Open Recent Questions modal sheet and verify no overflow occurs.
      await tester.tap(find.byIcon(Icons.chat_outlined));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
