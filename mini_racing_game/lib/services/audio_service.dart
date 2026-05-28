import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _bgmPlayer = AudioPlayer();
  bool _isPlayingBgm = false;

  Future<void> playBgm() async {
    if (_isPlayingBgm) return;
    try {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      // Play local asset assets/audio/bgm.mp3
      // AssetSource automatically searches inside the 'assets/' folder,
      // so 'audio/bgm.mp3' points to 'assets/audio/bgm.mp3'.
      await _bgmPlayer.play(AssetSource('audio/BGSound.mp3'));
      _isPlayingBgm = true;
    } catch (e) {
      // Catch errors silently (e.g. if the user hasn't added bgm.mp3 yet)
      debugPrint("AudioService BGM playback warning: $e");
    }
  }

  Future<void> stopBgm() async {
    if (!_isPlayingBgm) return;
    try {
      await _bgmPlayer.stop();
      _isPlayingBgm = false;
    } catch (e) {
      debugPrint("AudioService stop BGM error: $e");
    }
  }
}
