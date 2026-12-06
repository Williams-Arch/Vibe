import 'package:flutter/material.dart';

import '../../core/models/track.dart';
import '../../core/services/library_controller.dart';
import '../../core/services/player_controller.dart';
import '../../core/services/user_data_store.dart';
import '../../core/widgets/mini_player.dart';
import '../../core/widgets/soon_placeholder.dart';
import '../../core/widgets/track_list.dart';

class PlaylistPage extends StatelessWidget {
  final String playlistId;

  const PlaylistPage({super.key, required this.playlistId});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([userDataStore, libraryController]),
      builder: (context, _) {
        Playlist? found;
        for (final p in userDataStore.playlists) {
          if (p.id == playlistId) found = p;
        }
        if (found == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const SoonPlaceholder(
              icon: Icons.queue_music,
              message: 'Cette playlist n’existe plus.',
            ),
          );
        }
        final Playlist pl = found;
        final tracks = <Track>[];
        for (final path in pl.paths) {
          final t = libraryController.byPath(path);
          if (t != null) tracks.add(t);
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(pl.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                tooltip: 'Lecture aléatoire',
                onPressed: tracks.isEmpty
                    ? null
                    : () => playerController.playShuffled(tracks),
                icon: const Icon(Icons.shuffle),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: tracks.isEmpty
                    ? const SoonPlaceholder(
                        icon: Icons.playlist_add,
                        message:
                            'Playlist vide. Appuie longuement sur un morceau pour l’ajouter ici.',
                      )
                    : TrackListView(tracks: tracks, fromPlaylist: pl),
              ),
              const MiniPlayer(),
            ],
          ),
        );
      },
    );
  }
}
