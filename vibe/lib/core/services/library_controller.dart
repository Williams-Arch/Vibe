import 'dart:convert';
import 'dart:io';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/sort_mode.dart';
import '../models/track.dart';
import '../settings/app_settings.dart';
import 'title_cleaner.dart';
import 'user_data_store.dart';

enum LibraryStatus { idle, needPermission, scanning, ready }

/// Détecte les musiques du téléphone, les mémorise, les trie et les met à disposition.
class LibraryController extends ChangeNotifier {
  static const _exts = {'mp3', 'wav', 'flac', 'm4a', 'aac', 'ogg', 'opus'};
  static const _skipDirs = {
    'android',
    'notifications',
    'ringtones',
    'alarms',
    'recordings',
  };

  List<Track> _raw = [];
  List<Track> _view = [];
  Map<String, Track> _byPath = {};
  LibraryStatus _status = LibraryStatus.idle;
  int _scanned = 0;
  int _total = 0;
  bool _permanentlyDenied = false;
  bool _started = false;
  bool _scanning = false;
  final Map<String, Track> _cacheByPath = {};

  LibraryController() {
    userDataStore.addListener(_rebuildView);
    appSettings.addListener(_rebuildView);
  }

  /// Morceaux triés selon le réglage choisi, avec les titres modifiés appliqués.
  List<Track> get tracks => _view;
  LibraryStatus get status => _status;
  int get scanned => _scanned;
  int get total => _total;
  bool get permanentlyDenied => _permanentlyDenied;

  Track? byPath(String path) => _byPath[path];

  Map<String, List<Track>> groupBy(String Function(Track) keyOf) {
    final map = <String, List<Track>>{};
    for (final t in _view) {
      map.putIfAbsent(keyOf(t), () => <Track>[]).add(t);
    }
    return map;
  }

  void _rebuildView() {
    final list = _raw.map(userDataStore.apply).toList();
    final i = appSettings.sortIndex;
    final mode =
        (i >= 0 && i < SortMode.values.length) ? SortMode.values[i] : SortMode.recent;
    int cmpTitle(Track a, Track b) =>
        a.title.toLowerCase().compareTo(b.title.toLowerCase());
    switch (mode) {
      case SortMode.recent:
        list.sort((a, b) => b.addedMs.compareTo(a.addedMs));
        break;
      case SortMode.oldest:
        list.sort((a, b) => a.addedMs.compareTo(b.addedMs));
        break;
      case SortMode.titleAsc:
        list.sort(cmpTitle);
        break;
      case SortMode.titleDesc:
        list.sort((a, b) => cmpTitle(b, a));
        break;
      case SortMode.artist:
        list.sort((a, b) {
          final c = a.artist.toLowerCase().compareTo(b.artist.toLowerCase());
          return c != 0 ? c : cmpTitle(a, b);
        });
        break;
      case SortMode.duration:
        list.sort((a, b) => b.durationMs.compareTo(a.durationMs));
        break;
      case SortMode.size:
        list.sort((a, b) => b.size.compareTo(a.size));
        break;
    }
    _view = list;
    _byPath = {for (final t in list) t.path: t};
    notifyListeners();
  }

