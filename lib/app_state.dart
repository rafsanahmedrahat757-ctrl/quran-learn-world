// Shared app state: language, theme, lesson progress, streak and TTS.
// Passed down to screens through constructors (no extra packages).
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;

import 'data/recitation_data.dart';
import 'services/progress_service.dart';
import 'services/qari_service.dart';
import 'services/tts_service.dart';

class AppState extends ChangeNotifier {
  final ProgressService progress = ProgressService();
  final TtsService tts = TtsService();
  final QariService qari = QariService();
  bool _loaded = false;

  bool get loaded => _loaded;
  String get lang => progress.language;

  ThemeMode get themeMode {
    switch (progress.themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> init() async {
    await progress.load();
    await tts.init();
    await tts.useVoice(progress.ttsVoice);
    _loaded = true;
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    await progress.setLanguage(code);
    notifyListeners();
  }

  Future<void> setThemeMode(String mode) async {
    await progress.setThemeMode(mode);
    notifyListeners();
  }

  Future<void> setArabicScale(double value) async {
    await progress.setArabicScale(value);
    notifyListeners();
  }

  Future<void> setTtsRate(double value) async {
    await progress.setTtsRate(value);
    notifyListeners();
  }

  /// Toggles a lesson; finishing a lesson also counts for the daily streak.
  /// Returns true if the lesson is now complete.
  Future<bool> toggleComplete(int lessonId) async {
    final nowComplete = await progress.toggleComplete(lessonId);
    if (nowComplete) {
      await progress.markStudiedToday();
    }
    notifyListeners();
    return nowComplete;
  }

  Future<void> finishLetterQuiz(int score) async {
    await progress.saveLetterBest(score);
    await progress.markStudiedToday();
    notifyListeners();
  }

  Future<void> finishLessonQuiz(int score) async {
    await progress.saveLessonBest(score);
    await progress.markStudiedToday();
    notifyListeners();
  }

  Future<void> setReciter(String id) async {
    await progress.setReciter(id);
    notifyListeners();
  }

  Future<void> setTtsPitch(double value) async {
    await progress.setTtsPitch(value);
    notifyListeners();
  }

  Future<void> setTtsVoice(String name) async {
    await progress.setTtsVoice(name);
    await tts.useVoice(name);
    notifyListeners();
  }

  /// Plays the ayahs of a lesson with the chosen Qari.
  /// [index] is the first ayah; [all] keeps going to the end.
  Future<bool> playAyahs(List<AyahRef> refs, int index, {bool all = false}) {
    unawaited(tts.stop());
    final reciter = reciterById(progress.reciter);
    final urls = [for (final r in refs) ayahUrl(reciter, r)];
    return qari.play(urls, index, continuous: all);
  }

  Future<void> stopAudio() async {
    await qari.stop();
    await tts.stop();
  }

  Future<void> resetProgress() async {
    await progress.reset();
    notifyListeners();
  }

  /// Speaks Arabic text at the learner's chosen speed (or slower).
  Future<bool> speak(String text, {bool slow = false}) {
    unawaited(qari.stop());
    final rate = slow ? 0.28 : progress.ttsRate;
    return tts.speakArabic(text, rate: rate, pitch: progress.ttsPitch);
  }
}
