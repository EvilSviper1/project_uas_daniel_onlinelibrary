import 'package:flutter/material.dart';

import './pages/library/library_home_page.dart';
import './services/session_service.dart';
import './services/accessibility_settings_service.dart';

void main() {
  runApp(const OnlineLibraryApp());
}

class OnlineLibraryApp extends StatefulWidget {
  const OnlineLibraryApp({super.key});

  @override
  State<OnlineLibraryApp> createState() => _OnlineLibraryAppState();
}

class _OnlineLibraryAppState extends State<OnlineLibraryApp> {
  int? _savedUserId;
  String? _savedRole;
  bool _checkingSession = true;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final userId = await SessionService.getUserId();
    final role = await SessionService.getRole();
    await AccessibilitySettingsService.load();
    if (!mounted) return;
    setState(() {
      _savedUserId = userId;
      _savedRole = role;
      _checkingSession = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        AccessibilitySettingsService.themeMode,
        AccessibilitySettingsService.textScale,
        AccessibilitySettingsService.reduceMotion,
      ]),
      builder: (context, child) {
        final textScale = AccessibilitySettingsService.textScale.value;
        const lightSurface = Color(0xFFF8F7FB);
        const darkSurface = Color(0xFF17151A);
        final baseTheme = ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF7257A5),
            surface: Colors.white,
          ),
          scaffoldBackgroundColor: lightSurface,
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(6)),
              side: BorderSide(color: Color(0xFFE9E6EF)),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE1DEE8)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE1DEE8)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF7257A5), width: 2),
            ),
          ),
        );
        final darkTheme = ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF7257A5),
            brightness: Brightness.dark,
            surface: darkSurface,
          ),
          scaffoldBackgroundColor: darkSurface,
          cardTheme: CardThemeData(
            color: const Color(0xFF24212A),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: const BorderRadius.all(Radius.circular(6)),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFF24212A),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.2),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.2),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFB79AE8), width: 2),
            ),
          ),
        );
        return MaterialApp(
          title: 'Online Library',
          debugShowCheckedModeBanner: false,
          themeMode: AccessibilitySettingsService.themeMode.value,
          theme: baseTheme,
          darkTheme: darkTheme,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(
                  media.textScaler.scale(1) * textScale,
                ),
                disableAnimations:
                    media.disableAnimations ||
                    AccessibilitySettingsService.reduceMotion.value,
              ),
              child: child!,
            );
          },
          home: _checkingSession
              ? const Scaffold(body: Center(child: CircularProgressIndicator()))
              : LibraryHomePage(
                  userId: _savedUserId,
                  isLibrarian: _savedRole == 'librarian',
                  isAdmin: _savedRole == 'admin',
                ),
        );
      },
    );
  }
}
