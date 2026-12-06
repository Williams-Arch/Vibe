import 'package:flutter/material.dart';

import '../models/track.dart';
import '../services/player_controller.dart';
import '../services/user_data_store.dart';
import 'track_actions.dart';

class TrackTile extends StatelessWidget {
  final Track track;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const TrackTile({
    super.key,
    required this.track,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fav = userDataStore.isFavorite(track.path);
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
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (fav) Icon(Icons.favorite, size: 16, color: cs.primary),
          if (fav) const SizedBox(width: 6),
          Text(track.durationLabel),
        ],
      ),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

/// Liste de morceaux : toucher un titre lance la lecture de toute la liste,
/// un appui long ouvre le menu (favoris, playlist).
class TrackListView extends StatelessWidget {
  final List<Track> tracks;
  final Playlist? fromPlaylist;

  const TrackListView({super.key, required this.tracks, this.fromPlaylist});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: userDataStore,
      builder: (context, _) {
        return ListView.builder(
          itemCount: tracks.length,
          itemExtent: 64,
          itemBuilder: (context, i) {
            final t = tracks[i];
            return TrackTile(
              track: t,
              onTap: () => playerController.playQueue(tracks, i),
              onLongPress: () =>
                  showTrackActions(context, t, fromPlaylist: fromPlaylist),
            );
          },
        );
      },
    );
  }
}
