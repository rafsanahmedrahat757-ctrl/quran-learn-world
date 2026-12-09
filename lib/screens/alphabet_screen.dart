import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/letters_data.dart';
import '../data/translations.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// All 28 letters. Tap one to see its name, its four forms and hear it.
class AlphabetScreen extends StatelessWidget {
  final AppState state;

  const AlphabetScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    return Scaffold(
      body: Column(
        children: [
          SubPageHeader(
            title: t('alphabet', lang),
            subtitle: t('alphabetIntro', lang),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.82,
              ),
              itemCount: arabicLetters.length,
              itemBuilder: (context, i) {
                final letter = arabicLetters[i];
                return AppCard(
                  radius: 18,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  onTap: () => _showLetter(context, letter),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        letter.char,
                        textDirection: TextDirection.rtl,
                        style: arabicStyle(
                          context,
                          size: 34,
                          color: accentOf(context),
                          weight: FontWeight.w700,
                        ).copyWith(height: 1.3),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        letter.nameFor(lang),
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showLetter(BuildContext context, ArabicLetter letter) {
    final lang = state.lang;
    state.speak(letter.char);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final scheme = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  letter.char,
                  textDirection: TextDirection.rtl,
                  style: arabicStyle(
                    sheetContext,
                    size: 84,
                    color: accentOf(sheetContext),
                    weight: FontWeight.w700,
                  ).copyWith(height: 1.3),
                ),
                Text(
                  letter.nameFor(lang),
                  style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                if (lang != 'en' && lang != 'bn')
                  Text(
                    letter.nameEn,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                const SizedBox(height: 18),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    t('forms', lang),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _FormBox(
                      label: t('formIsolated', lang),
                      text: letter.isolated,
                    ),
                    const SizedBox(width: 8),
                    _FormBox(
                      label: t('formInitial', lang),
                      text: letter.initial,
                    ),
                    const SizedBox(width: 8),
                    _FormBox(
                      label: t('formMedial', lang),
                      text: letter.medial,
                    ),
                    const SizedBox(width: 8),
                    _FormBox(
                      label: t('formFinal', lang),
                      text: letter.finalForm,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      final ok = await state.speak(letter.char);
                      if (!ok && sheetContext.mounted) {
                        ScaffoldMessenger.of(sheetContext).showSnackBar(
                          SnackBar(content: Text(t('noVoice', lang))),
                        );
                      }
                    },
                    icon: const Icon(Icons.volume_up_rounded),
                    label: Text(t('listen', lang)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FormBox extends StatelessWidget {
  final String label;
  final String text;

  const _FormBox({required this.label, required this.text});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              text,
              textDirection: TextDirection.rtl,
              style: arabicStyle(context, size: 32).copyWith(height: 1.4),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
