/// Nettoie un nom de fichier du type "kulturr_-_Tuba__Clip_officiel_(256k)".
class CleanedName {
  final String title;
  final String? artist;
  const CleanedName(this.title, this.artist);
}

final RegExp _bracket = RegExp(r'[\(\[\{][^\)\]\}]*[\)\]\}]');
final RegExp _junkInBracket = RegExp(
  r'(\d{2,3}\s*k(bps)?|kbps|official|officiel|officielle|clip|lyric|lyrics|paroles|audio|video|vidéo|\bhd\b|\bhq\b|\b4k\b|visuali[sz]er|\bmv\b|explicit)',
  caseSensitive: false,
);
final RegExp _junkPhrase = RegExp(
  r'(clip officiel|clip official|official music video|official video|official audio|lyric video|lyrics video|audio officiel|vidéo officielle|video officielle|paroles)',
  caseSensitive: false,
);
final RegExp _edges = RegExp(r'^[\s\-–|]+|[\s\-–|]+$');

CleanedName cleanFileName(String base) {
  var s = base.replaceAll('_', ' ');
  s = s.replaceAllMapped(
    _bracket,
    (m) => _junkInBracket.hasMatch(m.group(0)!) ? ' ' : m.group(0)!,
  );
  s = s.replaceAll(_junkPhrase, ' ');
  s = s.replaceAll(RegExp(r'\s+'), ' ').replaceAll(_edges, '').trim();

  String? artist;
  var title = s;
  final idx = s.indexOf(' - ');
  if (idx > 0 && idx + 3 < s.length) {
    final left = s.substring(0, idx).trim();
    final right = s.substring(idx + 3).trim();
    if (right.isNotEmpty) {
      if (RegExp(r'^\d{1,3}$').hasMatch(left)) {
        title = right;
      } else {
        artist = left;
        title = right;
      }
    }
  }
  title = title.replaceAll(_edges, '').trim();
  if (title.isEmpty) title = base;
  if (artist != null && artist.isEmpty) artist = null;
  return CleanedName(title, artist);
}
