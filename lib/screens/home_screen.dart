import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/lessons_data.dart';
import '../data/translations.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/language_selector.dart';
import 'alphabet_screen.dart';
import 'lesson_detail_screen.dart';
import 'letter_quiz_screen.dart';
import 'quiz_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppState state;

  /// Opens the Lessons tab; 0 = all parts, 1..4 = one part.
  final ValueChanged<int> onOpenLessons;
  final VoidCallback onOpenPractice;

  const HomeScreen({
    super.key,
    required this.state,
    required this.onOpenLessons,
    required this.onOpenPractice,
  });

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final progress = state.progress;
    final done = progress.completedCount;
    final total = allLessons.length;
    final fraction = total == 0 ? 0.0 : done / total;
    final allDone = done >= total;
    final next = allLessons.firstWhere(
      (l) => l.id == progress.nextLessonId,
      orElse: () => allLessons.first,
    );
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        HeaderBanner(
          backdrop: PositionedDirectional(
            end: -4,
            top: 30,
            child: Text(
              'اقْرَأْ',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontSize: 128,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: AppColors.gold.withValues(alpha: 0.10),
                fontFamilyFallback: arabicFontFallback,
              ),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t('hello', lang),
                            style: const TextStyle(
                              color: AppColors.goldSoft,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            t('appName', lang),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => showLanguageSheet(context, state),
                      tooltip: t('language', lang),
                      icon: const Icon(Icons.translate_rounded),
                      color: Colors.white,
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    ProgressRing(
                      value: fraction,
                      size: 108,
                      stroke: 10,
                      child: Text(
                        '${(fraction * 100).round()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$done / $total',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            t('lessonsDone', lang),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              InfoPill(
                                icon: Icons.local_fire_department_rounded,
                                text:
                                    '${progress.streak} ${t('dayStreak', lang)}',
                                background: AppColors.gold,
                                foreground: AppColors.ink,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  t('tagline', lang),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---- continue card ----
              AppCard(
                borderColor: AppColors.gold,
                onTap: () => openLesson(context, state, next.id),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: partColor(next.part),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        allDone
                            ? Icons.emoji_events_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            allDone
                                ? t('greatJob', lang)
                                : t('continueLearning', lang),
                            style: TextStyle(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${t('lesson', lang)} ${next.id}: ${next.titleIn(lang)}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              // ---- quick access ----
              SectionTitle(t('quickAccess', lang)),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.75,
                children: [
                  _QuickTile(
                    icon: Icons.abc_rounded,
                    label: t('alphabet', lang),
                    color: AppColors.gold,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => AlphabetScreen(state: state),
                      ),
                    ),
                  ),
                  _QuickTile(
                    icon: Icons.quiz_rounded,
                    label: t('letterQuiz', lang),
                    color: AppColors.gold,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => LetterQuizScreen(state: state),
                      ),
                    ),
                  ),
                  _QuickTile(
                    icon: Icons.record_voice_over_rounded,
                    label: t('tajweed', lang),
                    color: AppColors.gold,
                    onTap: () => onOpenLessons(3),
                  ),
                  _QuickTile(
                    icon: Icons.fact_check_rounded,
                    label: t('lessonQuiz', lang),
                    color: AppColors.gold,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => QuizScreen(state: state),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // ---- four stages ----
              SectionTitle(
                t('yourParts', lang),
                trailing: TextButton(
                  onPressed: () => onOpenLessons(0),
                  child: Text(t('allParts', lang)),
                ),
              ),
              for (var p = 1; p <= 4; p++) ...[
                _PartCard(state: state, part: p, onTap: () => onOpenLessons(p)),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 6),
              Text(
                t('dataOnDevice', lang),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _PartCard extends StatelessWidget {
  final AppState state;
  final int part;
  final VoidCallback onTap;

  const _PartCard({
    required this.state,
    required this.part,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ids = allLessons.where((l) => l.part == part).map((l) => l.id);
    final total = ids.length;
    final done = state.progress.doneIn(ids);
    final color = partColor(part);
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '$part',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  partTitle(part, lang),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                SlimBar(value: total == 0 ? 0 : done / total, color: color),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$done/$total',
            style: TextStyle(color: color, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
