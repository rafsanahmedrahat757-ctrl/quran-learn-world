import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../data/lessons_data.dart';
import '../data/translations.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Opens the lesson screen for [lessonId].
Future<void> openLesson(BuildContext context, AppState state, int lessonId) {
  return Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => LessonDetailScreen(state: state, lessonId: lessonId),
    ),
  );
}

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
  late int _id = widget.lessonId;

  AppState get _state => widget.state;

  Lesson get _lesson => allLessons.firstWhere(
        (l) => l.id == _id,
        orElse: () => allLessons.first,
      );

  @override
  void dispose() {
    _state.tts.stop();
    super.dispose();
  }

  void _go(int id) {
    if (id < 1 || id > allLessons.length) return;
    _state.tts.stop();
    setState(() => _id = id);
  }

  Future<void> _speak({bool slow = false}) async {
    final text = _lesson.arabic.replaceAll('—', '،').replaceAll('\n', ' . ');
    final ok = await _state.speak(text, slow: slow);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t('noVoice', _state.lang))));
    }
  }

  Future<void> _toggleComplete() async {
    final nowDone = await _state.toggleComplete(_id);
    HapticFeedback.mediumImpact();
    if (!mounted || !nowDone) return;
    final lang = _state.lang;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(t('lessonComplete', lang)),
          action: _id < allLessons.length
              ? SnackBarAction(
                  label: t('next', lang),
                  onPressed: () => _go(_id + 1),
                )
              : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final lang = _state.lang;
        final lesson = _lesson;
        final done = _state.progress.isComplete(lesson.id);
        final scale = _state.progress.arabicScale;
        final color = partColor(lesson.part);
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final isLong = lesson.arabic.length > 40;

        return Scaffold(
          body: Column(
            children: [
              HeaderBanner(
                bottomRadius: 28,
                padding: const EdgeInsets.fromLTRB(8, 8, 20, 20),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.maybePop(context),
                            icon: const Icon(Icons.arrow_back_rounded),
                            color: Colors.white,
                          ),
                          Expanded(
                            child: Text(
                              '${t('part', lang)} ${lesson.part} · ${partTitle(lesson.part, lang)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.goldSoft,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          InfoPill(
                            icon: Icons.bookmark_rounded,
                            text: '${lesson.id}/${allLessons.length}',
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 6, 0, 0),
                        child: Text(
                          lesson.titleIn(lang),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 14, 0, 0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: lesson.id / allLessons.length,
                            minHeight: 6,
                            color: AppColors.gold,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: ListView(
                    key: ValueKey<int>(lesson.id),
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
                    children: [
                      // ---- Arabic card ----
                      AppCard(
                        borderColor: AppColors.gold,
                        radius: 28,
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                        child: Column(
                          children: [
                            Text(
                              lesson.arabic,
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: arabicStyle(
                                context,
                                size: isLong ? 28 : 40,
                                scale: scale,
                                color: color,
                                weight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Divider(
                              color: scheme.outlineVariant,
                              height: 24,
                            ),
                            Text(
                              lesson.transliteration,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: scheme.onSurfaceVariant,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      // ---- audio controls ----
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _speak,
                              icon: const Icon(Icons.volume_up_rounded),
                              label: Text(t('listen', lang)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.tonalIcon(
                              onPressed: () => _speak(slow: true),
                              icon: const Icon(Icons.slow_motion_video_rounded),
                              label: Text(t('listenSlow', lang)),
                            ),
                          ),
                          ValueListenableBuilder<bool>(
                            valueListenable: _state.tts.speaking,
                            builder: (context, speaking, _) {
                              if (!speaking) return const SizedBox.shrink();
                              return Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 8,
                                ),
                                child: IconButton.filledTonal(
                                  onPressed: _state.tts.stop,
                                  tooltip: t('stop', lang),
                                  icon: const Icon(Icons.stop_rounded),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            Icons.format_size_rounded,
                            size: 20,
                            color: scheme.onSurfaceVariant,
                          ),
                          Expanded(
                            child: Slider(
                              value: scale,
                              min: 0.8,
                              max: 1.6,
                              divisions: 8,
                              onChanged: _state.setArabicScale,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // ---- explanation ----
                      AppCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.lightbulb_rounded,
                                  color: AppColors.gold,
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  t('lesson', lang),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              lesson.explanationIn(lang),
                              style: theme.textTheme.bodyLarge?.copyWith(
                                height: 1.75,
                                fontSize: 16.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        t('audioNote', lang),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: Row(
                children: [
                  OutlinedButton(
                    onPressed: _id > 1 ? () => _go(_id - 1) : null,
                    child: const Icon(Icons.chevron_left_rounded),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: done
                        ? FilledButton.tonalIcon(
                            onPressed: _toggleComplete,
                            icon: const Icon(Icons.check_circle_rounded),
                            label: Text(t('alreadyDone', lang)),
                          )
                        : FilledButton.icon(
                            onPressed: _toggleComplete,
                            icon: const Icon(Icons.check_circle_outline_rounded),
                            label: Text(t('markComplete', lang)),
                          ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed:
                        _id < allLessons.length ? () => _go(_id + 1) : null,
                    child: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
