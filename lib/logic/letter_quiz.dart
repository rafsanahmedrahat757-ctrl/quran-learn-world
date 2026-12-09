// Pure-Dart letter quiz generator (no Flutter imports, so it is easy to test).
import 'dart:math';

import '../data/letters_data.dart';

enum LetterQuestionType {
  /// Show the Arabic letter, learner picks its name.
  pickName,

  /// Show the name, learner picks the Arabic letter.
  pickLetter,
}

class LetterQuestion {
  final LetterQuestionType type;
  final ArabicLetter answer;
  final List<ArabicLetter> options; // 4 options, one of them is [answer]

  const LetterQuestion({
    required this.type,
    required this.answer,
    required this.options,
  });

  int get correctIndex => options.indexOf(answer);
}

/// Builds [count] questions. Each question has 4 distinct options and the
/// same letter is not used as the answer twice.
List<LetterQuestion> buildLetterQuiz({int count = 10, Random? random}) {
  final rnd = random ?? Random();
  final pool = List<ArabicLetter>.of(arabicLetters)..shuffle(rnd);
  final safeCount = min(count, pool.length);
  final questions = <LetterQuestion>[];
  for (var i = 0; i < safeCount; i++) {
    final answer = pool[i];
    final others = List<ArabicLetter>.of(arabicLetters)
      ..remove(answer)
      ..shuffle(rnd);
    final options = <ArabicLetter>[answer, ...others.take(3)]..shuffle(rnd);
    questions.add(
      LetterQuestion(
        type: i.isEven
            ? LetterQuestionType.pickName
            : LetterQuestionType.pickLetter,
        answer: answer,
        options: options,
      ),
    );
  }
  return questions;
}
