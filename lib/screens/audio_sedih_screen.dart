import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import '../widgets/media_card.dart';
import '../models/media_item.dart';

class AudioSedihScreen extends StatefulWidget {
  const AudioSedihScreen({super.key});

  @override
  State<AudioSedihScreen> createState() => _AudioSedihScreenState();
}

class _AudioSedihScreenState extends State<AudioSedihScreen> {
  final audio = AudioService();
  String title = 'Belum diputar';

  // 🎵 LIST LAGU SEDIH
  final List<MediaItem> sadSongs = [
    MediaItem(
      title: 'Lagu Sedih 1 😢',
      source: 'asset',
      type: 'audio',
      path: 'assets/audio/audio1.mp3',
    ),
    MediaItem(
      title: 'Lagu Sedih 2 😢',
      source: 'asset',
      type: 'audio',
      path: 'assets/audio/audio2.mp3',
    ),
    MediaItem(
      title: 'Lagu Sedih 3 😢',
      source: 'asset',
      type: 'audio',
      path: 'assets/audio/audio3.mp3',
    ),
  ];

  void play(MediaItem item) async {
    if (item.source == 'asset') {
      await audio.playFromAsset(item.path);
    }

    setState(() => title = item.title);
  }

  @override
  void dispose() {
    audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Audio Sedih 😢'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          // STATUS
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.deepPurple,
            width: double.infinity,
            child: Text(
              'Sedang diputar: $title',
              style: const TextStyle(color: Colors.white),
            ),
          ),

          // CONTROL
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () async => await audio.resume(),
                icon: const Icon(Icons.play_arrow, size: 36),
              ),
              IconButton(
                onPressed: () async => await audio.pause(),
                icon: const Icon(Icons.pause, size: 36),
              ),
              IconButton(
                onPressed: () async {
                  await audio.stop();
                  setState(() {
                    title = 'Belum diputar';
                  });
                },
                icon: const Icon(Icons.stop, size: 36),
              ),
            ],
          ),

          // LIST LAGU
          Expanded(
            child: ListView.builder(
              itemCount: sadSongs.length,
              itemBuilder: (context, index) {
                final item = sadSongs[index];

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