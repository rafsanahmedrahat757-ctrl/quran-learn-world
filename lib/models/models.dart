// Data models for Quran Learn World.
// All lesson text in this app is original, written for this project.

/// One of the six supported UI languages.
class AppLanguage {
  final String code; // bn, en, ur, hi, id, ar
  final String nativeName; // name written in its own script
  final String englishName;
  final bool isRtl;

  const AppLanguage({
    required this.code,
    required this.nativeName,
    required this.englishName,
    this.isRtl = false,
  });
}

const List<AppLanguage> supportedLanguages = [
  AppLanguage(code: 'bn', nativeName: 'বাংলা', englishName: 'Bangla'),
  AppLanguage(code: 'en', nativeName: 'English', englishName: 'English'),
  AppLanguage(code: 'ur', nativeName: 'اردو', englishName: 'Urdu', isRtl: true),
  AppLanguage(code: 'hi', nativeName: 'हिन्दी', englishName: 'Hindi'),
  AppLanguage(code: 'id', nativeName: 'Bahasa Indonesia', englishName: 'Indonesian'),
  AppLanguage(code: 'ar', nativeName: 'العربية', englishName: 'Arabic', isRtl: true),
];

/// A single lesson. [title] and [explanation] are keyed by language code.
/// [arabic] is Quranic Arabic text (public domain) or Arabic letters.
class Lesson {
  final int id; // 1..27
  final int part; // 1..4
  final Map<String, String> title;
  final Map<String, String> explanation;
  final String arabic;
  final String transliteration;

  const Lesson({
    required this.id,
    required this.part,
    required this.title,
    required this.explanation,
    required this.arabic,
    required this.transliteration,
  });

  String titleIn(String lang) => title[lang] ?? title['en'] ?? '';
  String explanationIn(String lang) =>
      explanation[lang] ?? explanation['en'] ?? '';
}

/// One quiz question. [options] and [question] are keyed by language code.
class QuizQuestion {
  final Map<String, String> question;
  final Map<String, String> options; // keys: a, b, c
  final String correctKey; // 'a', 'b' or 'c'
  final String arabicHint;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctKey,
    this.arabicHint = '',
  });

  String questionIn(String lang) => question[lang] ?? question['en'] ?? '';
  String optionIn(String lang, String key) =>
      options['${lang}_$key'] ?? options['en_$key'] ?? '';
}
