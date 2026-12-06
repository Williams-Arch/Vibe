class Track {
  final String path;
  final String title;
  final String artist;
  final String album;
  final String folder;
  final int durationMs;
  final int addedMs;
  final int size;

  const Track({
    required this.path,
    required this.title,
    required this.artist,
    required this.album,
    required this.folder,
    required this.durationMs,
    required this.addedMs,
    required this.size,
  });

  Track copyWith({String? title, String? artist}) => Track(
        path: path,
        title: title ?? this.title,
        artist: artist ?? this.artist,
        album: album,
        folder: folder,
        durationMs: durationMs,
        addedMs: addedMs,
        size: size,
      );

  Duration get duration => Duration(milliseconds: durationMs);

  DateTime get addedDate => DateTime.fromMillisecondsSinceEpoch(addedMs);

  String get folderName {
    final parts = folder.split('/');
    return parts.isEmpty ? folder : parts.last;
  }

  String get durationLabel {
    if (durationMs <= 0) return '';
    final total = Duration(milliseconds: durationMs).inSeconds;
    final m = total ~/ 60;
    final s = total % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  String get sizeLabel {
    if (size <= 0) return 'inconnue';
    final mb = size / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} Mo';
  }

  Map<String, dynamic> toJson() => {
        'path': path,
        'title': title,
        'artist': artist,
        'album': album,
        'folder': folder,
        'ms': durationMs,
        'added': addedMs,
        'size': size,
      };

  factory Track.fromJson(Map<String, dynamic> j) => Track(
        path: j['path'] as String,
        title: j['title'] as String,
        artist: j['artist'] as String,
        album: j['album'] as String,
        folder: j['folder'] as String,
        durationMs: (j['ms'] as num).toInt(),
        addedMs: (j['added'] as num?)?.toInt() ?? 0,
        size: (j['size'] as num?)?.toInt() ?? 0,
      );
}
