import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Image personnalisée d'un morceau (choisie dans la galerie).
class TrackStyle {
  final String imagePath;
  final bool asBackground;

  const TrackStyle({required this.imagePath, required this.asBackground});

  Map<String, dynamic> toJson() => {'img': imagePath, 'bg': asBackground};

  factory TrackStyle.fromJson(Map<String, dynamic> j) => TrackStyle(
        imagePath: j['img'] as String,
        asBackground: (j['bg'] as bool?) ?? false,
      );
}

/// Mémorise, pour chaque morceau, l'image choisie et sa place (cadre ou fond).
class TrackStyleStore extends ChangeNotifier {
  Map<String, TrackStyle> _styles = {};

  TrackStyle? styleFor(String trackPath) => _styles[trackPath];

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('track_styles');
      if (raw == null) return;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      _styles = map.map(
        (k, v) => MapEntry(k, TrackStyle.fromJson(v as Map<String, dynamic>)),
      );
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'track_styles',
        jsonEncode(_styles.map((k, v) => MapEntry(k, v.toJson()))),
      );
    } catch (_) {}
  }

  Future<void> setImage(String trackPath, String pickedPath) async {
    try {
      final base = await getApplicationSupportDirectory();
      final dir = Directory('${base.path}/images');
      await dir.create(recursive: true);
      final name =
          '${trackPath.hashCode.abs()}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final saved = await File(pickedPath).copy('${dir.path}/$name');
      final old = _styles[trackPath];
      _styles[trackPath] = TrackStyle(
        imagePath: saved.path,
        asBackground: old?.asBackground ?? false,
      );
      if (old != null) {
        try {
          await File(old.imagePath).delete();
        } catch (_) {}
      }
      notifyListeners();
      await _save();
    } catch (_) {}
  }

  Future<void> setBackground(String trackPath, bool asBackground) async {
    final old = _styles[trackPath];
    if (old == null) return;
    _styles[trackPath] =
        TrackStyle(imagePath: old.imagePath, asBackground: asBackground);
    notifyListeners();
    await _save();
  }

  Future<void> clear(String trackPath) async {
    final old = _styles.remove(trackPath);
    if (old != null) {
      try {
        await File(old.imagePath).delete();
      } catch (_) {}
    }
    notifyListeners();
    await _save();
  }
}

final trackStyleStore = TrackStyleStore();
