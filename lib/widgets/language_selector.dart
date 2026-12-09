import 'dart:async';

import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models/models.dart';

/// Horizontal language chips used on Home and in Settings.
class LanguageSelector extends StatelessWidget {
  final AppState state;
  final bool compact;

  const LanguageSelector({super.key, required this.state, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: supportedLanguages.map((lang) {
        final selected = state.lang == lang.code;
        return ChoiceChip(
          label: Text(
            compact ? lang.nativeName : '${lang.nativeName} (${lang.englishName})',
          ),
          selected: selected,
          onSelected: (_) => unawaited(state.setLanguage(lang.code)),
        );
      }).toList(),
    );
  }
}
