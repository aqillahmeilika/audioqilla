import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../data/media_data.dart';
import '../services/audio_service.dart';
import '../widgets/media_card.dart';
import '../models/media_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AudioScreen extends StatefulWidget {
  const AudioScreen({super.key});

  @override
  State<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends State<AudioScreen> {
  final audio = AudioService();
  String title = 'Belum diputar';

  Duration position = Duration.zero;
  Duration duration = Duration.zero;

  int currentIndex = 0;

  @override
  void initState() {
    super.initState();

    audio.player.onPositionChanged.listen((p) {
      setState(() => position = p);
    });

    audio.player.onDurationChanged.listen((d) {
      setState(() => duration = d);
    });

    audio.player.onPlayerComplete.listen((event) {
      next();
    });

    loadLastPlayed();
  }

  // 🔥 SIMPAN
  Future<void> saveLastPlayed(MediaItem item) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('title', item.title);
    await prefs.setString('path', item.path);
    await prefs.setString('source', item.source);
    await prefs.setInt('position', position.inSeconds);
  }

  // 🔥 LOAD
  Future<void> loadLastPlayed() async {
    final prefs = await SharedPreferences.getInstance();

    final savedTitle = prefs.getString('title');
    final path = prefs.getString('path');
    final source = prefs.getString('source');
    final pos = prefs.getInt('position');

    if (path != null && source != null) {
      final item = MediaItem(
        title: savedTitle ?? 'Last Played',
        source: source,
        type: 'audio',
        path: path,
      );

      await play(item);

      if (pos != null) {
        await audio.player.seek(Duration(seconds: pos));
      }
    }
  }

  // 🔥 PLAY
  Future<void> play(MediaItem item) async {
    currentIndex = MediaData.audioItems.indexOf(item);

    if (item.source == 'internet') {
      await audio.playFromInternet(item.path);
    } else if (item.source == 'asset') {
      await audio.playFromAsset(item.path);
    } else {
      await audio.playFromLocal(item.path);
    }

    await saveLastPlayed(item);

    setState(() => title = item.title);
  }

  void next() {
    currentIndex++;
    if (currentIndex >= MediaData.audioItems.length) {
      currentIndex = 0;
    }
    play(MediaData.audioItems[currentIndex]);
  }

  void previous() {
    currentIndex--;
    if (currentIndex < 0) {
      currentIndex = MediaData.audioItems.length - 1;
    }
    play(MediaData.audioItems[currentIndex]);
  }

  // 🔥 VALIDASI FILE AUDIO (CHALLENGE 6)
  Future<void> pickLocalAudio() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav'],
    );

    if (result != null && result.files.single.path != null) {
      final path = result.files.single.path!;

      if (!(path.toLowerCase().endsWith('.mp3') ||
          path.toLowerCase().endsWith('.wav'))) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Format audio hanya mp3 & wav'),
          ),
        );
        return;
      }

      await audio.playFromLocal(path);

      setState(() {
        title = result.files.single.name;
      });
    }
  }

  @override
  void dispose() {
    audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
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
              onPressed: previous,
              icon: const Icon(Icons.skip_previous, size: 36),
            ),
            IconButton(
              onPressed: () async => await audio.resume(),
              icon: const Icon(Icons.play_arrow, size: 36),
            ),
            IconButton(
              onPressed: () async => await audio.pause(),
              icon: const Icon(Icons.pause, size: 36),
            ),
            IconButton(
              onPressed: next,
              icon: const Icon(Icons.skip_next, size: 36),
            ),
          ],
        ),

        // SLIDER
        Slider(
          min: 0,
          max: duration.inSeconds > 0 ? duration.inSeconds.toDouble() : 1,
          value: position.inSeconds.toDouble().clamp(
              0, duration.inSeconds > 0 ? duration.inSeconds.toDouble() : 1),
          onChanged: (value) async {
            await audio.player.seek(Duration(seconds: value.toInt()));
          },
        ),

        // DURASI
        Text(
          "${position.inMinutes}:${(position.inSeconds % 60).toString().padLeft(2, '0')} / "
          "${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}",
        ),

        // PICK FILE
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: ElevatedButton.icon(
            onPressed: pickLocalAudio,
            icon: const Icon(Icons.folder),
            label: const Text('Pilih Audio Lokal'),
          ),
        ),

        // LIST
        Expanded(
          child: ListView.builder(
            itemCount: MediaData.audioItems.length,
            itemBuilder: (context, index) {
              final item = MediaData.audioItems[index];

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