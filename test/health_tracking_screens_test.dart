import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sehati_app/features/health_tracking/screens/screen_16_healthy_alternatives.dart';
import 'package:sehati_app/features/health_tracking/screens/screen_17_weight_tracker.dart';

void main() {
  testWidgets('selecting a food alternative updates its button', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: Screen16HealthyAlternatives()),
    );
    await tester.scrollUntilVisible(
      find.text('Select Alternative'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Select Alternative'));
    await tester.pump();

    expect(find.text('Selected'), findsOneWidget);
  });

  testWidgets('weight stepper and save action update local history', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: Screen17WeightTracker()));
    await tester.ensureVisible(find.byTooltip('Increase weight by 0.1 kg'));
    await tester.tap(find.byTooltip('Increase weight by 0.1 kg'));
    await tester.pump();

    expect(find.text('61.3'), findsNWidgets(2));

    await tester.scrollUntilVisible(
      find.text('Save Weight Entry'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save Weight Entry'));
    await tester.pump();

    expect(find.text('6 entries'), findsOneWidget);
    expect(find.text('61.3 kg'), findsOneWidget);
  });
}
