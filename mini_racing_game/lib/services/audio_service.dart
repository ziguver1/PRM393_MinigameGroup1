import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioPlayer _mooPlayer = AudioPlayer();
  final AudioPlayer _clickPlayer = AudioPlayer();
  
  bool _isPlayingBgm = false;
  DateTime? _lastMooTime;
  
  double _bgmVolume = 0.8; // 0.0 to 1.0
  double _sfxVolume = 0.8; // 0.0 to 1.0

  double get bgmVolume => _bgmVolume;
  double get sfxVolume => _sfxVolume;

  // Initialize service, load volumes from SharedPreferences
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _bgmVolume = prefs.getDouble('bgm_volume') ?? 0.8;
      _sfxVolume = prefs.getDouble('sfx_volume') ?? 0.8;
      
      // Set initial player volumes
      await _bgmPlayer.setVolume(_bgmVolume);
      await _sfxPlayer.setVolume(_sfxVolume);
      await _mooPlayer.setVolume(_sfxVolume);
      await _clickPlayer.setVolume(_sfxVolume);
    } catch (e) {
      debugPrint("AudioService init error: $e");
    }
  }

  Future<void> setBgmVolume(double volume) async {
    _bgmVolume = volume.clamp(0.0, 1.0);
    try {
      await _bgmPlayer.setVolume(_bgmVolume);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('bgm_volume', _bgmVolume);
      
      // If volume is set to 0.0, stop playing BGM. If volume > 0 and was stopped, restart.
      if (_bgmVolume == 0.0) {
        await stopBgm();
      } else if (!_isPlayingBgm) {
        await playBgm();
      }
    } catch (e) {
      debugPrint("AudioService setBgmVolume error: $e");
    }
  }

  Future<void> setSfxVolume(double volume) async {
    _sfxVolume = volume.clamp(0.0, 1.0);
    try {
      await _sfxPlayer.setVolume(_sfxVolume);
      await _mooPlayer.setVolume(_sfxVolume);
      await _clickPlayer.setVolume(_sfxVolume);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('sfx_volume', _sfxVolume);
    } catch (e) {
      debugPrint("AudioService setSfxVolume error: $e");
    }
  }

  // Backward compatibility properties for mute toggling
  bool get isMuted => _bgmVolume == 0.0 && _sfxVolume == 0.0;

  Future<void> toggleMute({bool shouldPlayBgmIfUnmuted = false}) async {
    if (isMuted) {
      // Restore to default volume level
      await setBgmVolume(0.8);
      await setSfxVolume(0.8);
      if (shouldPlayBgmIfUnmuted) {
        await playBgm();
      }
    } else {
      // Mute both
      await setBgmVolume(0.0);
      await setSfxVolume(0.0);
      await stopBgm();
    }
  }

  Future<void> playBgm() async {
    if (_bgmVolume == 0.0 || _isPlayingBgm) return;
    try {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      // Ensure player volume is correctly aligned
      await _bgmPlayer.setVolume(_bgmVolume);
      await _bgmPlayer.play(AssetSource('audio/BGSound.mp3'));
      _isPlayingBgm = true;
    } catch (e) {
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

  Future<void> playCountdown() async {
    if (_sfxVolume == 0.0) return;
    try {
      await _sfxPlayer.stop(); // Stop any currently playing countdown sound
      await _sfxPlayer.setVolume(_sfxVolume);
      await _sfxPlayer.play(AssetSource('audio/123Go.mp3'));
    } catch (e) {
      debugPrint("AudioService playCountdown warning: $e");
    }
  }

  Future<void> playMoo() async {
    if (_sfxVolume == 0.0) return;
    final now = DateTime.now();
    // Ensure we have a 2.5-second cooldown between moo sounds
    if (_lastMooTime != null && now.difference(_lastMooTime!).inMilliseconds < 2500) {
      return;
    }
    _lastMooTime = now;
    try {
      await _mooPlayer.stop();
      await _mooPlayer.setVolume(_sfxVolume);
      await _mooPlayer.play(AssetSource('audio/BoRong.mp3'));
    } catch (e) {
      debugPrint("AudioService playMoo warning: $e");
    }
  }

  Future<void> playClick() async {
    if (_sfxVolume == 0.0) return;
    try {
      await _clickPlayer.stop();
      await _clickPlayer.setVolume(_sfxVolume);
      await _clickPlayer.play(AssetSource('audio/Click.mp3'));
    } catch (e) {
      debugPrint("AudioService playClick warning: $e");
    }
  }
}
