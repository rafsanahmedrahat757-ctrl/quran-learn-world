// Main shell: bottom navigation between Home, Lessons, Practice, Settings.
import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/translations.dart';
import 'home_screen.dart';
import 'lessons_screen.dart';
import 'practice_screen.dart';
import 'settings_screen.dart';

class ShellScreen extends StatefulWidget {
  final AppState state;

  const ShellScreen({super.key, required this.state});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _tab = 0;

  /// Part filter shown on the Lessons tab (0 = all parts).
  int _lessonsPart = 0;

  /// Changes on every jump from Home so the Lessons tab resets its filter.
  int _lessonsNonce = 0;

  void _goToLessons([int part = 0]) {
    setState(() {
      _lessonsPart = part;
      _lessonsNonce++;
      _tab = 1;
    });
  }

  void _goToTab(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final lang = state.lang;
        return Scaffold(
          body: IndexedStack(
            index: _tab,
            children: [
              HomeScreen(
                state: state,
                onOpenLessons: _goToLessons,
                onOpenPractice: () => _goToTab(2),
              ),
              LessonsScreen(
                key: ValueKey<int>(_lessonsNonce),
                state: state,
                initialPart: _lessonsPart,
              ),
              PracticeScreen(state: state),
              SettingsScreen(state: state),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: _goToTab,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: t('navHome', lang),
              ),
              NavigationDestination(
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: const Icon(Icons.menu_book_rounded),
                label: t('navLessons', lang),
              ),
              NavigationDestination(
                icon: const Icon(Icons.extension_outlined),
                selectedIcon: const Icon(Icons.extension_rounded),
                label: t('navPractice', lang),
              ),
              NavigationDestination(
                icon: const Icon(Icons.tune_outlined),
                selectedIcon: const Icon(Icons.tune_rounded),
                label: t('navSettings', lang),
              ),
            ],
          ),
        );
      },
    );
  }
}
