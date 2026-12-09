// Local persistence: completed lessons, language, theme, text size,
// speech speed, daily streak and best quiz scores.
// Uses shared_preferences — data stays on the user's phone.
import 'package:shared_preferences/shared_preferences.dart';

class ProgressService {
  static const _completedKey = 'completed_lessons';
  static const _languageKey = 'selected_language';
  static const _themeKey = 'theme_mode';
  static const _arabicScaleKey = 'arabic_scale';
  static const _ttsRateKey = 'tts_rate';
  static const _streakKey = 'streak_count';
  static const _lastStudyKey = 'last_study_day';
  static const _letterBestKey = 'letter_quiz_best';
  static const _lessonBestKey = 'lesson_quiz_best';
  static const _reciterKey = 'reciter_id';
  static const _voiceKey = 'tts_voice_name';
  static const _pitchKey = 'tts_pitch';

  Set<int> _completed = {};
  String _language = 'bn';
  String _themeMode = 'dark'; // system | light | dark
  double _arabicScale = 1.0;
  double _ttsRate = 0.45;
  int _streak = 0;
  String _lastStudy = '';
  int _letterBest = 0;
  int _lessonBest = 0;
  String _reciter = 'Alafasy_128kbps';
  String _ttsVoice = '';
  double _ttsPitch = 0.6; // low pitch = deeper, more male-sounding voice

  Set<int> get completed => _completed;
  String get language => _language;
  String get themeMode => _themeMode;
  double get arabicScale => _arabicScale;
  double get ttsRate => _ttsRate;
  int get completedCount => _completed.length;
  int get letterBest => _letterBest;
  int get lessonBest => _lessonBest;
  String get reciter => _reciter;
  String get ttsVoice => _ttsVoice;
  double get ttsPitch => _ttsPitch;
  bool isComplete(int lessonId) => _completed.contains(lessonId);

  /// Number of completed lessons inside a list of lesson ids.
  int doneIn(Iterable<int> ids) => ids.where(_completed.contains).length;

  /// Next lesson the user has not finished yet (1..27), or 27 if all done.
  int get nextLessonId {
    for (var i = 1; i <= 27; i++) {
      if (!_completed.contains(i)) return i;
    }
    return 27;
  }

  /// Current daily streak. Shows 0 if the user missed yesterday.
  int get streak {
    final last = _parseDay(_lastStudy);
    if (last == null) return 0;
    final diff = _day(DateTime.now()).difference(last).inDays;
    return diff <= 1 ? _streak : 0;
  }

  /// True if the user already studied today.
  bool get studiedToday {
    final last = _parseDay(_lastStudy);
    return last != null && last == _day(DateTime.now());
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _completed = (prefs.getStringList(_completedKey) ?? [])
        .map((e) => int.tryParse(e) ?? 0)
        .where((e) => e >= 1 && e <= 27)
        .toSet();
    _language = prefs.getString(_languageKey) ?? 'bn';
    _themeMode = prefs.getString(_themeKey) ?? 'dark';
    _arabicScale = (prefs.getDouble(_arabicScaleKey) ?? 1.0).clamp(0.8, 1.6).toDouble();
    _ttsRate = (prefs.getDouble(_ttsRateKey) ?? 0.45).clamp(0.2, 0.7).toDouble();
    _streak = prefs.getInt(_streakKey) ?? 0;
    _lastStudy = prefs.getString(_lastStudyKey) ?? '';
    _letterBest = prefs.getInt(_letterBestKey) ?? 0;
    _lessonBest = prefs.getInt(_lessonBestKey) ?? 0;
    _reciter = prefs.getString(_reciterKey) ?? 'Alafasy_128kbps';
    _ttsVoice = prefs.getString(_voiceKey) ?? '';
    _ttsPitch = (prefs.getDouble(_pitchKey) ?? 0.6).clamp(0.3, 1.2).toDouble();
  }

  Future<void> _saveCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _completedKey,
      _completed.map((e) => e.toString()).toList(),
    );
  }

  /// Toggles a lesson. Returns true if it is now complete.
  Future<bool> toggleComplete(int lessonId) async {
    final nowComplete = !_completed.contains(lessonId);
    if (nowComplete) {
      _completed.add(lessonId);
    } else {
      _completed.remove(lessonId);
    }
    await _saveCompleted();
    return nowComplete;
  }

  Future<void> setLanguage(String code) async {
    _language = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, code);
  }

  Future<void> setThemeMode(String mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode);
  }

  Future<void> setArabicScale(double value) async {
    _arabicScale = value.clamp(0.8, 1.6).toDouble();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_arabicScaleKey, _arabicScale);
  }

  Future<void> setTtsRate(double value) async {
    _ttsRate = value.clamp(0.2, 0.7).toDouble();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_ttsRateKey, _ttsRate);
  }

  /// Call after the user finishes a lesson or a quiz.
  Future<void> markStudiedToday() async {
    final today = _day(DateTime.now());
    final last = _parseDay(_lastStudy);
    if (last != null && last == today) return;
    if (last != null && today.difference(last).inDays == 1) {
      _streak += 1;
    } else {
      _streak = 1;
    }
    _lastStudy = _formatDay(today);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_streakKey, _streak);
    await prefs.setString(_lastStudyKey, _lastStudy);
  }

  Future<void> setReciter(String id) async {
    _reciter = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_reciterKey, id);
  }

  Future<void> setTtsPitch(double value) async {
    _ttsPitch = value.clamp(0.3, 1.2).toDouble();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_pitchKey, _ttsPitch);
  }

  Future<void> setTtsVoice(String name) async {
    _ttsVoice = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_voiceKey, name);
  }

  Future<void> saveLetterBest(int score) async {
    if (score <= _letterBest) return;
    _letterBest = score;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_letterBestKey, score);
  }

  Future<void> saveLessonBest(int score) async {
    if (score <= _lessonBest) return;
    _lessonBest = score;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lessonBestKey, score);
  }

  Future<void> reset() async {
    _completed = {};
    _streak = 0;
    _lastStudy = '';
    _letterBest = 0;
    _lessonBest = 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_completedKey);
    await prefs.remove(_streakKey);
    await prefs.remove(_lastStudyKey);
    await prefs.remove(_letterBestKey);
    await prefs.remove(_lessonBestKey);
  }

  // ---- date helpers (UTC midnight, so daylight-saving never skews days) ----

  static DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  static DateTime? _parseDay(String s) {
    if (s.isEmpty) return null;
    final parts = s.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime.utc(y, m, d);
  }

  static String _formatDay(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }
}
