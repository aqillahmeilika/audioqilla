import 'dart:io';
import 'package:video_player/video_player.dart';

class VideoService {
  VideoPlayerController? _controller;

  Future<VideoPlayerController?> playFromInternet(String url) async {
    await disposeController();
    _controller = VideoPlayerController.networkUrl(Uri.parse(url));
    await _controller!.initialize();
    await _controller!.play();
    return _controller;
  }

  Future<VideoPlayerController?> playFromAsset(String path) async {
    await disposeController();
    _controller = VideoPlayerController.asset(path);
    await _controller!.initialize();
    await _controller!.play();
    return _controller;
  }

  Future<VideoPlayerController?> playFromLocal(String path) async {
    await disposeController();
    _controller = VideoPlayerController.file(File(path));
    await _controller!.initialize();
    await _controller!.play();
    return _controller;
  }

  Future<void> pause() async => await _controller?.pause();
  Future<void> resume() async => await _controller?.play();

  Future<void> disposeController() async {
    await _controller?.dispose();
    _controller = null;
  }
}