class Track {
  final String path;
  final String title;
  final String artist;
  final String album;
  final String folder;
  final int durationMs;
  final int sizeBytes;
  final int modifiedMs;

  const Track({
    required this.path,
    required this.title,
    required this.artist,
    required this.album,
    required this.folder,
    required this.durationMs,
    this.sizeBytes = 0,
    this.modifiedMs = 0,
  });

  Track copyWith({String? title, String? artist}) => Track(
        path: path,
        title: title ?? this.title,
        artist: artist ?? this.artist,
        album: album,
        folder: folder,
        durationMs: durationMs,
        sizeBytes: sizeBytes,
        modifiedMs: modifiedMs,
      );

  Duration get duration => Duration(milliseconds: durationMs);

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

  Map<String, dynamic> toJson() => {
        'path': path,
        'title': title,
        'artist': artist,
        'album': album,
        'folder': folder,
        'ms': durationMs,
        'size': sizeBytes,
        'mod': modifiedMs,
      };

  factory Track.fromJson(Map<String, dynamic> j) => Track(
        path: j['path'] as String,
        title: j['title'] as String,
        artist: j['artist'] as String,
        album: j['album'] as String,
        folder: j['folder'] as String,
        durationMs: (j['ms'] as num).toInt(),
        sizeBytes: ((j['size'] as num?) ?? 0).toInt(),
        modifiedMs: ((j['mod'] as num?) ?? 0).toInt(),
      );
}
