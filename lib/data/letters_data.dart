// The 28 Arabic letters, with names for the alphabet chart and letter quiz.
// Names are original transliterations written for this project.

class ArabicLetter {
  final String char;
  final String nameEn;
  final String nameBn;

  const ArabicLetter(this.char, this.nameEn, this.nameBn);

  /// Name shown to the learner. Bangla gets Bangla names; every other
  /// language gets the Latin transliteration.
  String nameFor(String lang) => lang == 'bn' ? nameBn : nameEn;

  /// Connected forms, built with the zero-width joiner so the phone's
  /// text engine picks the right shape.
  String get isolated => char;
  String get initial => '$char‍';
  String get medial => '‍$char‍';
  String get finalForm => '‍$char';
}

const List<ArabicLetter> arabicLetters = [
  ArabicLetter('ا', 'Alif', 'আলিফ'),
  ArabicLetter('ب', 'Ba', 'বা'),
  ArabicLetter('ت', 'Ta', 'তা'),
  ArabicLetter('ث', 'Tha', 'ছা'),
  ArabicLetter('ج', 'Jeem', 'জিম'),
  ArabicLetter('ح', 'Ha (heavy)', 'হা (বড়)'),
  ArabicLetter('خ', 'Kha', 'খা'),
  ArabicLetter('د', 'Dal', 'দাল'),
  ArabicLetter('ذ', 'Dhal', 'জাল'),
  ArabicLetter('ر', 'Ra', 'রা'),
  ArabicLetter('ز', 'Zay', 'ঝা'),
  ArabicLetter('س', 'Seen', 'সিন'),
  ArabicLetter('ش', 'Sheen', 'শিন'),
  ArabicLetter('ص', 'Sad', 'সদ'),
  ArabicLetter('ض', 'Dad', 'দদ'),
  ArabicLetter('ط', 'Ta (heavy)', 'তা (মোটা)'),
  ArabicLetter('ظ', 'Zha', 'জা (মোটা)'),
  ArabicLetter('ع', 'Ayn', 'আইন'),
  ArabicLetter('غ', 'Ghayn', 'গইন'),
  ArabicLetter('ف', 'Fa', 'ফা'),
  ArabicLetter('ق', 'Qaf', 'কফ'),
  ArabicLetter('ك', 'Kaf', 'কাফ'),
  ArabicLetter('ل', 'Lam', 'লাম'),
  ArabicLetter('م', 'Meem', 'মিম'),
  ArabicLetter('ن', 'Noon', 'নুন'),
  ArabicLetter('و', 'Waw', 'ওয়াও'),
  ArabicLetter('ه', 'Ha (light)', 'হা (ছোট)'),
  ArabicLetter('ي', 'Ya', 'ইয়া'),
];
