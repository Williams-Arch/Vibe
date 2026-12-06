import 'package:flutter/material.dart';

import '../../core/widgets/soon_placeholder.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Bibliothèque'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Titres'),
              Tab(text: 'Artistes'),
              Tab(text: 'Albums'),
              Tab(text: 'Dossiers'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            SoonPlaceholder(
              icon: Icons.music_note,
              message: 'Tes titres seront détectés ici (phase 3).',
            ),
            SoonPlaceholder(
              icon: Icons.person,
              message: 'Tes artistes seront listés ici (phase 3).',
            ),
            SoonPlaceholder(
              icon: Icons.album,
              message: 'Tes albums seront listés ici (phase 3).',
            ),
            SoonPlaceholder(
              icon: Icons.folder,
              message: 'Tes dossiers audio seront listés ici (phase 3).',
            ),
          ],
        ),
      ),
    );
  }
}
