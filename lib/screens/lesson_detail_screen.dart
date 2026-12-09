import 'dart:async';

import 'package:flutter/material.dart';
import '../app_state.dart';
import '../data/lessons_data.dart';
import '../data/translations.dart';

/// One lesson: Arabic text, transliteration, explanation, listen button,
/// mark-as-complete, and previous / next navigation.
class LessonDetailScreen extends StatefulWidget {
  final AppState state;
  final int lessonId;

  const LessonDetailScreen({
    super.key,
    required this.state,
    required this.lessonId,
  });

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  bool _speaking = false;
  bool _audioFailed = false;

  Future<void> _listen(String arabic) async {
    setState(() {
      _speaking = true;
      _audioFailed = false;
    });
    final ok = await widget.state.tts.speakArabic(arabic);
    if (mounted) {
      setState(() {
        _speaking = false;
        _audioFailed = !ok;
      });
    }
  }

  @override
  void dispose() {
    widget.state.tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.state.lang;
    final lesson = allLessons.firstWhere((l) => l.id == widget.lessonId);
    final done = widget.state.progress.isComplete(lesson.id);
    final hasPrev = lesson.id > 1;
    final hasNext = lesson.id < allLessons.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('${t('lesson', lang)} ${lesson.id}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              lesson.titleIn(lang),
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Card(
              color: const Color(0xFFF4FBF7),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  lesson.arabic,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(fontSize: 32, height: 2.0),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              lesson.transliteration,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontStyle: FontStyle.italic,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              lesson.explanationIn(lang),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _speaking ? null : () => _listen(lesson.arabic),
              icon: Icon(_speaking ? Icons.hourglass_top : Icons.volume_up),
              label: Text(t('listen', lang)),
            ),
            if (_audioFailed)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  t('audioNote', lang),
                  style: const TextStyle(color: Colors.orange),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  t('audioNote', lang),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 20),
            FilledButton.tonalIcon(
              onPressed: () => unawaited(
                widget.state.toggleComplete(lesson.id).then((_) {
                  if (mounted) setState(() {});
                }),
              ),
              icon: Icon(done ? Icons.check_circle : Icons.check_circle_outline),
              label: Text(
                done ? t('alreadyDone', lang) : t('markComplete', lang),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (hasPrev)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LessonDetailScreen(
                            state: widget.state,
                            lessonId: lesson.id - 1,
                          ),
                        ),
                      ),
                      child: Text(t('previousLesson', lang)),
                    ),
                  ),
                if (hasPrev && hasNext) const SizedBox(width: 8),
                if (hasNext)
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LessonDetailScreen(
                            state: widget.state,
                            lessonId: lesson.id + 1,
                          ),
                        ),
                      ),
                      child: Text(t('nextLesson', lang)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
