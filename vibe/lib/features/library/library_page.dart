import 'package:flutter/material.dart';

import '../../core/models/track.dart';
import '../../core/services/library_controller.dart';
import '../../core/widgets/permission_card.dart';
import '../../core/widgets/soon_placeholder.dart';
import '../../core/widgets/track_list.dart';
import 'track_list_page.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: libraryController,
      builder: (context, _) {
        final lib = libraryController;
        final scanning = lib.status == LibraryStatus.scanning;
        Widget body;
        if (lib.status == LibraryStatus.needPermission) {
          body = const Center(child: PermissionCard());
        } else if (lib.tracks.isEmpty && !scanning) {
          body = const SoonPlaceholder(
            icon: Icons.music_off,
            message:
                'Aucune musique trouvée. Vérifie l’autorisation dans les réglages du téléphone, puis touche Actualiser en haut.',
          );
        } else {
          body = TabBarView(
            children: [
              TrackListView(tracks: lib.tracks),
              _GroupList(
                groups: lib.groupBy((t) => t.artist),
                icon: Icons.person,
              ),
              _GroupList(
                groups: lib.groupBy((t) => t.album),
                icon: Icons.album,
              ),
              _GroupList(
                groups: lib.groupBy((t) => t.folder),
                icon: Icons.folder,
                labelOf: (key) => key.split('/').last,
              ),
            ],
          );
        }
        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Bibliothèque'),
              actions: [
                const SortButton(),
                IconButton(
                  tooltip: 'Actualiser',
                  onPressed: libraryController.requestAndScan,
                  icon: const Icon(Icons.refresh),
                ),
              ],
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
            body: Column(
              children: [
                if (scanning)
                  LinearProgressIndicator(
                    value: lib.total == 0 ? null : lib.scanned / lib.total,
                  ),
                Expanded(child: body),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GroupList extends StatelessWidget {
  final Map<String, List<Track>> groups;
  final IconData icon;
  final String Function(String key)? labelOf;

  const _GroupList({required this.groups, required this.icon, this.labelOf});

  @override
  Widget build(BuildContext context) {
    final keys = groups.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    final cs = Theme.of(context).colorScheme;
    return ListView.builder(
      itemCount: keys.length,
      itemBuilder: (context, i) {
        final key = keys[i];
        final list = groups[key]!;
        final label = labelOf == null ? key : labelOf!(key);
        return ListTile(
          leading: Icon(icon, color: cs.primary),
          title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text('${list.length} morceaux'),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TrackListPage(title: label, tracks: list),
              ),
            );
          },
        );
      },
    );
  }
}
