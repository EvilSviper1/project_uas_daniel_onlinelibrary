import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccessibilitySettingsService {
  static final themeMode = ValueNotifier<ThemeMode>(ThemeMode.light);
  static final textScale = ValueNotifier<double>(1);
  static final readingTheme = ValueNotifier<String>('Light');
  static final reduceMotion = ValueNotifier<bool>(false);
  static final playbackSpeed = ValueNotifier<double>(1);
  static final captions = ValueNotifier<bool>(false);
  static final audioDescriptions = ValueNotifier<bool>(false);
  static final pageNumbers = ValueNotifier<bool>(true);
  static final autoScroll = ValueNotifier<bool>(false);
  static final keyboardShortcuts = ValueNotifier<bool>(true);

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final display = prefs.getString('settings_display') ?? 'Light';
    themeMode.value = switch (display) {
      'Dark' => ThemeMode.dark,
      'System' => ThemeMode.system,
      _ => ThemeMode.light,
    };
    final textSize = prefs.getString('settings_text_size') ?? 'Default';
    textScale.value = switch (textSize) {
      'Small' => 0.9,
      'Large' => 1.15,
      _ => 1,
    };
    readingTheme.value = prefs.getString('settings_reading_theme') ?? 'Light';
    reduceMotion.value = prefs.getBool('settings_reduce_motion') ?? false;
    playbackSpeed.value = _speedValue(
      prefs.getString('settings_playback_speed') ?? '1x',
    );
    captions.value = prefs.getBool('settings_captions') ?? false;
    audioDescriptions.value =
        prefs.getBool('settings_audio_descriptions') ?? false;
    pageNumbers.value = prefs.getBool('settings_page_numbers') ?? true;
    autoScroll.value = prefs.getBool('settings_auto_scroll') ?? false;
    keyboardShortcuts.value =
        prefs.getBool('settings_keyboard_shortcuts') ?? true;
  }

  static Future<void> save({
    required String display,
    required String textSize,
    required String readingTheme,
    required String playbackSpeed,
    required bool pageNumbers,
    required bool autoScroll,
    required bool reduceMotion,
    required bool captions,
    required bool audioDescriptions,
    required bool keyboardShortcuts,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await Future.wait([
      prefs.setString('settings_display', display),
      prefs.setString('settings_text_size', textSize),
      prefs.setString('settings_reading_theme', readingTheme),
      prefs.setString('settings_playback_speed', playbackSpeed),
      prefs.setBool('settings_page_numbers', pageNumbers),
      prefs.setBool('settings_auto_scroll', autoScroll),
      prefs.setBool('settings_reduce_motion', reduceMotion),
      prefs.setBool('settings_captions', captions),
      prefs.setBool('settings_audio_descriptions', audioDescriptions),
      prefs.setBool('settings_keyboard_shortcuts', keyboardShortcuts),
    ]);
    if (saved.any((success) => !success)) {
      throw StateError(
        'One or more accessibility settings could not be saved.',
      );
    }

    themeMode.value = switch (display) {
      'Dark' => ThemeMode.dark,
      'System' => ThemeMode.system,
      _ => ThemeMode.light,
    };
    textScale.value = switch (textSize) {
      'Small' => 0.9,
      'Large' => 1.15,
      _ => 1,
    };
    AccessibilitySettingsService.readingTheme.value = readingTheme;
    AccessibilitySettingsService.reduceMotion.value = reduceMotion;
    AccessibilitySettingsService.playbackSpeed.value = _speedValue(
      playbackSpeed,
    );
    AccessibilitySettingsService.captions.value = captions;
    AccessibilitySettingsService.audioDescriptions.value = audioDescriptions;
    AccessibilitySettingsService.pageNumbers.value = pageNumbers;
    AccessibilitySettingsService.autoScroll.value = autoScroll;
    AccessibilitySettingsService.keyboardShortcuts.value = keyboardShortcuts;
  }

  static double _speedValue(String value) {
    return double.tryParse(value.replaceAll('x', '').trim()) ?? 1;
  }
}
