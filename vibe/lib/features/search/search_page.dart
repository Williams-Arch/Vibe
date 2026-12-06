import 'package:flutter/material.dart';

import '../../core/models/track.dart';
import '../../core/services/library_controller.dart';
import '../../core/widgets/soon_placeholder.dart';
import '../../core/widgets/track_list.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    List<Track> results = const [];
    if (q.isNotEmpty) {
      results = libraryController.tracks
          .where(
            (t) =>
                t.title.toLowerCase().contains(q) ||
                t.artist.toLowerCase().contains(q) ||
                t.album.toLowerCase().contains(q),
          )
          .toList();
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Recherche')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Titre, artiste, album',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          Expanded(
            child: q.isEmpty
                ? const SoonPlaceholder(
                    icon: Icons.search,
                    message: 'Tape le nom d’un titre, d’un artiste ou d’un album.',
                  )
                : results.isEmpty
                    ? const SoonPlaceholder(
                        icon: Icons.search_off,
                        message: 'Aucun résultat.',
                      )
                    : TrackListView(tracks: results),
          ),
        ],
      ),
    );
  }
}
