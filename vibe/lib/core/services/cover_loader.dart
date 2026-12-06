import 'dart:io';
import 'dart:typed_data';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';

/// Lit la pochette intégrée au fichier audio (si elle existe).
class CoverLoader {
  final Map<String, Future<Uint8List?>> _cache = {};

  Future<Uint8List?> coverFor(String path) {
    if (_cache.length > 40) _cache.clear();
    return _cache.putIfAbsent(
      path,
      () => Future<Uint8List?>(() {
        try {
          final md = readMetadata(File(path), getImage: true);
          if (md.pictures.isNotEmpty) return md.pictures.first.bytes;
        } catch (_) {}
        return null;
      }),
    );
  }
}

final coverLoader = CoverLoader();
