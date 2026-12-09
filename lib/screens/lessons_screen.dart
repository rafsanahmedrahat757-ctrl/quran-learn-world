import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/lessons_data.dart';
import '../data/translations.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'lesson_detail_screen.dart';

class LessonsScreen extends StatefulWidget {
  final AppState state;

  /// 0 = show every part, 1..4 = start on one part.
  final int initialPart;

  const LessonsScreen({super.key, required this.state, this.initialPart = 0});

  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen> {
  late int _part = widget.initialPart;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final lang = state.lang;
    final progress = state.progress;
    final nextId = progress.nextLessonId;
    final lessons = _part == 0
        ? allLessons
        : allLessons.where((l) => l.part == _part).toList();

    final items = <Widget>[];
    var lastPart = -1;
    for (final lesson in lessons) {
      if (lesson.part != lastPart) {
        lastPart = lesson.part;
        items.add(_PartHeader(part: lesson.part, state: state));
      }
      items.add(
        _LessonTile(
          lesson: lesson,
          lang: lang,
          done: progress.isComplete(lesson.id),
          isNext: lesson.id == nextId && progress.completedCount < 27,
          onTap: () => openLesson(context, state, lesson.id),
        ),
      );
      items.add(const SizedBox(height: 10));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeaderBanner(
          bottomRadius: 28,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('lessons', lang),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${progress.completedCount} / ${allLessons.length} ${t('lessonsDone', lang)}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterPill(
                        label: t('allParts', lang),
                        selected: _part == 0,
                        onTap: () => setState(() => _part = 0),
                      ),
                      for (var p = 1; p <= 4; p++) ...[
                        const SizedBox(width: 8),
                        _FilterPill(
                          label: '${t('part', lang)} $p',
                          selected: _part == p,
                          onTap: () => setState(() => _part = p),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            children: items,
          ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.gold : Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.emeraldDeep : Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
          ),
        ),
      ),
    );
  }
}

class _PartHeader extends StatelessWidget {
  final int part;
  final AppState state;

  const _PartHeader({required this.part, required this.state});

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ids = allLessons.where((l) => l.part == part).map((l) => l.id);
    final total = ids.length;
    final done = state.progress.doneIn(ids);
    final color = partColor(part);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 28,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${t('part', lang)} $part · ${partTitle(part, lang)}',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
            ),
          ),
          Text(
            '$done/$total',
            style: TextStyle(color: color, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  final Lesson lesson;
  final String lang;
  final bool done;
  final bool isNext;
  final VoidCallback onTap;

  const _LessonTile({
    required this.lesson,
    required this.lang,
    required this.done,
    required this.isNext,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = partColor(lesson.part);
    final preview = lesson.arabic.split('\n').first;
    return AppCard(
      onTap: onTap,
      borderColor: isNext ? AppColors.gold : null,
      color: done ? color.withValues(alpha: 0.08) : null,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: done ? color : color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: done
                ? const Icon(Icons.check_rounded, color: Colors.white)
                : Text(
                    '${lesson.id}',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isNext)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      t('nextUp', lang),
                      style: const TextStyle(
                        color: Color(0xFFB8892B),
                        fontWeight: FontWeight.w800,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                Text(
                  lesson.titleIn(lang),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 110),
            child: Text(
              preview,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.rtl,
              style: arabicStyle(
                context,
                size: 20,
                color: scheme.onSurfaceVariant,
              ).copyWith(height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
