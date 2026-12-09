import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/lessons_data.dart';
import '../data/letters_data.dart';
import '../data/translations.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'alphabet_screen.dart';
import 'letter_quiz_screen.dart';
import 'quiz_screen.dart';

/// Practice tab: alphabet chart and the two quizzes.
class PracticeScreen extends StatelessWidget {
  final AppState state;

  const PracticeScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final progress = state.progress;

    void open(Widget screen) {
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabHeader(title: t('navPractice', lang), subtitle: t('quizIntro', lang)),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
            children: [
              _PracticeCard(
                icon: Icons.abc_rounded,
                color: AppColors.gold,
                title: t('alphabet', lang),
                subtitle: t('alphabetIntro', lang),
                badge: '${arabicLetters.length}',
                onTap: () => open(AlphabetScreen(state: state)),
              ),
              const SizedBox(height: 12),
              _PracticeCard(
                icon: Icons.quiz_rounded,
                color: AppColors.gold,
                title: t('letterQuiz', lang),
                subtitle: t('letterQuizIntro', lang),
                badge: '${progress.letterBest}/10',
                badgeLabel: t('bestScore', lang),
                onTap: () => open(LetterQuizScreen(state: state)),
              ),
              const SizedBox(height: 12),
              _PracticeCard(
                icon: Icons.fact_check_rounded,
                color: AppColors.gold,
                title: t('lessonQuiz', lang),
                subtitle: t('quizIntro', lang),
                badge: '${progress.lessonBest}/${quizQuestions.length}',
                badgeLabel: t('bestScore', lang),
                onTap: () => open(QuizScreen(state: state)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PracticeCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String badge;
  final String? badgeLabel;
  final VoidCallback onTap;

  const _PracticeCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.onTap,
    this.badgeLabel,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            children: [
              Text(
                badge,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              if (badgeLabel != null)
                Text(
                  badgeLabel!,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 10.5,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
