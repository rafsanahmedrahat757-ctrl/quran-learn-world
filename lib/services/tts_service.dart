// Arabic pronunciation using the phone's built-in text-to-speech.
// No audio files are bundled, so no recitation recording is copied.
// If the device has no Arabic voice, speaking fails gracefully.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  /// True while the phone is speaking. Screens listen to this.
  final ValueNotifier<bool> speaking = ValueNotifier<bool>(false);

  Future<void> init() async {
    try {
      await _tts.setLanguage('ar-SA');
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.0);
      _tts.setStartHandler(() => speaking.value = true);
      _tts.setCompletionHandler(() => speaking.value = false);
      _tts.setCancelHandler(() => speaking.value = false);
      _tts.setErrorHandler((dynamic _) => speaking.value = false);
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  /// Speaks [text] at [rate] (0.2 slow … 0.7 fast).
  /// Returns true if the phone accepted the request.
  Future<bool> speakArabic(String text, {double rate = 0.45}) async {
    if (!_ready) await init();
    if (!_ready) return false;
    try {
      await _tts.stop();
      await _tts.setSpeechRate(rate);
      final result = await _tts.speak(text);
      return result == 1;
    } catch (_) {
      speaking.value = false;
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // ignore
    }
    speaking.value = false;
  }

  void dispose() {
    unawaited(_tts.stop());
    speaking.dispose();
  }
}
