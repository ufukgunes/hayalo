import 'dart:async';

import 'package:just_audio/just_audio.dart';

import '../state/app_state.dart';

/// Plays bundled narration clips. Never throws: a missing or broken clip
/// just stays silent.
class JustAudioNarrator implements Narrator {
  final AudioPlayer _player = AudioPlayer();

  @override
  Future<void> play(String assetKey) async {
    try {
      await _player.setAsset(assetKey);
      unawaited(_player.play());
    } on Object {
      // Silent on purpose.
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _player.stop();
    } on Object {
      // Silent on purpose.
    }
  }
}
