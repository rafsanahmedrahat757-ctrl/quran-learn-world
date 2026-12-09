// Plays real Qari recordings (mp3) from the internet, one ayah at a time.
// The app itself stays light: nothing is downloaded or bundled.
import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class QariService {
  final AudioPlayer _player = AudioPlayer();
  late final StreamSubscription<void> _completeSub;

  /// Index (inside the current list) of the ayah being played, or null.
  final ValueNotifier<int?> playingIndex = ValueNotifier<int?>(null);

  List<String> _urls = const [];
  bool _continuous = false;

  QariService() {
    _completeSub = _player.onPlayerComplete.listen((_) => _onComplete());
  }

  bool get isPlaying => playingIndex.value != null;

  /// Plays [urls] starting at [index]. With [continuous] it carries on to the
  /// next ayah until the list ends. Returns false if playback could not start.
  Future<bool> play(
    List<String> urls,
    int index, {
    bool continuous = false,
  }) async {
    _urls = urls;
    _continuous = continuous;
    return _playIndex(index);
  }

  Future<bool> _playIndex(int index) async {
    if (index < 0 || index >= _urls.length) {
      playingIndex.value = null;
      return true;
    }
    playingIndex.value = index;
    try {
      await _player.stop();
      await _player.play(UrlSource(_urls[index]));
      return true;
    } catch (_) {
      playingIndex.value = null;
      return false;
    }
  }

  void _onComplete() {
    final current = playingIndex.value;
    if (_continuous && current != null && current + 1 < _urls.length) {
      unawaited(_playIndex(current + 1));
    } else {
      playingIndex.value = null;
    }
  }

  Future<void> stop() async {
    _continuous = false;
    playingIndex.value = null;
    try {
      await _player.stop();
    } catch (_) {
      // ignore
    }
  }

  void dispose() {
    unawaited(_completeSub.cancel());
    unawaited(_player.dispose());
    playingIndex.dispose();
  }
}
