import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sukjuba/app/suk_juba_app.dart';
import 'package:sukjuba/screens/onboarding_screen.dart';

void main() {
  testWidgets('SukJuba builds the app shell', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const SukJubaApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('Onboarding explains marketplace and safety', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));

    await tester.scrollUntilVisible(find.text('Local marketplace'), 500);
    expect(find.text('Local marketplace'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Trade carefully'), 250);
    expect(find.text('Trade carefully'), findsOneWidget);
  });
}
