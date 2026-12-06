enum SortMode { recent, oldest, titleAsc, titleDesc, artist, duration, size }

extension SortModeLabel on SortMode {
  String get label {
    switch (this) {
      case SortMode.recent:
        return 'Ajoutés récemment (date du fichier)';
      case SortMode.oldest:
        return 'Plus anciens d’abord';
      case SortMode.titleAsc:
        return 'Titre A → Z';
      case SortMode.titleDesc:
        return 'Titre Z → A';
      case SortMode.artist:
        return 'Artiste';
      case SortMode.duration:
        return 'Durée (les plus longs d’abord)';
      case SortMode.size:
        return 'Taille (les plus gros d’abord)';
    }
  }
}
