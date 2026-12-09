// Local persistence: completed lessons + selected language.
// Uses shared_preferences — data stays on the user's phone.
import 'package:shared_preferences/shared_preferences.dart';

class ProgressService {
  static const _completedKey = 'completed_lessons';
  static const _languageKey = 'selected_language';

  Set<int> _completed = {};
  String _language = 'bn';

  Set<int> get completed => _completed;
  String get language => _language;
  int get completedCount => _completed.length;
  bool isComplete(int lessonId) => _completed.contains(lessonId);

  /// Next lesson the user has not finished yet (1..27), or 27 if all done.
  int get nextLessonId {
    for (var i = 1; i <= 27; i++) {
      if (!_completed.contains(i)) return i;
    }
    return 27;
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _completed = (prefs.getStringList(_completedKey) ?? [])
        .map((e) => int.tryParse(e) ?? 0)
        .where((e) => e >= 1 && e <= 27)
        .toSet();
    _language = prefs.getString(_languageKey) ?? 'bn';
  }

  Future<void> toggleComplete(int lessonId) async {
    if (_completed.contains(lessonId)) {
      _completed.remove(lessonId);
    } else {
      _completed.add(lessonId);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _completedKey,
      _completed.map((e) => e.toString()).toList(),
    );
  }

  Future<void> setLanguage(String code) async {
    _language = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, code);
  }

  Future<void> reset() async {
    _completed = {};
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_completedKey);
  }
}
