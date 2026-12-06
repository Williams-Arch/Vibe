import 'package:flutter/material.dart';

import '../models/sort_mode.dart';
import '../models/track.dart';
import '../services/player_controller.dart';
import '../settings/app_settings.dart';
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

/// Bouton « Trier par » (mémorisé dans les réglages).
class SortButton extends StatelessWidget {
  const SortButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appSettings,
      builder: (context, _) => PopupMenuButton<SortMode>(
        tooltip: 'Trier par',
        icon: const Icon(Icons.sort),
        initialValue: appSettings.sortMode,
        onSelected: appSettings.setSortMode,
        itemBuilder: (context) => [
          for (final m in SortMode.values)
            CheckedPopupMenuItem<SortMode>(
              value: m,
              checked: m == appSettings.sortMode,
              child: Text(m.label),
            ),
        ],
      ),
    );
  }
}

/// Liste de morceaux : toucher un titre lance la lecture de toute la liste.
class TrackListView extends StatelessWidget {
  final List<Track> tracks;

  const TrackListView({super.key, required this.tracks});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appSettings,
      builder: (context, _) {
        final sorted = sortTracks(tracks, appSettings.sortMode);
        return ListView.builder(
          itemCount: sorted.length,
          itemExtent: 64,
          itemBuilder: (context, i) {
            return TrackTile(
              track: sorted[i],
              onTap: () => playerController.playQueue(sorted, i),
            );
          },
        );
      },
    );
  }
}
