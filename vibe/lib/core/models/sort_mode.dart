import 'track.dart';

enum SortMode { recent, oldest, titleAsc, titleDesc, artistAsc, durationDesc, sizeDesc }

extension SortModeLabel on SortMode {
  String get label {
    switch (this) {
      case SortMode.recent:
        return 'Récemment ajoutés en premier';
      case SortMode.oldest:
        return 'Plus anciens d’abord';
      case SortMode.titleAsc:
        return 'Titre A → Z';
      case SortMode.titleDesc:
        return 'Titre Z → A';
      case SortMode.artistAsc:
        return 'Artiste A → Z';
      case SortMode.durationDesc:
        return 'Durée (plus longs d’abord)';
      case SortMode.sizeDesc:
        return 'Taille (plus gros d’abord)';
    }
  }
}

List<Track> sortTracks(List<Track> input, SortMode mode) {
  final list = List<Track>.from(input);
  int byTitle(Track a, Track b) =>
      a.title.toLowerCase().compareTo(b.title.toLowerCase());
  switch (mode) {
    case SortMode.recent:
      list.sort((a, b) => b.modifiedMs.compareTo(a.modifiedMs));
      break;
    case SortMode.oldest:
      list.sort((a, b) => a.modifiedMs.compareTo(b.modifiedMs));
      break;
    case SortMode.titleAsc:
      list.sort(byTitle);
      break;
    case SortMode.titleDesc:
      list.sort((a, b) => byTitle(b, a));
      break;
    case SortMode.artistAsc:
      list.sort((a, b) {
        final c = a.artist.toLowerCase().compareTo(b.artist.toLowerCase());
        return c != 0 ? c : byTitle(a, b);
      });
      break;
    case SortMode.durationDesc:
      list.sort((a, b) => b.durationMs.compareTo(a.durationMs));
      break;
    case SortMode.sizeDesc:
      list.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
      break;
  }
  return list;
}
