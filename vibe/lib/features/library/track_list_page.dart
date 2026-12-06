import 'package:flutter/material.dart';

import '../../core/models/track.dart';
import '../../core/services/player_controller.dart';
import '../../core/widgets/mini_player.dart';
import '../../core/widgets/track_list.dart';

class TrackListPage extends StatelessWidget {
  final String title;
  final List<Track> tracks;

  const TrackListPage({super.key, required this.title, required this.tracks});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          const SortButton(),
          IconButton(
            tooltip: 'Lecture aléatoire',
            onPressed: () => playerController.playShuffled(tracks),
            icon: const Icon(Icons.shuffle),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: TrackListView(tracks: tracks)),
          const MiniPlayer(),
        ],
      ),
    );
  }
}
