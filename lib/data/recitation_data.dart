// Real Qari recitations, streamed ayah by ayah from everyayah.com.
// No audio is bundled in the app. Only the Quran-text lessons have ayahs.

class AyahRef {
  final int surah;
  final int ayah;

  const AyahRef(this.surah, this.ayah);

  String get fileName =>
      '${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';
}

class Reciter {
  final String folder; // folder name on everyayah.com, also used as the id
  final String nameEn;
  final String nameBn;

  const Reciter(this.folder, this.nameEn, this.nameBn);

  String nameFor(String lang) => lang == 'bn' ? nameBn : nameEn;
}

const String defaultReciterId = 'Alafasy_128kbps';

const List<Reciter> reciters = [
  Reciter('Alafasy_128kbps', 'Mishary Alafasy', 'মিশারি রাশিদ আল-আফাসি'),
  Reciter('Husary_128kbps', 'Mahmoud Khalil Al-Husary', 'মাহমুদ খলিল আল-হুসারি'),
  Reciter('Abdul_Basit_Murattal_192kbps', 'Abdul Basit Abdus Samad',
      'আব্দুল বাসিত আব্দুস সামাদ'),
  Reciter('Abdurrahmaan_As-Sudais_192kbps', 'Abdurrahman As-Sudais',
      'আব্দুর রহমান আস-সুদাইস'),
  Reciter('Minshawy_Murattal_128kbps', 'Mohamed Siddiq Al-Minshawi',
      'মুহাম্মদ সিদ্দিক আল-মিনশাবি'),
  Reciter('Maher_AlMuaiqly_64kbps', 'Maher Al-Muaiqly', 'মাহের আল-মুআইক্বিলি'),
];

Reciter reciterById(String id) => reciters.firstWhere(
      (r) => r.folder == id,
      orElse: () => reciters.first,
    );

String ayahUrl(Reciter reciter, AyahRef ref) =>
    'https://everyayah.com/data/${reciter.folder}/${ref.fileName}';

/// Lesson id -> the ayah shown on each line of that lesson's Arabic text,
/// in the same order as the lines.
const Map<int, List<AyahRef>> lessonAyahs = {
  // Al-Fatiha 1-3 (ayah 1 is the Bismillah)
  23: [AyahRef(1, 1), AyahRef(1, 2), AyahRef(1, 3)],
  // Al-Fatiha 4-7
  24: [AyahRef(1, 4), AyahRef(1, 5), AyahRef(1, 6), AyahRef(1, 7)],
  // Al-Ikhlas 1-4
  25: [AyahRef(112, 1), AyahRef(112, 2), AyahRef(112, 3), AyahRef(112, 4)],
  // Al-Falaq 1-2, An-Nas 1-3
  26: [
    AyahRef(113, 1),
    AyahRef(113, 2),
    AyahRef(114, 1),
    AyahRef(114, 2),
    AyahRef(114, 3),
  ],
};
