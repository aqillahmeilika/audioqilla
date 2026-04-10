import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/media_data.dart';
import '../models/media_item.dart';
import '../widgets/media_card.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  List<MediaItem> favItems = [];

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  // 🔥 LOAD DATA FAVORIT
  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favTitles = prefs.getStringList('favorites') ?? [];

    final allItems = [
      ...MediaData.audioItems,
      ...MediaData.videoItems,
    ];

    setState(() {
      favItems = allItems
          .where((item) => favTitles.contains(item.title))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Favorit ❤️"),
      ),
      body: favItems.isEmpty
          ? const Center(
              child: Text(
                "Belum ada favorit 😢",
                style: TextStyle(fontSize: 16),
              ),
            )
          : RefreshIndicator(
              onRefresh: loadFavorites,
              child: ListView.builder(
                itemCount: favItems.length,
                itemBuilder: (context, index) {
                  final item = favItems[index];

                  return MediaCard(
                    item: item,
                    onTap: () {
                      // optional: bisa play langsung
                    },
                  );
                },
              ),
            ),
    );
  }
}