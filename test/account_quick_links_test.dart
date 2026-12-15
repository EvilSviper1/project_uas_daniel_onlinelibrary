import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:project_uas_daniel_onlinelibrary/pages/account/account_page.dart';
import 'package:project_uas_daniel_onlinelibrary/pages/account/settings_page.dart';
import 'package:project_uas_daniel_onlinelibrary/services/session_service.dart';

void main() {
  testWidgets('account quick links navigate and open settings', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'online_library_user_id': 42});
    tester.view.physicalSize = const Size(1280, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var openedLibrary = false;
    var openedCatalog = false;
    await http.runWithClient(
      () async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark().copyWith(
              cardTheme: const CardThemeData(color: Color(0xFF24212A)),
            ),
            home: Scaffold(
              body: AccountPage(
                userId: 42,
                onLibrary: () => openedLibrary = true,
                onBrowse: () => openedCatalog = true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Quick links'), findsOneWidget);
        await tester.tap(find.widgetWithText(ListTile, 'My library'));
        expect(openedLibrary, isTrue);

        await tester.tap(
          find.widgetWithText(ListTile, 'Accessibility settings').last,
        );
        await tester.pumpAndSettle();
        expect(find.byType(SettingsPage), findsOneWidget);

        await tester.tap(find.widgetWithText(OutlinedButton, 'Account'));
        await tester.pumpAndSettle();
        expect(find.byType(SettingsPage), findsNothing);
        expect(find.byType(AccountPage), findsOneWidget);
        expect(await SessionService.getUserId(), 42);
        await tester.tap(find.widgetWithText(ListTile, 'Browse the catalog'));
        expect(openedCatalog, isTrue);
      },
      () => MockClient((request) async {
        final responseData = switch (request.url.path) {
          final path when path.endsWith('account.php') => {
            'full_name': 'Test Reader',
            'email': 'reader@example.test',
          },
          _ => [],
        };
        return http.Response(
          jsonEncode({'status': 'success', 'data': responseData}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
  });
}
