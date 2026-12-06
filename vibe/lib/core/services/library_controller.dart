import 'dart:convert';
import 'dart:io';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/track.dart';
import 'player_controller.dart';
import 'title_cleaner.dart';

enum LibraryStatus { idle, needPermission, scanning, ready }

/// Détecte les musiques du téléphone, les mémorise et les met à disposition.
class LibraryController extends ChangeNotifier {
  static const _exts = {'mp3', 'wav', 'flac', 'm4a', 'aac', 'ogg', 'opus'};
  static const _skipDirs = {
    'android',
    'notifications',
    'ringtones',
    'alarms',
    'recordings',
  };

  List<Track> _tracks = [];
  LibraryStatus _status = LibraryStatus.idle;
  int _scanned = 0;
  int _total = 0;
  bool _permanentlyDenied = false;
  bool _started = false;
  bool _scanning = false;
  final Map<String, Track> _cacheByPath = {};
  Map<String, Map<String, String>> _overrides = {};

  List<Track> get tracks => _tracks;
  LibraryStatus get status => _status;
  int get scanned => _scanned;
  int get total => _total;
  bool get permanentlyDenied => _permanentlyDenied;

  Map<String, List<Track>> groupBy(String Function(Track) keyOf) {
    final map = <String, List<Track>>{};
    for (final t in _tracks) {
      map.putIfAbsent(keyOf(t), () => <Track>[]).add(t);
    }
    return map;
  }

  /// Appelé une fois au lancement : charge la mémoire, demande l'accès, analyse.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    await _loadOverrides();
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

  Future<void> _loadOverrides() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('track_overrides');
      if (raw == null) return;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      _overrides = map.map(
        (k, v) => MapEntry(
          k,
          (v as Map<String, dynamic>).map((a, b) => MapEntry(a, b as String)),
        ),
      );
    } catch (_) {}
  }

  Track _applyOverride(Track t) {
    final o = _overrides[t.path];
    if (o == null) return t;
    return t.copyWith(title: o['t'], artist: o['a']);
  }

  /// Change le titre et l'artiste affichés dans Vibe (le fichier n'est pas modifié).
  Future<void> editTrack(Track t, String title, String artist) async {
    final newTitle = title.trim().isEmpty ? t.title : title.trim();
    final newArtist = artist.trim().isEmpty ? t.artist : artist.trim();
    final nt = t.copyWith(title: newTitle, artist: newArtist);
    _overrides[t.path] = {'t': newTitle, 'a': newArtist};
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('track_overrides', jsonEncode(_overrides));
    } catch (_) {}
    final i = _tracks.indexWhere((x) => x.path == t.path);
    if (i >= 0) _tracks[i] = nt;
    _cacheByPath[t.path] = nt;
    playerController.refreshTrack(nt);
    notifyListeners();
    await _saveCache();
  }

  Future<File> _cacheFile() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/library.json');
  }

  Future<void> _loadCache() async {
    try {
      final file = await _cacheFile();
      if (!await file.exists()) return;
      final raw = jsonDecode(await file.readAsString()) as List<dynamic>;
      final list = raw
          .map((e) => Track.fromJson(e as Map<String, dynamic>))
          .toList();
      for (final t in list) {
        _cacheByPath[t.path] = t;
      }
      _tracks = list;
      _status = LibraryStatus.ready;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _saveCache() async {
    try {
      final file = await _cacheFile();
      await file.writeAsString(
        jsonEncode(_tracks.map((t) => t.toJson()).toList()),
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

    found.sort(
      (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
    );
    _tracks = found;
    for (final t in found) {
      _cacheByPath[t.path] = t;
    }
    _status = LibraryStatus.ready;
    _scanning = false;
    notifyListeners();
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
    if (cached != null && cached.modifiedMs > 0) return _applyOverride(cached);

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

    var size = 0;
    var modified = 1;
    try {
      final st = file.statSync();
      size = st.size;
      modified = st.modified.millisecondsSinceEpoch;
      if (modified <= 0) modified = 1;
    } catch (_) {}

    return _applyOverride(
      Track(
        path: path,
        title: title,
        artist: artist,
        album: album,
        folder: file.parent.path,
        durationMs: ms,
        sizeBytes: size,
        modifiedMs: modified,
      ),
    );
  }
}

final libraryController = LibraryController();
