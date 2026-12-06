import 'package:flutter/material.dart';

import '../models/track.dart';
import '../services/player_controller.dart';

class TrackTile extends StatelessWidget {
  final Track track;
  final VoidCallback onTap;

  const TrackTile({super.key, required this.track, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: cs.primary.withAlpha(40),
        child: Icon(Icons.music_note, color: cs.primary),
      ),
      title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${track.artist} · ${track.album}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(track.durationLabel),
      onTap: onTap,
    );
  }
}

/// Liste de morceaux : toucher un titre lance la lecture de toute la liste.
class TrackListView extends StatelessWidget {
  final List<Track> tracks;

  const TrackListView({super.key, required this.tracks});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: tracks.length,
      itemExtent: 64,
      itemBuilder: (context, i) {
        return TrackTile(
          track: tracks[i],
          onTap: () => playerController.playQueue(tracks, i),
        );
      },
    );
  }
}
