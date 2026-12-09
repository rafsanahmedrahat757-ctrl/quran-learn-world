import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/translations.dart';
import '../models/models.dart';

/// Wrap of choice chips, one per supported language.
class LanguageChips extends StatelessWidget {
  final AppState state;

  const LanguageChips({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final l in supportedLanguages)
          ChoiceChip(
            label: Text(l.nativeName),
            selected: state.lang == l.code,
            onSelected: (_) => state.setLanguage(l.code),
          ),
      ],
    );
  }
}

/// Bottom sheet for quickly changing the language.
Future<void> showLanguageSheet(BuildContext context, AppState state) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      return ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('selectLanguage', state.lang),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 16),
                  LanguageChips(state: state),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
