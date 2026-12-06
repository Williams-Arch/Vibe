import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/track.dart';

class Playlist {
  final String id;
  String name;
  final List<String> paths;

  Playlist({required this.id, required this.name, required this.paths});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'paths': paths};

  factory Playlist.fromJson(Map<String, dynamic> j) => Playlist(
        id: j['id'] as String,
        name: j['name'] as String,
        paths: (j['paths'] as List<dynamic>).map((e) => e as String).toList(),
      );
}

/// Favoris, playlists et titres/artistes modifiés par l'utilisateur.
class UserDataStore extends ChangeNotifier {
  final Set<String> _favorites = {};
  final List<Playlist> _playlists = [];
  final Map<String, Map<String, String>> _overrides = {};

  List<Playlist> get playlists => List.unmodifiable(_playlists);
  int get favoritesCount => _favorites.length;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('user_data');
      if (raw == null) return;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      _favorites
        ..clear()
        ..addAll(((map['fav'] ?? <dynamic>[]) as List<dynamic>).map((e) => e as String));
      _playlists
        ..clear()
        ..addAll(
          ((map['pl'] ?? <dynamic>[]) as List<dynamic>)
              .map((e) => Playlist.fromJson(e as Map<String, dynamic>)),
        );
      _overrides.clear();
      final ov = (map['ov'] ?? <String, dynamic>{}) as Map<String, dynamic>;
      ov.forEach((k, v) {
        _overrides[k] = (v as Map<String, dynamic>)
            .map((kk, vv) => MapEntry(kk, vv as String));
      });
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'user_data',
        jsonEncode({
          'fav': _favorites.toList(),
          'pl': _playlists.map((p) => p.toJson()).toList(),
          'ov': _overrides,
        }),
      );
    } catch (_) {}
  }

  // --- favoris
  bool isFavorite(String path) => _favorites.contains(path);

  Future<void> toggleFavorite(String path) async {
    if (!_favorites.remove(path)) _favorites.add(path);
    notifyListeners();
    await _save();
  }

  // --- playlists
  Future<Playlist> createPlaylist(String name) async {
    final p = Playlist(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      paths: [],
    );
    _playlists.add(p);
    notifyListeners();
    await _save();
    return p;
  }

  Future<void> deletePlaylist(String id) async {
    _playlists.removeWhere((p) => p.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> addToPlaylist(String id, String path) async {
    for (final p in _playlists) {
      if (p.id == id && !p.paths.contains(path)) p.paths.add(path);
    }
    notifyListeners();
    await _save();
  }

  Future<void> removeFromPlaylist(String id, String path) async {
    for (final p in _playlists) {
      if (p.id == id) p.paths.remove(path);
    }
    notifyListeners();
    await _save();
  }

  // --- titres / artistes modifiés
  Track apply(Track t) {
    final o = _overrides[t.path];
    if (o == null) return t;
    return t.copyWith(title: o['title'], artist: o['artist']);
  }

  Future<void> setOverride(String path, String title, String artist) async {
    final o = <String, String>{};
    if (title.trim().isNotEmpty) o['title'] = title.trim();
    if (artist.trim().isNotEmpty) o['artist'] = artist.trim();
    if (o.isEmpty) {
      _overrides.remove(path);
    } else {
      _overrides[path] = o;
    }
    notifyListeners();
    await _save();
  }
}

final userDataStore = UserDataStore();
