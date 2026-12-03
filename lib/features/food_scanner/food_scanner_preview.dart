import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_theme.dart';
import 'data/food_analysis_mock_data.dart';
import 'screens/food_analysis_result_screen.dart';
import 'screens/food_scanner_screen.dart';

/// Standalone preview entry point for `food_scanner` (`Screen 10` -> `Screen 11`).
///
/// Run on Windows desktop:
/// `flutter run -d windows -t lib/features/food_scanner/food_scanner_preview.dart`
void main() {
  runApp(const _FoodScannerPreviewApp());
}

class _FoodScannerPreviewApp extends StatelessWidget {
  const _FoodScannerPreviewApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '${AppConstants.appName} - Food Scanner Preview',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      builder: (BuildContext context, Widget? child) {
        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            if (constraints.maxWidth > 500 && child != null) {
              return ColoredBox(
                color: AppColors.border,
                child: Center(
                  child: Container(
                    width: 412.0,
                    height: (constraints.maxHeight - 32.0).clamp(620.0, 880.0),
                    padding: const EdgeInsets.all(10.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(36.0),
                      boxShadow: AppShadows.level2,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28.0),
                      child: child,
                    ),
                  ),
                ),
              );
            }
            return child ?? const SizedBox.shrink();
          },
        );
      },
      home: const _ScannerFlowPreviewHome(),
    );
  }
}

class _ScannerFlowPreviewHome extends StatelessWidget {
  const _ScannerFlowPreviewHome();

  @override
  Widget build(BuildContext context) {
    return FoodScannerScreen(
      onAnalyzeComplete: (FoodAnalysisResult result) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext routeContext) => FoodAnalysisResultScreen(
              initialResult: result,
              onBackPressed: () => Navigator.of(routeContext).pop(),
              onScanAnotherFood: () => Navigator.of(routeContext).pop(),
              onLogFood: (FoodAnalysisResult logged) {
                Navigator.of(routeContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Logged "${logged.mealTitle}" (+${logged.baseCalories} kcal)',
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
