import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/recitation_data.dart';

/// Choice chips for picking the Qari whose recitation is played.
class ReciterChips extends StatelessWidget {
  final AppState state;

  const ReciterChips({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final selected = reciterById(state.progress.reciter).folder;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final r in reciters)
          ChoiceChip(
            label: Text(r.nameFor(state.lang)),
            selected: selected == r.folder,
            onSelected: (_) {
              state.stopAudio();
              state.setReciter(r.folder);
            },
          ),
      ],
    );
  }
}
