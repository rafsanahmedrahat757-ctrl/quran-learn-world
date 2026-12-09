import 'package:flutter/material.dart';
import '../app_state.dart';
import '../data/lessons_data.dart';
import '../data/translations.dart';
import '../widgets/language_selector.dart';
import 'lesson_detail_screen.dart';
import 'lessons_screen.dart';
import 'quiz_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppState state;

  const HomeScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final done = state.progress.completedCount;
    final total = allLessons.length;
    final fraction = total == 0 ? 0.0 : done / total;
    final nextId = state.progress.nextLessonId;
    final nextLesson = allLessons.firstWhere((l) => l.id == nextId);

    return Scaffold(
      appBar: AppBar(
        title: Text(t('appName', lang)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: t('settings', lang),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SettingsScreen(state: state),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t('tagline', lang),
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('selectLanguage', lang),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    LanguageSelector(state: state),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: const Color(0xFFE8F5EE),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${t('progress', lang)}: $done ${t('ofLessons', lang)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: fraction,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    const SizedBox(height: 12),
                    if (done == total)
                      Text(
                        t('greatJob', lang),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      )
                    else
                      FilledButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LessonDetailScreen(
                              state: state,
                              lessonId: nextLesson.id,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.play_arrow),
                        label: Text(
                          done == 0
                              ? t('startLearning', lang)
                              : '${t('continueLearning', lang)}: ${nextLesson.titleIn(lang)}',
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LessonsScreen(state: state, part: 3),
                      ),
                    ),
                    icon: const Icon(Icons.menu_book),
                    label: Text(t('tajweed', lang)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizScreen(state: state),
                      ),
                    ),
                    icon: const Icon(Icons.quiz),
                    label: Text(t('quiz', lang)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              t('lessons', lang),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            ...[1, 2, 3, 4].map((part) {
              final partLessons =
                  allLessons.where((l) => l.part == part).toList();
              final partDone =
                  partLessons.where((l) => state.progress.isComplete(l.id)).length;
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF0B7A4B),
                    foregroundColor: Colors.white,
                    child: Text('$part'),
                  ),
                  title: Text(
                    '${t('part', lang)} $part — ${partTitle(part, lang)}',
                  ),
                  subtitle: Text(
                    '$partDone / ${partLessons.length} ${t('completed', lang)}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LessonsScreen(state: state, part: part),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            Text(
              t('about', lang),
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
