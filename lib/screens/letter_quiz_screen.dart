import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../data/translations.dart';
import '../logic/letter_quiz.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// 10 random questions: recognise a letter by its shape or by its name.
class LetterQuizScreen extends StatefulWidget {
  final AppState state;

  const LetterQuizScreen({super.key, required this.state});

  @override
  State<LetterQuizScreen> createState() => _LetterQuizScreenState();
}

class _LetterQuizScreenState extends State<LetterQuizScreen> {
  static const _good = Color(0xFF2E9E5B);
  static const _bad = Color(0xFFD0453F);

  late List<LetterQuestion> _questions = buildLetterQuiz();
  int _index = 0;
  int _score = 0;
  int? _picked;
  bool _finished = false;

  AppState get _state => widget.state;

  void _pick(int option) {
    if (_picked != null) return;
    final q = _questions[_index];
    final right = option == q.correctIndex;
    HapticFeedback.lightImpact();
    setState(() {
      _picked = option;
      if (right) _score++;
    });
  }

  Future<void> _next() async {
    if (_index + 1 < _questions.length) {
      setState(() {
        _index++;
        _picked = null;
      });
    } else {
      setState(() => _finished = true);
      await _state.finishLetterQuiz(_score);
    }
  }

  void _restart() {
    setState(() {
      _questions = buildLetterQuiz();
      _index = 0;
      _score = 0;
      _picked = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = _state.lang;
    final total = _questions.length;
    return Scaffold(
      body: Column(
        children: [
          SubPageHeader(
            title: t('letterQuiz', lang),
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
    final q = _questions[_index];
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pickName = q.type == LetterQuestionType.pickName;
    final answered = _picked != null;
    final right = answered && _picked == q.correctIndex;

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
              Text(
                pickName ? t('whichLetterIs', lang) : t('whichHasName', lang),
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              if (pickName)
                Text(
                  q.answer.char,
                  textDirection: TextDirection.rtl,
                  style: arabicStyle(
                    context,
                    size: 84,
                    color: accentOf(context),
                    weight: FontWeight.w700,
                  ).copyWith(height: 1.4),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Text(
                    q.answer.nameFor(lang),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: accentOf(context),
                    ),
                  ),
                ),
              if (pickName)
                IconButton.filledTonal(
                  onPressed: () => _state.speak(q.answer.char),
                  tooltip: t('listen', lang),
                  icon: const Icon(Icons.volume_up_rounded),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: pickName ? 2.1 : 1.45,
          children: [
            for (var i = 0; i < q.options.length; i++)
              _optionTile(context, lang, q, i, pickName),
          ],
        ),
        const SizedBox(height: 16),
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

  Widget _optionTile(
    BuildContext context,
    String lang,
    LetterQuestion q,
    int i,
    bool pickName,
  ) {
    final option = q.options[i];
    final answered = _picked != null;
    final isCorrect = i == q.correctIndex;
    final isPicked = _picked == i;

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
      padding: const EdgeInsets.all(8),
      onTap: answered ? null : () => _pick(i),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Center(
            child: pickName
                ? Text(
                    option.nameFor(lang),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  )
                : Text(
                    option.char,
                    textDirection: TextDirection.rtl,
                    style: arabicStyle(
                      context,
                      size: 46,
                      weight: FontWeight.w700,
                    ).copyWith(height: 1.4),
                  ),
          ),
          if (icon != null)
            PositionedDirectional(
              top: 0,
              end: 0,
              child: Icon(icon, color: border, size: 20),
            ),
        ],
      ),
    );
  }

  Widget _buildResult(BuildContext context, String lang, int total) {
    final fraction = total == 0 ? 0.0 : _score / total;
    final best = _state.progress.letterBest;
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
            color: accentOf(context),
            trackColor: accentOf(context).withValues(alpha: 0.15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$_score/$total',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: accentOf(context),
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
          label: Text(t('restart', lang)),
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
