import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../services/video_service.dart';
import '../widgets/media_card.dart';
import '../models/media_item.dart';

class VideoBelajarScreen extends StatefulWidget {
  const VideoBelajarScreen({super.key});

  @override
  State<VideoBelajarScreen> createState() => _VideoBelajarScreenState();
}

class _VideoBelajarScreenState extends State<VideoBelajarScreen> {
  final service = VideoService();
  VideoPlayerController? controller;
  String title = 'Belum ada video';

  // 🎓 LIST VIDEO BELAJAR
  final List<MediaItem> belajarVideos = [
    MediaItem(
      title: 'Belajar Flutter 🎓',
      source: 'asset',
      type: 'video',
      path: 'assets/video/belajarpemrograman.mp4',
    ),
    MediaItem(
      title: 'Belajar Coding 🎓',
      source: 'asset',
      type: 'video',
      path: 'assets/video/belajarcoding.mp4',
    ),
    MediaItem(
      title: 'Tutorial jaringan 🎓',
      source: 'asset',
      type: 'video',
      path: 'assets/video/belajarjaringan.mp4',
    ),
  ];

  void play(MediaItem item) async {
    if (item.source == 'asset') {
      controller = await service.playFromAsset(item.path);
    }

    setState(() {
      title = item.title;
    });
  }

  @override
  void dispose() {
    service.disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Belajar 🎓'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          // PLAYER
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                controller != null && controller!.value.isInitialized
                    ? AspectRatio(
                        aspectRatio: controller!.value.aspectRatio,
                        child: VideoPlayer(controller!),
                      )
                    : const SizedBox(
                        height: 200,
                        child: Center(
                          child: Text(
                            'Belum ada video',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),

                const SizedBox(height: 8),

                Text(
                  title,
                  style: const TextStyle(color: Colors.white),
                ),

                // 🎮 CONTROL
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () async {
                        await service.resume();
                        setState(() {});
                      },
                      icon: const Icon(Icons.play_arrow,
                          color: Colors.white, size: 36),
                    ),
                    IconButton(
                      onPressed: () async {
                        await service.pause();
                        setState(() {});
                      },
                      icon: const Icon(Icons.pause,
                          color: Colors.white, size: 36),
                    ),
                    IconButton(
                      onPressed: () async {
                        await service.disposeController();
                        setState(() {
                          controller = null;
                          title = 'Belum ada video';
                        });
                      },
                      icon: const Icon(Icons.stop,
                          color: Colors.white, size: 36),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // LIST VIDEO
          Expanded(
            child: ListView.builder(
              itemCount: belajarVideos.length,
              itemBuilder: (context, index) {
                final item = belajarVideos[index];

                return MediaCard(
                  item: item,
                  onTap: () => play(item),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}