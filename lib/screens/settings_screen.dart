import 'package:flutter/material.dart';
import '../app_state.dart';
import '../data/translations.dart';
import '../widgets/language_selector.dart';

/// Settings: change language, reset progress, about this app.
class SettingsScreen extends StatefulWidget {
  final AppState state;

  const SettingsScreen({super.key, required this.state});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _resetDone = false;

  @override
  Widget build(BuildContext context) {
    final lang = widget.state.lang;
    return Scaffold(
      appBar: AppBar(title: Text(t('settings', lang))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            t('language', lang),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          LanguageSelector(state: widget.state),
          const SizedBox(height: 24),
          FilledButton.tonalIcon(
            onPressed: () async {
              await widget.state.resetProgress();
              if (mounted) setState(() => _resetDone = true);
            },
            icon: const Icon(Icons.refresh),
            label: Text(t('resetProgress', lang)),
          ),
          if (_resetDone)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                t('resetDone', lang),
                style: const TextStyle(color: Colors.green),
              ),
            ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(t('about', lang)),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Quran Learn World v1.0.0\nPackage: com.md.quranlearn.world',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
