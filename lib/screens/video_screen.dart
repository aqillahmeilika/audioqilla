import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:file_picker/file_picker.dart';
import '../data/media_data.dart';
import '../services/video_service.dart';
import '../widgets/media_card.dart';
import '../models/media_item.dart';

class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key});

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  final service = VideoService();
  VideoPlayerController? controller;
  String title = 'Belum ada video';

  int currentIndex = 0;

  Duration position = Duration.zero;
  Duration duration = Duration.zero;

  bool isSeeking = false;
  bool hasEnded = false;

  Future<void> play(MediaItem item) async {
    // 🔥 HAPUS CONTROLLER LAMA
    await controller?.dispose();
    controller = null;

    hasEnded = false;

    currentIndex = MediaData.videoItems.indexOf(item);

    if (item.source == 'internet') {
      controller = await service.playFromInternet(item.path);
    } else if (item.source == 'asset') {
      controller = await service.playFromAsset(item.path);
    } else {
      controller = await service.playFromLocal(item.path);
    }

    await Future.delayed(const Duration(milliseconds: 300));

    controller?.addListener(() {
      if (controller == null || !controller!.value.isInitialized) return;

      if (!isSeeking) {
        position = controller!.value.position;
        duration = controller!.value.duration;
      }

      // 🔥 AUTOPLAY AMAN
      if (!hasEnded &&
          !isSeeking &&
          controller!.value.position >= controller!.value.duration &&
          controller!.value.duration.inSeconds > 0) {
        hasEnded = true;
        next();
      }

      setState(() {});
    });

    setState(() {
      title = item.title;
    });
  }

  void next() {
    currentIndex++;
    if (currentIndex >= MediaData.videoItems.length) {
      currentIndex = 0;
    }
    play(MediaData.videoItems[currentIndex]);
  }

  void previous() {
    currentIndex--;
    if (currentIndex < 0) {
      currentIndex = MediaData.videoItems.length - 1;
    }
    play(MediaData.videoItems[currentIndex]);
  }

  // 🔥 VALIDASI FILE VIDEO (CHALLENGE 6)
  Future<void> pickLocalVideo() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mov'],
    );

    if (result != null && result.files.single.path != null) {
      final path = result.files.single.path!;

      if (!(path.toLowerCase().endsWith('.mp4') ||
          path.toLowerCase().endsWith('.mov'))) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Format video hanya mp4 & mov'),
          ),
        );
        return;
      }

      await play(MediaItem(
        title: result.files.single.name,
        source: 'local',
        type: 'video',
        path: path,
      ));
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    service.disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 🎬 PLAYER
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
                    onPressed: previous,
                    icon: const Icon(Icons.skip_previous,
                        color: Colors.white, size: 36),
                  ),
                  IconButton(
                    onPressed: () async {
                      await service.resume();
                    },
                    icon: const Icon(Icons.play_arrow,
                        color: Colors.white, size: 36),
                  ),
                  IconButton(
                    onPressed: () async {
                      await service.pause();
                    },
                    icon: const Icon(Icons.pause,
                        color: Colors.white, size: 36),
                  ),
                  IconButton(
                    onPressed: next,
                    icon: const Icon(Icons.skip_next,
                        color: Colors.white, size: 36),
                  ),
                ],
              ),

              // 🔥 SLIDER FIX
              if (controller != null && controller!.value.isInitialized)
                Column(
                  children: [
                    Slider(
                      min: 0,
                      max: duration.inSeconds > 0
                          ? duration.inSeconds.toDouble()
                          : 1,
                      value: position.inSeconds.toDouble().clamp(
                        0,
                        duration.inSeconds > 0
                            ? duration.inSeconds.toDouble()
                            : 1,
                      ),
                      onChanged: (value) {
                        setState(() {
                          isSeeking = true;
                          position = Duration(seconds: value.toInt());
                        });
                      },
                      onChangeEnd: (value) async {
                        await controller!.seekTo(
                          Duration(seconds: value.toInt()),
                        );
                        isSeeking = false;
                      },
                    ),

                    Text(
                      "${position.inMinutes}:${(position.inSeconds % 60).toString().padLeft(2, '0')} / "
                      "${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
            ],
          ),
        ),

        // 📂 PICK FILE
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: ElevatedButton.icon(
            onPressed: pickLocalVideo,
            icon: const Icon(Icons.folder),
            label: const Text('Pilih Video Lokal'),
          ),
        ),

        // 📃 LIST
        Expanded(
          child: ListView.builder(
            itemCount: MediaData.videoItems.length,
            itemBuilder: (context, index) {
              final item = MediaData.videoItems[index];

              return MediaCard(
                item: item,
                onTap: () => play(item),
              );
            },
          ),
        ),
      ],
    );
  }
}