// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:project_uas_daniel_onlinelibrary/main.dart';

void main() {
  testWidgets('Guest can open auth chooser from About header', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const OnlineLibraryApp());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Read. Play. Listen. Watch.'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'About'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in or register'), findsOneWidget);
  });
}
