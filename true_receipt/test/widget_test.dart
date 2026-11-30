// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:true_receipt/core/constants/app_colors.dart';
import 'package:true_receipt/core/theme/app_theme_mode.dart';
import 'package:true_receipt/main.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'http://127.0.0.1:54321',
      publishableKey: 'test-publishable-key',
    );
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    AppThemeMode.isDarkMode.value = false;
  });

  testWidgets('TrueReceipt app launches on the dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TrueReceiptApp());
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();

    expect(find.text('Hello!'), findsOneWidget);
  });

  testWidgets('dark mode switch changes the app theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TrueReceiptApp());
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.text('Dark mode'))).brightness,
      Brightness.light,
    );

    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.text('Dark mode'))).brightness,
      Brightness.dark,
    );
    expect(AppColors.background, Colors.black);
  });
}
