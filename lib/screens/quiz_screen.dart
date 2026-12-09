import 'package:flutter/material.dart';
import '../app_state.dart';
import '../data/lessons_data.dart';
import '../data/translations.dart';

/// Simple 5-question quiz from the original questions in lessons_data.dart.
class QuizScreen extends StatefulWidget {
  final AppState state;

  const QuizScreen({super.key, required this.state});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int _score = 0;
  String? _picked;
  bool _answered = false;

  void _pick(String key) {
    if (_answered) return;
    final q = quizQuestions[_index];
    setState(() {
      _picked = key;
      _answered = true;
      if (key == q.correctKey) _score++;
    });
  }

  void _next() {
    if (_index + 1 < quizQuestions.length) {
      setState(() {
        _index++;
        _picked = null;
        _answered = false;
      });
    } else {
      setState(() => _index = quizQuestions.length); // finished
    }
  }

  void _restart() {
    setState(() {
      _index = 0;
      _score = 0;
      _picked = null;
      _answered = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.state.lang;
    final finished = _index >= quizQuestions.length;

    return Scaffold(
      appBar: AppBar(title: Text(t('quiz', lang))),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: finished ? _buildResult(lang) : _buildQuestion(lang),
      ),
    );
  }

  Widget _buildQuestion(String lang) {
    final q = quizQuestions[_index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${t('quiz', lang)} ${_index + 1} / ${quizQuestions.length}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        if (q.arabicHint.isNotEmpty)
          Card(
            color: const Color(0xFFF4FBF7),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                q.arabicHint,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontSize: 28, height: 1.8),
              ),
            ),
          ),
        const SizedBox(height: 16),
        Text(
          q.questionIn(lang),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 20),
        ...['a', 'b', 'c'].map((key) {
          final isCorrect = q.correctKey == key;
          final isPicked = _picked == key;
          Color? bg;
          if (_answered && isCorrect) bg = Colors.green.shade100;
          if (_answered && isPicked && !isCorrect) bg = Colors.red.shade100;
          return Card(
            color: bg,
            child: ListTile(
              title: Text(q.optionIn(lang, key)),
              trailing: _answered && isCorrect
                  ? const Icon(Icons.check, color: Colors.green)
                  : _answered && isPicked
                      ? const Icon(Icons.close, color: Colors.red)
                      : null,
              onTap: () => _pick(key),
            ),
          );
        }),
        const Spacer(),
        if (_answered)
          FilledButton(
            onPressed: _next,
            child: Text(
              _index + 1 == quizQuestions.length
                  ? t('yourScore', lang)
                  : t('next', lang),
            ),
          ),
      ],
    );
  }

  Widget _buildResult(String lang) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.emoji_events, size: 72, color: Color(0xFF0B7A4B)),
        const SizedBox(height: 16),
        Text(
          '${t('yourScore', lang)}: $_score / ${quizQuestions.length}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          _score == quizQuestions.length
              ? t('greatJob', lang)
              : t('quizIntro', lang),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _restart,
          child: Text(t('tryAgain', lang)),
        ),
      ],
    );
  }
}
