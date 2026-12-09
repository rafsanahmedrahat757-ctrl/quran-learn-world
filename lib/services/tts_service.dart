// Arabic pronunciation using the phone's built-in text-to-speech.
// No audio files are bundled, so no recitation recording is copied.
// If the device has no Arabic voice, speaking fails gracefully.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// One Arabic voice installed on the phone.
class TtsVoice {
  final String name;
  final String locale;

  const TtsVoice(this.name, this.locale);
}

class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;
  List<TtsVoice>? _voices;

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

  /// Arabic voices installed on the phone (cached after the first call).
  Future<List<TtsVoice>> arabicVoices() async {
    final cached = _voices;
    if (cached != null) return cached;
    final found = <TtsVoice>[];
    try {
      final raw = await _tts.getVoices;
      if (raw is List) {
        for (final item in raw) {
          if (item is Map) {
            final name = item['name']?.toString() ?? '';
            final locale = item['locale']?.toString() ?? '';
            if (name.isNotEmpty && locale.toLowerCase().startsWith('ar')) {
              found.add(TtsVoice(name, locale));
            }
          }
        }
      }
    } catch (_) {
      // no voices available
    }
    found.sort((a, b) => a.name.compareTo(b.name));
    _voices = found;
    return found;
  }

  /// Switches to the voice called [name] (empty = phone default).
  Future<void> useVoice(String name) async {
    if (name.isEmpty) return;
    final voices = await arabicVoices();
    for (final v in voices) {
      if (v.name == name) {
        try {
          await _tts.setVoice({'name': v.name, 'locale': v.locale});
        } catch (_) {
          // keep the current voice
        }
        return;
      }
    }
  }

  /// Speaks [text] at [rate] (0.2 slow … 0.7 fast). A [pitch] below 1.0 makes
  /// the voice deeper (more male-sounding).
  /// Returns true if the phone accepted the request.
  Future<bool> speakArabic(
    String text, {
    double rate = 0.45,
    double pitch = 1.0,
  }) async {
    if (!_ready) await init();
    if (!_ready) return false;
    try {
      await _tts.stop();
      await _tts.setSpeechRate(rate);
      await _tts.setPitch(pitch);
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
