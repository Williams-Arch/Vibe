import 'package:flutter/material.dart';

import '../player/player_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Vibe')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Bienvenue', style: textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('Ta musique, ton ambiance.', style: textTheme.bodyLarge),
          const SizedBox(height: 24),
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PlayerPage()),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cs.primary.withAlpha(120)),
              ),
              child: Row(
                children: [
                  Icon(Icons.play_circle_fill, size: 48, color: cs.primary),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Écran de lecture',
                            style: textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Aperçu du thème actuel (démo, sans son pour l\'instant)',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Tes musiques apparaîtront ici dès que la bibliothèque sera branchée.',
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
