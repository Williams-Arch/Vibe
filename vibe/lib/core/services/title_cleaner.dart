/// Nettoie un nom de fichier téléchargé (ex. « kulturr_-_Tuba__Clip_officiel_(256k) »)
/// et en sort un titre lisible et, si possible, l'artiste.
class CleanedName {
  final String title;
  final String? artist;
  const CleanedName(this.title, this.artist);
}

CleanedName cleanFileName(String base) {
  var t = base.replaceAll('_', ' ');
  t = t.replaceAll(RegExp(r'\(\s*\d{3,4}p\s*\)', caseSensitive: false), ' ');
  t = t.replaceAll(
    RegExp(r'\(\s*\d{2,3}\s*k(bps)?\s*\)', caseSensitive: false),
    ' ',
  );
  t = t.replaceAll(RegExp(r'\b20\d{6}\b(\s+\d{3,})?'), ' ');
  t = t.replaceAll(
    RegExp(
      r'[\(\[][^\)\]]*(official|officiel|clip|video|vidéo|lyrics?|paroles|audio|visualizer)[^\)\]]*[\)\]]',
      caseSensitive: false,
    ),
    ' ',
  );
  t = t.replaceAll(
    RegExp(
      r'\s+(official\s+(music\s+)?(video|audio)|clip\s+officiel|paroles|lyrics?)\s*$',
      caseSensitive: false,
    ),
    ' ',
  );
  t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
  t = t.replaceAll(RegExp(r'^[\-\|\s]+|[\-\|\s]+$'), '').trim();
  if (t.isEmpty) t = base.replaceAll('_', ' ').trim();

  final m = RegExp(r'\s[-–—]\s').firstMatch(t);
  if (m != null) {
    final a = t.substring(0, m.start).trim();
    final b = t.substring(m.end).trim();
    if (a.isNotEmpty && b.isNotEmpty && a.length <= 60) {
      return CleanedName(b, a);
    }
  }
  return CleanedName(t, null);
}
