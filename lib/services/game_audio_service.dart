import 'package:audioplayers/audioplayers.dart';

import '../core/game_preferences.dart';

enum GameAudioCue { star, coin, diamond, heart, fire, win, gameOver }

class GameAudioService {
  final AudioPlayer _player = AudioPlayer();

  Future<void> play(GameAudioCue cue) async {
    if (!GamePreferences.sound) return;
    try {
      await _player.stop();
      await _player.play(
        AssetSource('audio/${_fileName(cue)}.wav'),
        volume: cue == GameAudioCue.fire ? .45 : .32,
      );
    } catch (_) {
      // Sound is an optional enhancement; the game remains playable if the
      // current platform cannot initialize an audio device.
    }
  }

  String _fileName(GameAudioCue cue) => switch (cue) {
    GameAudioCue.gameOver => 'game_over',
    _ => cue.name,
  };

  Future<void> dispose() => _player.dispose();
}
