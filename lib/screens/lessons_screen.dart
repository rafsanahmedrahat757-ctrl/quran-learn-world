import 'package:flutter/material.dart';
import '../app_state.dart';
import '../data/lessons_data.dart';
import '../data/translations.dart';
import 'lesson_detail_screen.dart';

/// List of lessons in one part (1–4).
class LessonsScreen extends StatelessWidget {
  final AppState state;
  final int part;

  const LessonsScreen({super.key, required this.state, required this.part});

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final lessons = allLessons.where((l) => l.part == part).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('${t('part', lang)} $part — ${partTitle(part, lang)}'),
      ),
      body: ListView.builder(
        itemCount: lessons.length,
        itemBuilder: (context, index) {
          final lesson = lessons[index];
          final done = state.progress.isComplete(lesson.id);
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    done ? const Color(0xFF0B7A4B) : Colors.teal.shade100,
                foregroundColor: done ? Colors.white : Colors.teal.shade900,
                child: done
                    ? const Icon(Icons.check, size: 20)
                    : Text('${lesson.id}'),
              ),
              title: Text(lesson.titleIn(lang)),
              subtitle: Text(
                lesson.arabic,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 20, height: 1.6),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LessonDetailScreen(
                    state: state,
                    lessonId: lesson.id,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
