import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sehati_app/app/app.dart';
import 'package:sehati_app/app/app_routes.dart';
import 'package:sehati_app/core/theme/app_colors.dart';
import 'package:sehati_app/core/theme/app_theme.dart';
import 'package:sehati_app/features/onboarding/screens/screen_01_splash_screen.dart';
import 'package:sehati_app/features/onboarding/screens/screen_02_onboarding.dart';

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
}
