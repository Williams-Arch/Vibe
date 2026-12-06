import 'package:flutter/material.dart';

import '../models/track.dart';
import '../services/user_data_store.dart';

/// Demande un texte à l'utilisateur (nom de playlist...).
Future<String?> askText(
  BuildContext context, {
  required String title,
  String initial = '',
  String hint = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _TextDialog(title: title, initial: initial, hint: hint),
  );
}

class _TextDialog extends StatefulWidget {
  final String title;
  final String initial;
  final String hint;

  const _TextDialog({
    required this.title,
    required this.initial,
    required this.hint,
  });

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final TextEditingController _c =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _c,
        autofocus: true,
        decoration: InputDecoration(hintText: widget.hint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _c.text),
          child: const Text('OK'),
        ),
      ],
    );
  }
}

/// Modifier le titre et l'artiste affichés. Renvoie [titre, artiste] ou null.
Future<List<String>?> askTrackText(
  BuildContext context,
  String title,
  String artist,
) {
  return showDialog<List<String>>(
    context: context,
    builder: (_) => _EditTrackDialog(title: title, artist: artist),
  );
}

class _EditTrackDialog extends StatefulWidget {
  final String title;
  final String artist;

  const _EditTrackDialog({required this.title, required this.artist});

  @override
  State<_EditTrackDialog> createState() => _EditTrackDialogState();
}

class _EditTrackDialogState extends State<_EditTrackDialog> {
  late final TextEditingController _title =
      TextEditingController(text: widget.title);
  late final TextEditingController _artist =
      TextEditingController(text: widget.artist);

  @override
  void dispose() {
    _title.dispose();
    _artist.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Modifier titre et artiste'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Titre'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _artist,
            decoration: const InputDecoration(labelText: 'Artiste'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, [_title.text, _artist.text]),
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}

void _snack(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// Choisir une playlist (ou en créer une) pour y ajouter un morceau.
Future<void> showAddToPlaylist(BuildContext context, Track track) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      final playlists = userDataStore.playlists;
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.7,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('Nouvelle playlist'),
                onTap: () async {
                  Navigator.pop(ctx);
                  final name = await askText(
                    context,
                    title: 'Nouvelle playlist',
                    hint: 'Nom de la playlist',
                  );
                  if (name == null || name.trim().isEmpty) return;
                  final p = await userDataStore.createPlaylist(name.trim());
                  await userDataStore.addToPlaylist(p.id, track.path);
                  _snack(context, 'Ajouté à « ${p.name} »');
                },
              ),
              for (final p in playlists)
                ListTile(
                  leading: const Icon(Icons.queue_music),
                  title: Text(p.name),
                  subtitle: Text('${p.paths.length} morceaux'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await userDataStore.addToPlaylist(p.id, track.path);
                    _snack(context, 'Ajouté à « ${p.name} »');
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// Menu d'un morceau (appui long dans une liste).
Future<void> showTrackActions(
  BuildContext context,
  Track track, {
  Playlist? fromPlaylist,
}) async {
  final fav = userDataStore.isFavorite(track.path);
  await showModalBottomSheet<void>(
    context: context,
    builder: (ctx) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(track.artist),
            ),
            ListTile(
              leading: Icon(fav ? Icons.favorite : Icons.favorite_border),
              title: Text(fav ? 'Retirer des favoris' : 'Ajouter aux favoris'),
              onTap: () {
                Navigator.pop(ctx);
                userDataStore.toggleFavorite(track.path);
              },
            ),
            ListTile(
              leading: const Icon(Icons.playlist_add),
              title: const Text('Ajouter à une playlist'),
              onTap: () {
                Navigator.pop(ctx);
                showAddToPlaylist(context, track);
              },
            ),
            if (fromPlaylist != null)
              ListTile(
                leading: const Icon(Icons.remove_circle_outline),
                title: const Text('Retirer de cette playlist'),
                onTap: () {
                  Navigator.pop(ctx);
                  userDataStore.removeFromPlaylist(fromPlaylist.id, track.path);
                },
              ),
          ],
        ),
      );
    },
  );
}
