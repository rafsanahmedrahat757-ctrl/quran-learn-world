import 'package:flutter_test/flutter_test.dart';
import 'package:quran_learn_world/data/lessons_data.dart';
import 'package:quran_learn_world/data/translations.dart';
import 'package:quran_learn_world/models/models.dart';

void main() {
  test('all 27 lessons exist in order', () {
    expect(allLessons.length, 27);
    for (var i = 0; i < 27; i++) {
      expect(allLessons[i].id, i + 1);
    }
  });

  test('every lesson has a title and explanation in all 6 languages', () {
    const langs = ['bn', 'en', 'ur', 'hi', 'id', 'ar'];
    for (final lesson in allLessons) {
      for (final lang in langs) {
        expect(lesson.title[lang], isNotNull,
            reason: 'lesson ${lesson.id} missing title in $lang');
        expect(lesson.title[lang]!.isNotEmpty, true);
        expect(lesson.explanation[lang], isNotNull,
            reason: 'lesson ${lesson.id} missing explanation in $lang');
        expect(lesson.explanation[lang]!.isNotEmpty, true);
      }
      expect(lesson.arabic.isNotEmpty, true);
    }
  });

  test('lessons are grouped into 4 parts as specified', () {
    expect(allLessons.where((l) => l.part == 1).length, 9);
    expect(allLessons.where((l) => l.part == 2).length, 7);
    expect(allLessons.where((l) => l.part == 3).length, 6);
    expect(allLessons.where((l) => l.part == 4).length, 5);
  });

  test('quiz has 5 questions with valid answers', () {
    expect(quizQuestions.length, 5);
    for (final q in quizQuestions) {
      expect(['a', 'b', 'c'], contains(q.correctKey));
    }
  });

  test('six languages are supported', () {
    expect(supportedLanguages.length, 6);
    expect(
      supportedLanguages.map((l) => l.code).toSet(),
      {'bn', 'en', 'ur', 'hi', 'id', 'ar'},
    );
  });

  test('UI strings exist for every language', () {
    const langs = ['bn', 'en', 'ur', 'hi', 'id', 'ar'];
    for (final entry in uiStrings.entries) {
      for (final lang in langs) {
        expect(entry.value[lang], isNotNull,
            reason: 'UI string ${entry.key} missing $lang');
      }
    }
  });
}
