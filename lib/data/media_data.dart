import '../models/media_item.dart';

class MediaData {
  static List<MediaItem> audioItems = [
    // 🌐 AUDIO INTERNET
    MediaItem(
      title: 'Audio Internet',
      source: 'internet',
      type: 'audio',
      path: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    ),

    // 🎵 AUDIO LAMA (TETAP ADA)
    MediaItem(
      title: 'Audio 1',
      source: 'asset',
      type: 'audio',
      path: 'assets/audio/audio1.mp3',
    ),
    MediaItem(
      title: 'Audio 2',
      source: 'asset',
      type: 'audio',
      path: 'assets/audio/audio2.mp3',
    ),
    MediaItem(
      title: 'Audio 3',
      source: 'asset',
      type: 'audio',
      path: 'assets/audio/audio3.mp3',
    ),
  ];

  static List<MediaItem> videoItems = [
    // 🌐 VIDEO INTERNET
    MediaItem(
      title: 'Video internet',
      source: 'internet',
      type: 'video',
      path: 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    ),

    // 🎬 VIDEO LAMA
    MediaItem(
      title: 'Video 1',
      source: 'asset',
      type: 'video',
      path: 'assets/video/video1.mp4',
    ),
    MediaItem(
      title: 'Video 2',
      source: 'asset',
      type: 'video',
      path: 'assets/video/video2.mp4',
    ),
    MediaItem(
      title: 'Video 3',
      source: 'asset',
      type: 'video',
      path: 'assets/video/video3.mp4',
    ),
  ];
}