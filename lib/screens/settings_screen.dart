import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/translations.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../services/tts_service.dart';
import '../widgets/language_selector.dart';
import '../widgets/reciter_chips.dart';

class SettingsScreen extends StatelessWidget {
  final AppState state;

  const SettingsScreen({super.key, required this.state});

  Future<void> _confirmReset(BuildContext context) async {
    final lang = state.lang;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t('resetProgress', lang)),
        content: Text(t('confirmReset', lang)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(t('cancel', lang)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(t('delete', lang)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await state.resetProgress();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t('resetDone', lang))));
  }

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final progress = state.progress;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabHeader(title: t('settings', lang)),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            children: [
              // ---- language ----
              SectionTitle(t('language', lang)),
              AppCard(child: LanguageChips(state: state)),
              const SizedBox(height: 18),
              // ---- theme ----
              SectionTitle(t('theme', lang)),
              AppCard(
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment<String>(
                        value: 'system',
                        label: Text(t('themeSystem', lang)),
                      ),
                      ButtonSegment<String>(
                        value: 'light',
                        label: Text(t('themeLight', lang)),
                      ),
                      ButtonSegment<String>(
                        value: 'dark',
                        label: Text(t('themeDark', lang)),
                      ),
                    ],
                    selected: {progress.themeMode},
                    onSelectionChanged: (s) => state.setThemeMode(s.first),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              // ---- arabic text size ----
              SectionTitle(t('arabicSize', lang)),
              AppCard(
                child: Column(
                  children: [
                    Text(
                      'بِسْمِ اللَّهِ',
                      textDirection: TextDirection.rtl,
                      style: arabicStyle(
                        context,
                        size: 34,
                        scale: progress.arabicScale,
                        color: accentOf(context),
                        weight: FontWeight.w600,
                      ),
                    ),
                    Slider(
                      value: progress.arabicScale,
                      min: 0.8,
                      max: 1.6,
                      divisions: 8,
                      label: '${(progress.arabicScale * 100).round()}%',
                      onChanged: state.setArabicScale,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              // ---- speech speed ----
              SectionTitle(t('speechSpeed', lang)),
              AppCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.slow_motion_video_rounded,
                            color: scheme.onSurfaceVariant),
                        Expanded(
                          child: Slider(
                            value: progress.ttsRate,
                            min: 0.2,
                            max: 0.7,
                            divisions: 10,
                            onChanged: state.setTtsRate,
                          ),
                        ),
                        Icon(Icons.speed_rounded,
                            color: scheme.onSurfaceVariant),
                      ],
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        onPressed: () => state.speak('بِسْمِ اللَّهِ'),
                        icon: const Icon(Icons.volume_up_rounded),
                        label: Text(t('preview', lang)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              // ---- qari ----
              SectionTitle(t('reciter', lang)),
              AppCard(child: ReciterChips(state: state)),
              const SizedBox(height: 18),
              // ---- phone voice ----
              SectionTitle(t('voicePick', lang)),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('voiceDepth', lang),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Slider(
                            // left = deeper, right = lighter
                            value: progress.ttsPitch,
                            min: 0.3,
                            max: 1.2,
                            divisions: 9,
                            onChanged: state.setTtsPitch,
                            onChangeEnd: (_) =>
                                state.speak('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'),
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final p in <MapEntry<String, double>>[
                          MapEntry('voiceDeep', 0.4),
                          MapEntry('voiceMid', 0.65),
                          MapEntry('voiceNormal', 1.0),
                        ])
                          ChoiceChip(
                            label: Text(t(p.key, lang)),
                            selected: (progress.ttsPitch - p.value).abs() < 0.08,
                            onSelected: (_) async {
                              await state.setTtsPitch(p.value);
                              await state.speak(
                                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ');
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t('voiceInstall', lang),
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 12.5,
                        height: 1.5,
                      ),
                    ),
                    const Divider(height: 20),
                    _VoicePicker(state: state),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              // ---- reset ----
              AppCard(
                onTap: () => _confirmReset(context),
                child: Row(
                  children: [
                    Icon(Icons.restart_alt_rounded, color: scheme.error),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        t('resetProgress', lang),
                        style: TextStyle(
                          color: scheme.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              // ---- about ----
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            color: AppColors.gold),
                        const SizedBox(width: 10),
                        Text(
                          t('appName', lang),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'v2.0',
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      t('about', lang),
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Lists the Arabic voices installed on the phone so the learner can pick
/// a deep male voice for letters and signs.
class _VoicePicker extends StatefulWidget {
  final AppState state;

  const _VoicePicker({required this.state});

  @override
  State<_VoicePicker> createState() => _VoicePickerState();
}

class _VoicePickerState extends State<_VoicePicker> {
  List<TtsVoice>? _voices;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final voices = await widget.state.tts.arabicVoices();
    if (!mounted) return;
    setState(() => _voices = voices);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final lang = state.lang;
    final scheme = Theme.of(context).colorScheme;
    final voices = _voices;

    if (voices == null) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (voices.isEmpty) {
      return Text(
        t('voiceNone', lang),
        style: TextStyle(color: scheme.onSurfaceVariant, height: 1.5),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t('voiceHint', lang),
          style: TextStyle(color: scheme.onSurfaceVariant, height: 1.5),
        ),
        const SizedBox(height: 6),
        for (var i = 0; i < voices.length; i++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(
              '${t('voiceN', lang)} ${i + 1}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${voices[i].locale} · ${voices[i].name}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5),
            ),
            trailing: state.progress.ttsVoice == voices[i].name
                ? Icon(Icons.check_circle_rounded, color: accentOf(context))
                : const Icon(Icons.play_circle_outline_rounded),
            onTap: () async {
              await state.setTtsVoice(voices[i].name);
              await state.speak('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ');
            },
          ),
      ],
    );
  }
}
