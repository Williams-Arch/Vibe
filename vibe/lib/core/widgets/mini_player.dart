import 'package:flutter/material.dart';

import '../../features/player/player_page.dart';
import '../services/player_controller.dart';

/// Petite barre de lecture en bas de l'écran.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: playerController,
      builder: (context, _) {
        final track = playerController.current;
        if (track == null) return const SizedBox.shrink();
        final cs = Theme.of(context).colorScheme;
        return Material(
          color: cs.surface,
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PlayerPage()),
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreamBuilder<Duration?>(
                  stream: playerController.player.durationStream,
                  builder: (context, ds) {
                    final total = ds.data ?? track.duration;
                    return StreamBuilder<Duration>(
                      stream: playerController.player.positionStream,
                      builder: (context, ps) {
                        final pos = ps.data ?? Duration.zero;
                        final value = total.inMilliseconds == 0
                            ? 0.0
                            : (pos.inMilliseconds / total.inMilliseconds)
                                .clamp(0.0, 1.0);
                        return LinearProgressIndicator(
                          value: value,
                          minHeight: 2,
                        );
                      },
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.music_note, color: cs.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              track.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              track.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: playerController.toggle,
                        icon: Icon(
                          playerController.playing
                              ? Icons.pause
                              : Icons.play_arrow,
                        ),
                      ),
                      IconButton(
                        onPressed: playerController.next,
                        icon: const Icon(Icons.skip_next),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
