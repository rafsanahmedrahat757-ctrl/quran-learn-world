import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'data/translations.dart';
import 'screens/shell_screen.dart';
import 'theme/app_theme.dart';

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
    _state.qari.dispose();
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final lang = _state.lang;
        return MaterialApp(
          title: t('appName', lang),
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
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: _state.themeMode,
          home: _state.loaded
              ? ShellScreen(state: _state)
              : const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                ),
        );
      },
    );
  }
}
