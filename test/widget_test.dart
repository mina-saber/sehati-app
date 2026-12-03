import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sehati_app/app/app.dart';
import 'package:sehati_app/core/constants/app_constants.dart';
import 'package:sehati_app/core/theme/app_colors.dart';

void main() {
  testWidgets('SehatiApp builds with centralized theme and foundation shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SehatiApp());

    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    expect(app.theme?.colorScheme.primary, AppColors.primary);
    expect(app.theme?.scaffoldBackgroundColor, AppColors.background);
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text('Foundation & Design System Ready'), findsOneWidget);
  });
}
