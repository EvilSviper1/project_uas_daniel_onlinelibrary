import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:project_uas_daniel_onlinelibrary/main.dart';
import 'package:project_uas_daniel_onlinelibrary/pages/account/settings_page.dart';
import 'package:project_uas_daniel_onlinelibrary/services/accessibility_settings_service.dart';

void main() {
  testWidgets('settings persist and affect the reading preview', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SettingsPage(userId: 1)));
    await tester.pumpAndSettle();

    expect(find.text('Page 1 of 3'), findsOneWidget);
    expect(
      find.text(
        'At dusk, the old archive opened its doors. Every shelf held a story that had been waiting for the right reader.',
      ),
      findsOneWidget,
    );
    const autoScrollSwitch = ValueKey('settings-auto-scroll');
    await tester.tap(find.byKey(autoScrollSwitch));
    await tester.pump();
    expect(tester.widget<Switch>(find.byKey(autoScrollSwitch)).value, isTrue);
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text(
        'Mira followed a trail of violet dust between the stacks, listening as the quiet room began to hum.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(autoScrollSwitch));
    await tester.pump();
    await tester.tap(find.byTooltip('Previous page'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Dark').first);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Large'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Sepia'));
    await tester.tap(find.widgetWithText(ChoiceChip, '1.25x'));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('settings-page-numbers')));
    await tester.tap(find.byKey(const ValueKey('settings-captions')));
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings-audio-descriptions')),
    );
    await tester.tap(find.byKey(const ValueKey('settings-audio-descriptions')));
    await tester.pump();
    expect(find.text('The archive door opens.'), findsOneWidget);
    expect(
      find.text(
        'Audio description: A reader opens a book in a warmly lit archive.',
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byTooltip('Play sample'));
    await tester.tap(find.byTooltip('Play sample'));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.widget<Slider>(find.byType(Slider)).value, greaterThan(1));
    await tester.tap(find.byTooltip('Pause sample'));
    await tester.pump();

    await tester.ensureVisible(
      find.text(
        'At dusk, the old archive opened its doors. Every shelf held a story that had been waiting for the right reader.',
      ),
    );
    await tester.tap(
      find.text(
        'At dusk, the old archive opened its doors. Every shelf held a story that had been waiting for the right reader.',
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Mira followed a trail of violet dust between the stacks, listening as the quiet room began to hum.',
      ),
      findsOneWidget,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save settings'));
    await tester.tap(find.text('Save settings'));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('settings_display'), 'Dark');
    expect(preferences.getString('settings_text_size'), 'Large');
    expect(preferences.getString('settings_reading_theme'), 'Sepia');
    expect(preferences.getString('settings_playback_speed'), '1.25x');
    expect(preferences.getBool('settings_page_numbers'), isFalse);
    expect(preferences.getBool('settings_captions'), isTrue);
    expect(preferences.getBool('settings_audio_descriptions'), isTrue);
    expect(AccessibilitySettingsService.themeMode.value, ThemeMode.dark);
    expect(AccessibilitySettingsService.textScale.value, 1.15);
    expect(AccessibilitySettingsService.captions.value, isTrue);
    expect(AccessibilitySettingsService.audioDescriptions.value, isTrue);
    expect(find.text('Page 1 of 3'), findsNothing);

    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Mira followed a trail of violet dust between the stacks, listening as the quiet room began to hum.',
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Reset defaults'));
    await tester.tap(find.text('Reset defaults'));
    await tester.pumpAndSettle();
    expect(preferences.getString('settings_display'), 'Light');
    expect(preferences.getString('settings_text_size'), 'Default');
    expect(preferences.getBool('settings_page_numbers'), isTrue);
    expect(preferences.getBool('settings_keyboard_shortcuts'), isTrue);
  });

  testWidgets('saved display, text scale, and motion settings load app-wide', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'settings_display': 'Dark',
      'settings_text_size': 'Large',
      'settings_reduce_motion': true,
    });

    await tester.pumpWidget(const OnlineLibraryApp());
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Read. Play. Listen. Watch.'));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(MediaQuery.disableAnimationsOf(context), isTrue);
    expect(MediaQuery.textScalerOf(context).scale(10), greaterThan(10));
  });
}
