import 'package:flutter/material.dart';

import '../../core/models/sort_mode.dart';
import '../../core/models/track.dart';
import '../../core/services/library_controller.dart';
import '../../core/services/user_data_store.dart';
import '../../core/settings/app_settings.dart';
import '../../core/widgets/permission_card.dart';
import '../../core/widgets/soon_placeholder.dart';
import '../../core/widgets/track_actions.dart';
import '../../core/widgets/track_list.dart';
import 'playlist_page.dart';
import 'track_list_page.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  void _showSort(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text(
                  'Trier par',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              for (final m in SortMode.values)
                ListTile(
                  title: Text(m.label),
                  trailing: appSettings.sortIndex == m.index
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () {
                    appSettings.setSortIndex(m.index);
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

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
              ListenableBuilder(
                listenable: userDataStore,
                builder: (context, _) {
                  final favs = lib.tracks
                      .where((t) => userDataStore.isFavorite(t.path))
                      .toList();
                  if (favs.isEmpty) {
                    return const SoonPlaceholder(
                      icon: Icons.favorite_border,
                      message:
                          'Aucun favori. Appuie longuement sur un morceau pour l’ajouter.',
                    );
                  }
                  return TrackListView(tracks: favs);
                },
              ),
              const _PlaylistsTab(),
            ],
          );
        }
        return DefaultTabController(
          length: 6,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Bibliothèque'),
              actions: [
                IconButton(
                  tooltip: 'Trier',
                  onPressed: () => _showSort(context),
                  icon: const Icon(Icons.sort),
                ),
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
                  Tab(text: 'Favoris'),
                  Tab(text: 'Playlists'),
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

class _PlaylistsTab extends StatelessWidget {
  const _PlaylistsTab();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: userDataStore,
      builder: (context, _) {
        final lists = userDataStore.playlists;
        return ListView(
          children: [
            ListTile(
              leading: Icon(Icons.add, color: cs.primary),
              title: const Text('Nouvelle playlist'),
              onTap: () async {
                final name = await askText(
                  context,
                  title: 'Nouvelle playlist',
                  hint: 'Nom de la playlist',
                );
                if (name != null && name.trim().isNotEmpty) {
                  await userDataStore.createPlaylist(name.trim());
                }
              },
            ),
            for (final p in lists)
              ListTile(
                leading: Icon(Icons.queue_music, color: cs.primary),
                title: Text(p.name),
                subtitle: Text('${p.paths.length} morceaux'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text('Supprimer « ${p.name} » ?'),
                        content: const Text(
                          'Les musiques ne sont pas supprimées du téléphone.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Annuler'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Supprimer'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) await userDataStore.deletePlaylist(p.id);
                  },
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PlaylistPage(playlistId: p.id),
                    ),
                  );
                },
              ),
            if (lists.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Crée ta première playlist, puis ajoute des morceaux avec un appui long.',
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        );
      },
    );
  }
}
