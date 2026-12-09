import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'app_state.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const QuranLearnWorldApp());
}

class QuranLearnWorldApp extends StatefulWidget {
  const QuranLearnWorldApp({super.key});

  @override
  State<QuranLearnWorldApp> createState() => _QuranLearnWorldAppState();
}

class _QuranLearnWorldAppState extends State<QuranLearnWorldApp> {
  final AppState _state = AppState();

  @override
  void initState() {
    super.initState();
    unawaited(_state.init());
  }

  @override
  void dispose() {
    _state.tts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        final lang = _state.lang;
        return MaterialApp(
          title: 'Quran Learn World',
          debugShowCheckedModeBanner: false,
          locale: Locale(lang),
          supportedLocales: const [
            Locale('bn'),
            Locale('en'),
            Locale('ur'),
            Locale('hi'),
            Locale('id'),
            Locale('ar'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0B7A4B),
              brightness: Brightness.light,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF0B7A4B),
              foregroundColor: Colors.white,
              centerTitle: true,
            ),
            textTheme: const TextTheme(
              // Large, readable Arabic text in lesson cards.
              displayLarge: TextStyle(fontSize: 34, height: 1.8),
              displayMedium: TextStyle(fontSize: 28, height: 1.8),
            ),
          ),
          home: _state.loaded
              ? HomeScreen(state: _state)
              : const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                ),
        );
      },
    );
  }
}
