import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:project_uas_daniel_onlinelibrary/pages/admin/admin_console_page.dart';

void main() {
  testWidgets('admin creates a librarian through the protected API', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'online_library_access_token': 'a' * 64,
    });
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Map<String, dynamic>? createdAccount;
    var getCount = 0;
    await http.runWithClient(
      () async {
        await tester.pumpWidget(const MaterialApp(home: AdminConsolePage()));
        await tester.pumpAndSettle();

        expect(find.text('No librarian accounts yet.'), findsOneWidget);

        await tester.enterText(find.byType(TextFormField).at(0), 'Alex Staff');
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'alex@example.test',
        );
        await tester.enterText(
          find.byType(TextFormField).at(2),
          'secure-pass-123',
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Create librarian'));
        await tester.pumpAndSettle();

        expect(createdAccount, {
          'full_name': 'Alex Staff',
          'email': 'alex@example.test',
          'password': 'secure-pass-123',
        });
        expect(find.text('Alex Staff'), findsOneWidget);
        expect(getCount, 2);
      },
      () => MockClient((request) async {
        expect(request.headers['authorization'], 'Bearer ${'a' * 64}');
        if (request.method == 'GET') {
          getCount++;
          return http.Response(
            jsonEncode({
              'status': 'success',
              'data': getCount == 1
                  ? []
                  : [
                      {
                        'id': 8,
                        'full_name': 'Alex Staff',
                        'email': 'alex@example.test',
                        'created_at': '2026-12-22 12:00:00',
                      },
                    ],
            }),
            200,
          );
        }

        createdAccount = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'status': 'success',
            'data': {'id': 8},
          }),
          201,
        );
      }),
    );
  });
}