  /// Appelé une fois au lancement : charge la mémoire, demande l'accès, analyse.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    await _loadCache();
    await requestAndScan();
    try {
      await Permission.notification.request();
    } catch (_) {}
  }

  Future<void> requestAndScan() async {
    var granted = await _hasPermission();
    if (!granted) granted = await _askPermission();
    if (!granted) {
      _status = LibraryStatus.needPermission;
      notifyListeners();
      return;
    }
    await scan();
  }

  Future<bool> _hasPermission() async {
    try {
      if (await Permission.audio.isGranted) return true;
      if (await Permission.storage.isGranted) return true;
    } catch (_) {}
    return false;
  }

  Future<bool> _askPermission() async {
    try {
      final results = await [Permission.audio, Permission.storage].request();
      final audio = results[Permission.audio];
      final storage = results[Permission.storage];
      if ((audio?.isGranted ?? false) || (storage?.isGranted ?? false)) {
        _permanentlyDenied = false;
        return true;
      }
      _permanentlyDenied = (audio?.isPermanentlyDenied ?? false) ||
          (storage?.isPermanentlyDenied ?? false);
    } catch (_) {}
    return false;
  }

  Future<File> _cacheFile() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/library_v2.json');
  }

  Future<void> _loadCache() async {
    try {
      final file = await _cacheFile();
      if (!await file.exists()) return;
      final raw = jsonDecode(await file.readAsString()) as List<dynamic>;
      final list =
          raw.map((e) => Track.fromJson(e as Map<String, dynamic>)).toList();
      for (final t in list) {
        _cacheByPath[t.path] = t;
      }
      _raw = list;
      _status = LibraryStatus.ready;
      _rebuildView();
    } catch (_) {}
  }

  Future<void> _saveCache() async {
    try {
      final file = await _cacheFile();
      await file.writeAsString(
        jsonEncode(_raw.map((t) => t.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<void> scan() async {
    if (_scanning) return;
    _scanning = true;
    _status = LibraryStatus.scanning;
    _scanned = 0;
    _total = 0;
    notifyListeners();

    final found = <Track>[];
    try {
      final files = <String>[];
      await _collect(Directory('/storage/emulated/0'), files);
      _total = files.length;
      notifyListeners();
      for (var i = 0; i < files.length; i++) {
        found.add(_readTrack(files[i]));
        _scanned = i + 1;
        if (i % 8 == 0) {
          notifyListeners();
          await Future<void>.delayed(Duration.zero);
        }
      }
    } catch (_) {}

    _raw = found;
    for (final t in found) {
      _cacheByPath[t.path] = t;
    }
    _status = LibraryStatus.ready;
    _scanning = false;
    _rebuildView();
    await _saveCache();
  }

  Future<void> _collect(Directory dir, List<String> out) async {
    List<FileSystemEntity> entries;
    try {
      entries = await dir.list(followLinks: false).toList();
    } catch (_) {
      return;
    }
    for (final e in entries) {
      final name = e.path.split('/').last;
      if (e is Directory) {
        if (name.startsWith('.') || _skipDirs.contains(name.toLowerCase())) {
          continue;
        }
        try {
          if (File('${e.path}/.nomedia').existsSync()) continue;
        } catch (_) {}
        await _collect(e, out);
      } else if (e is File) {
        final dot = name.lastIndexOf('.');
        if (dot > 0 &&
            _exts.contains(name.substring(dot + 1).toLowerCase())) {
          out.add(e.path);
        }
      }
    }
  }

  Track _readTrack(String path) {
    final cached = _cacheByPath[path];
    if (cached != null) return cached;

    final file = File(path);
    final name = path.split('/').last;
    final dot = name.lastIndexOf('.');
    final base = dot > 0 ? name.substring(0, dot) : name;

    final cleaned = cleanFileName(base);
    var title = cleaned.title;
    var artist = cleaned.artist ?? 'Artiste inconnu';
    var album = 'Album inconnu';
    var ms = 0;
    try {
      final md = readMetadata(file, getImage: false);
      final t = md.title;
      final a = md.artist;
      final al = md.album;
      if (t != null && t.trim().isNotEmpty) title = t.trim();
      if (a != null && a.trim().isNotEmpty) artist = a.trim();
      if (al != null && al.trim().isNotEmpty) album = al.trim();
      ms = md.duration?.inMilliseconds ?? 0;
    } catch (_) {}

    var added = 0;
    var size = 0;
    try {
      final st = file.statSync();
      added = st.modified.millisecondsSinceEpoch;
      size = st.size;
    } catch (_) {}

    return Track(
      path: path,
      title: title,
      artist: artist,
      album: album,
      folder: file.parent.path,
      durationMs: ms,
      addedMs: added,
      size: size,
    );
  }
}

final libraryController = LibraryController();
