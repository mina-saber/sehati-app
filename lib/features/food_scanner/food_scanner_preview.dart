import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'data/food_analysis_mock_data.dart';
import 'screens/food_analysis_result_screen.dart';
import 'screens/food_scanner_screen.dart';

/// Standalone preview entry point for `food_scanner` (`Screen 10` -> `Screen 11`).
///
/// Run with:
/// `flutter run -d web-server --web-port 8090 -t lib/features/food_scanner/food_scanner_preview.dart`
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
            if (constraints.maxWidth > 520 && child != null) {
              return ColoredBox(
                color: AppColors.surfaceVariant,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430.0),
                    child: ClipRect(child: child),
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
