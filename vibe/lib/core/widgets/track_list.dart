import 'package:flutter/material.dart';

import '../models/track.dart';
import '../services/player_controller.dart';
import '../services/user_data_store.dart';
import 'now_playing_bars.dart';
import 'track_actions.dart';

class TrackTile extends StatelessWidget {
  final Track track;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isCurrent;
  final bool isPlaying;

  const TrackTile({
    super.key,
    required this.track,
    required this.onTap,
    this.onLongPress,
    this.isCurrent = false,
    this.isPlaying = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fav = userDataStore.isFavorite(track.path);
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: cs.primary.withAlpha(isCurrent ? 70 : 40),
        child: isCurrent
            ? NowPlayingBars(color: cs.primary, animate: isPlaying)
            : Icon(Icons.music_note, color: cs.primary),
      ),
      title: Text(
        track.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: isCurrent
            ? TextStyle(color: cs.primary, fontWeight: FontWeight.w700)
            : null,
      ),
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
/// Le morceau en cours est mis en évidence avec des barres animées.
class TrackListView extends StatelessWidget {
  final List<Track> tracks;
  final Playlist? fromPlaylist;

  const TrackListView({super.key, required this.tracks, this.fromPlaylist});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([userDataStore, playerController]),
      builder: (context, _) {
        final currentPath = playerController.current?.path;
        final playing = playerController.playing;
        return ListView.builder(
          itemCount: tracks.length,
          itemExtent: 64,
          itemBuilder: (context, i) {
            final t = tracks[i];
            return TrackTile(
              track: t,
              isCurrent: t.path == currentPath,
              isPlaying: playing,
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
