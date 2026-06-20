// lib/services/audio_service.dart
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Manages background music playback across the entire KOOKA! app.
///
/// Uses a singleton pattern so the same player instance is shared
/// across all screens. Music loops continuously and can be toggled
/// on/off from anywhere in the app via the [ChangeNotifier] API.
class AudioService extends ChangeNotifier {
  AudioService._();

  static final AudioService _instance = AudioService._();
  static AudioService get instance => _instance;

  final AudioPlayer _player = AudioPlayer();

  bool _isPlaying = false;
  bool _isMuted = false;
  double _volume = 0.35; // soft background level

  /// Whether background music is currently playing.
  bool get isPlaying => _isPlaying;

  /// Whether music has been muted by the user.
  bool get isMuted => _isMuted;

  /// Current volume (0.0 – 1.0).
  double get volume => _volume;

  /// Starts looping background music from [assetPath].
  ///
  /// Call once during app initialisation (e.g. in [SplashScreen] or [main]).
  /// Safe to call multiple times — subsequent calls are no-ops if already playing.
  Future<void> startBackgroundMusic({
    String assetPath = 'assets/audio/kooka_bg.wav',
  }) async {
    if (_isPlaying) return;

    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(_volume);
      await _player.play(AssetSource(assetPath.replaceFirst('assets/', '')));
      _isPlaying = true;
      notifyListeners();
    } catch (e) {
      debugPrint('AudioService: failed to start music — $e');
    }
  }

  /// Toggles mute on/off.
  ///
  /// When unmuting, playback resumes at the previous volume.
  /// When muting, the player is paused (not just zero-volume) to save resources.
  Future<void> toggleMute() async {
    _isMuted = !_isMuted;

    if (_isMuted) {
      await _player.pause();
    } else {
      await _player.resume();
    }

    notifyListeners();
  }

  /// Sets the playback volume.
  ///
  /// [level] is clamped between 0.0 and 1.0.
  Future<void> setVolume(double level) async {
    _volume = level.clamp(0.0, 1.0);
    await _player.setVolume(_volume);
    notifyListeners();
  }

  /// Stops music completely and releases resources.
  ///
  /// Call when the app is disposed (rarely needed since we want music
  /// to persist across screens).
  Future<void> stop() async {
    await _player.stop();
    _isPlaying = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}