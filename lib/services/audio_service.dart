import 'package:audioplayers/audioplayers.dart';

class AudioService {
  final AudioPlayer _audioPlayer = AudioPlayer();

  // 🔥 WAJIB (biar tidak error di audio_screen)
  AudioPlayer get player => _audioPlayer;

  AudioService() {
    _audioPlayer.setAudioContext(
      AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: true,
          stayAwake: true,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.media,
        ),
      ),
    );
  }

  // 🌐 INTERNET
  Future<void> playFromInternet(String url) async {
    await _audioPlayer.stop();
    await _audioPlayer.play(UrlSource(url));
  }

  // 📦 ASSET
  Future<void> playFromAsset(String path) async {
    await _audioPlayer.stop();
    final cleaned = path.replaceFirst('assets/', '');
    await _audioPlayer.play(AssetSource(cleaned));
  }

  // 📂 LOCAL FILE
  Future<void> playFromLocal(String path) async {
    await _audioPlayer.stop();
    await _audioPlayer.play(DeviceFileSource(path));
  }

  // ⏯ CONTROL
  Future<void> pause() async => await _audioPlayer.pause();
  Future<void> resume() async => await _audioPlayer.resume();
  Future<void> stop() async => await _audioPlayer.stop();

  // 🔥 TAMBAHAN (optional tapi bagus)
  Stream<Duration> get onPositionChanged => _audioPlayer.onPositionChanged;
  Stream<Duration> get onDurationChanged => _audioPlayer.onDurationChanged;

  // 🧹 DISPOSE
  Future<void> dispose() async {
    await _audioPlayer.dispose();
  }
}