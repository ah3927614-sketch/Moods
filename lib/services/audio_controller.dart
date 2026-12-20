import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

class AmbientAudioController extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  bool _isInitialized = false;
  String? _currentAsset;
  double _volume = 0.55;

  bool get isPlaying => _isPlaying;
  String? get currentAsset => _currentAsset;
  double get volume => _volume;

  Future<void> _initSession() async {
    if (_isInitialized) return;
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    await _player.setLoopMode(LoopMode.one);
    await _player.setVolume(_volume);
    _player.playerStateStream.listen((state) {
      final playing = state.playing;
      if (playing != _isPlaying) {
        _isPlaying = playing;
        notifyListeners();
      }
    });
    _isInitialized = true;
  }

  Future<void> loadAndPlay(String assetPath, {bool autoPlay = true}) async {
    try {
      await _initSession();
      if (_currentAsset != assetPath) {
        _currentAsset = assetPath;
        await _player.setAsset(assetPath);
      }
      if (autoPlay) {
        await _player.play();
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Audio load error: $e');
    }
  }

  Future<void> togglePlay(String fallbackAsset) async {
    try {
      await _initSession();
      if (_currentAsset == null) {
        await loadAndPlay(fallbackAsset, autoPlay: true);
        return;
      }
      if (_player.playing) {
        await _player.pause();
      } else {
        await _player.play();
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Audio toggle error: $e');
    }
  }

  Future<void> setVolume(double value) async {
    _volume = value.clamp(0.0, 1.0);
    await _player.setVolume(_volume);
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
