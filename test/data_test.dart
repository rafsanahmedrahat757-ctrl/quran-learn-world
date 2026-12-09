import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_learn_world/data/lessons_data.dart';
import 'package:quran_learn_world/data/letters_data.dart';
import 'package:quran_learn_world/data/recitation_data.dart';
import 'package:quran_learn_world/logic/letter_quiz.dart';
import 'package:quran_learn_world/data/translations.dart';
import 'package:quran_learn_world/data/ui_extra.dart';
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

  test('there are 28 letters with unique names', () {
    expect(arabicLetters.length, 28);
    expect(arabicLetters.map((l) => l.nameEn).toSet().length, 28);
    expect(arabicLetters.map((l) => l.nameBn).toSet().length, 28);
    expect(arabicLetters.map((l) => l.char).toSet().length, 28);
  });

  test('letter quiz builds 10 valid questions', () {
    final qs = buildLetterQuiz(random: Random(7));
    expect(qs.length, 10);
    expect(qs.map((q) => q.answer.char).toSet().length, 10);
    for (final q in qs) {
      expect(q.options.length, 4);
      expect(q.options.toSet().length, 4);
      expect(q.correctIndex, greaterThanOrEqualTo(0));
      expect(q.options[q.correctIndex], q.answer);
    }
  });

  test('extra UI strings exist for every language', () {
    const langs = ['bn', 'en', 'ur', 'hi', 'id', 'ar'];
    for (final key in ['hello', 'navHome', 'alphabet', 'letterQuiz', 'quizGood']) {
      for (final lang in langs) {
        expect(t(key, lang), isNot(key), reason: '$key missing for $lang');
      }
    }
  });

  test('every extra UI string has all 6 languages', () {
    const langs = ['bn', 'en', 'ur', 'hi', 'id', 'ar'];
    for (final entry in extraStrings.entries) {
      for (final lang in langs) {
        expect(entry.value[lang], isNotNull,
            reason: '${entry.key} missing $lang');
        expect(entry.value[lang]!.isNotEmpty, true);
      }
    }
  });

  test('Qari ayah lines match the lesson text', () {
    for (final entry in lessonAyahs.entries) {
      final lesson = allLessons.firstWhere((l) => l.id == entry.key);
      expect(lesson.arabic.split('\n').length, entry.value.length,
          reason: 'lesson ${entry.key} lines vs ayahs');
    }
  });

  test('ayah URLs are built correctly', () {
    final url = ayahUrl(reciters.first, const AyahRef(1, 2));
    expect(url, 'https://everyayah.com/data/Alafasy_128kbps/001002.mp3');
    final url2 = ayahUrl(reciterById('Husary_128kbps'), const AyahRef(112, 4));
    expect(url2, 'https://everyayah.com/data/Husary_128kbps/112004.mp3');
    expect(reciterById('missing').folder, reciters.first.folder);
  });
}
