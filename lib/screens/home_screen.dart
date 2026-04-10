import 'package:flutter/material.dart';
import 'audio_screen.dart';
import 'video_screen.dart';
import 'audio_sedih_screen.dart';
import 'video_belajar_screen.dart';
import 'favorite_screen.dart'; // 🔥 TAMBAH INI

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5, // 🔥 DARI 4 JADI 5
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Smart Media Hub'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Audio'),
              Tab(text: 'Video'),
              Tab(text: 'Sedih 😢'),
              Tab(text: 'Belajar 🎓'),
              Tab(text: 'Favorit ❤️'), // 🔥 TAB BARU
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            AudioScreen(),
            VideoScreen(),
            AudioSedihScreen(),
            VideoBelajarScreen(),
            FavoriteScreen(), // 🔥 TAMBAH INI
          ],
        ),
      ),
    );
  }
}