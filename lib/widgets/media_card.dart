import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/media_item.dart';

class MediaCard extends StatefulWidget {
  final MediaItem item;
  final VoidCallback onTap;

  const MediaCard({
    Key? key,
    required this.item,
    required this.onTap,
  }) : super(key: key);

  @override
  State<MediaCard> createState() => _MediaCardState();
}

class _MediaCardState extends State<MediaCard> {
  bool isFav = false;

  @override
  void initState() {
    super.initState();
    loadFavorite();
  }

  // 🔥 CEK FAVORIT
  Future<void> loadFavorite() async {
    final prefs = await SharedPreferences.getInstance();
    final favList = prefs.getStringList('favorites') ?? [];

    setState(() {
      isFav = favList.contains(widget.item.title);
    });
  }

  // 🔥 TOGGLE FAVORIT
  Future<void> toggleFavorite() async {
    final prefs = await SharedPreferences.getInstance();
    final favList = prefs.getStringList('favorites') ?? [];

    if (isFav) {
      favList.remove(widget.item.title);
    } else {
      favList.add(widget.item.title);
    }

    await prefs.setStringList('favorites', favList);

    setState(() {
      isFav = !isFav;
    });
  }

  @override
  Widget build(BuildContext context) {
    final icon = widget.item.type == 'audio'
        ? Icons.audiotrack
        : Icons.video_library;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(icon),
        ),
        title: Text(widget.item.title),
        subtitle: Text('Sumber: ${widget.item.source}'),

        // 🔥 GANTI TRAILING JADI 2 ICON
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ❤️ FAVORIT
            IconButton(
              onPressed: toggleFavorite,
              icon: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? Colors.red : null,
              ),
            ),

            // ▶️ PLAY
            const Icon(Icons.play_arrow),
          ],
        ),

        onTap: widget.onTap,
      ),
    );
  }
}