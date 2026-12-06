import 'package:flutter/material.dart';

import '../../core/services/library_controller.dart';
import '../../core/services/player_controller.dart';
import '../../core/widgets/permission_card.dart';
import '../player/player_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: Listenable.merge([libraryController, playerController]),
      builder: (context, _) {
        final lib = libraryController;
        return Scaffold(
          appBar: AppBar(title: const Text('Vibe')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Bienvenue', style: textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text('Ta musique, ton ambiance.', style: textTheme.bodyLarge),
              const SizedBox(height: 20),
              if (lib.status == LibraryStatus.needPermission)
                const PermissionCard()
              else ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.library_music, size: 40, color: cs.primary),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${lib.tracks.length} morceaux',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lib.status == LibraryStatus.scanning
                                  ? 'Analyse en cours : ${lib.scanned} / ${lib.total}'
                                  : 'Trouvés sur ton téléphone',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: lib.tracks.isEmpty
                      ? null
                      : () => playerController.playShuffled(lib.tracks),
                  icon: const Icon(Icons.shuffle),
                  label: const Text('Lecture aléatoire'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: playerController.current == null
                      ? null
                      : () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const PlayerPage(),
                            ),
                          );
                        },
                  icon: const Icon(Icons.play_circle_outline),
                  label: const Text('Ouvrir l’écran de lecture'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
