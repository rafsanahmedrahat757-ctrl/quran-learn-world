import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../data/lessons_data.dart';
import '../data/translations.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// The 5-question lesson quiz (questions live in lessons_data.dart).
class QuizScreen extends StatefulWidget {
  final AppState state;

  const QuizScreen({super.key, required this.state});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const _good = Color(0xFF2E9E5B);
  static const _bad = Color(0xFFD0453F);

  int _index = 0;
  int _score = 0;
  String? _picked;

  AppState get _state => widget.state;
  bool get _finished => _index >= quizQuestions.length;

  void _pick(String key) {
    if (_picked != null) return;
    final q = quizQuestions[_index];
    HapticFeedback.lightImpact();
    setState(() {
      _picked = key;
      if (key == q.correctKey) _score++;
    });
  }

  Future<void> _next() async {
    if (_index + 1 < quizQuestions.length) {
      setState(() {
        _index++;
        _picked = null;
      });
    } else {
      setState(() => _index = quizQuestions.length);
      await _state.finishLessonQuiz(_score);
    }
  }

  void _restart() {
    setState(() {
      _index = 0;
      _score = 0;
      _picked = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = _state.lang;
    final total = quizQuestions.length;
    return Scaffold(
      body: Column(
        children: [
          SubPageHeader(
            title: t('lessonQuiz', lang),
            subtitle: _finished
                ? null
                : '${t('question', lang)} ${_index + 1} / $total',
            bottom: _finished
                ? null
                : ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (_index + (_picked == null ? 0 : 1)) / total,
                      minHeight: 6,
                      color: AppColors.gold,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _finished
                  ? _buildResult(context, lang, total)
                  : _buildQuestion(context, lang, total),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestion(BuildContext context, String lang, int total) {
    final q = quizQuestions[_index];
    final theme = Theme.of(context);
    final answered = _picked != null;
    final right = answered && _picked == q.correctKey;

    return ListView(
      key: ValueKey<int>(_index),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
      children: [
        AppCard(
          radius: 28,
          borderColor: AppColors.gold,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            children: [
              if (q.arabicHint.isNotEmpty) ...[
                Text(
                  q.arabicHint,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: arabicStyle(
                    context,
                    size: 44,
                    color: AppColors.emerald,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Text(
                q.questionIn(lang),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final key in const ['a', 'b', 'c']) ...[
          _optionTile(lang, q.optionIn(lang, key), key, q.correctKey),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 4),
        AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: answered ? 1 : 0,
          child: Text(
            answered ? (right ? t('correct', lang) : t('wrong', lang)) : ' ',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: right ? _good : _bad,
              fontWeight: FontWeight.w800,
              fontSize: 15.5,
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: answered ? _next : null,
          child: Text(
            _index + 1 < total ? t('next', lang) : t('finish', lang),
          ),
        ),
      ],
    );
  }

  Widget _optionTile(String lang, String label, String key, String correct) {
    final answered = _picked != null;
    final isCorrect = key == correct;
    final isPicked = _picked == key;

    Color? fill;
    Color? border;
    IconData? icon;
    if (answered && isCorrect) {
      fill = _good.withValues(alpha: 0.16);
      border = _good;
      icon = Icons.check_circle_rounded;
    } else if (answered && isPicked) {
      fill = _bad.withValues(alpha: 0.14);
      border = _bad;
      icon = Icons.cancel_rounded;
    }

    return AppCard(
      color: fill,
      borderColor: border,
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      onTap: answered ? null : () => _pick(key),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          if (icon != null) Icon(icon, color: border),
        ],
      ),
    );
  }

  Widget _buildResult(BuildContext context, String lang, int total) {
    final fraction = total == 0 ? 0.0 : _score / total;
    final best = _state.progress.lessonBest;
    final theme = Theme.of(context);
    final message =
        fraction >= 0.7 ? t('quizGood', lang) : t('quizKeepGoing', lang);
    return ListView(
      key: const ValueKey<String>('result'),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 12),
        Center(
          child: ProgressRing(
            value: fraction,
            size: 170,
            stroke: 14,
            color: AppColors.emerald,
            trackColor: AppColors.emerald.withValues(alpha: 0.15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$_score/$total',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.emerald,
                  ),
                ),
                Text(t('yourScore', lang)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${t('bestScore', lang)}: $best/$total',
          textAlign: TextAlign.center,
          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed: _restart,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(t('tryAgain', lang)),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.check_rounded),
          label: Text(t('finish', lang)),
        ),
      ],
    );
  }
}
