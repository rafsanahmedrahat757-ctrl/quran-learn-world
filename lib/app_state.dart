// Shared app state: selected language + lesson progress + TTS.
// Passed down to screens through constructors (no extra packages).
import 'package:flutter/foundation.dart';
import 'services/progress_service.dart';
import 'services/tts_service.dart';

class AppState extends ChangeNotifier {
  final ProgressService progress = ProgressService();
  final TtsService tts = TtsService();
  bool _loaded = false;

  bool get loaded => _loaded;
  String get lang => progress.language;

  Future<void> init() async {
    await progress.load();
    await tts.init();
    _loaded = true;
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    await progress.setLanguage(code);
    notifyListeners();
  }

  Future<void> toggleComplete(int lessonId) async {
    await progress.toggleComplete(lessonId);
    notifyListeners();
  }

  Future<void> resetProgress() async {
    await progress.reset();
    notifyListeners();
  }
}
