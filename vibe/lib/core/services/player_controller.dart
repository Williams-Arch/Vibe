import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../models/track.dart';

/// Lecteur audio : file d'attente, lecture, pause, suivant, précédent...
/// La lecture continue en arrière-plan avec notification (just_audio_background).
class PlayerController extends ChangeNotifier {
  final AudioPlayer player = AudioPlayer();

  List<Track> _queue = [];
  int _index = 0;
  bool _shuffle = false;
  LoopMode _loop = LoopMode.off;

  PlayerController() {
    player.currentIndexStream.listen((i) {
      if (i != null && i != _index && i < _queue.length) {
        _index = i;
        notifyListeners();
      }
    });
    player.playerStateStream.listen((_) => notifyListeners());
  }

  List<Track> get queue => _queue;
  Track? get current =>
      (_queue.isEmpty || _index >= _queue.length) ? null : _queue[_index];
  bool get playing => player.playing;
  bool get shuffle => _shuffle;
  LoopMode get loop => _loop;

  Future<void> playQueue(List<Track> tracks, int index) async {
    if (tracks.isEmpty) return;
    _queue = List<Track>.from(tracks);
    _index = index;
    notifyListeners();
    try {
      final sources = _queue
          .map(
            (t) => AudioSource.uri(
              Uri.file(t.path),
              tag: MediaItem(
                id: t.path,
                title: t.title,
                artist: t.artist,
                album: t.album,
                duration: t.durationMs > 0 ? t.duration : null,
              ),
            ),
          )
          .toList();
      await player.setAudioSource(
        ConcatenatingAudioSource(children: sources),
        initialIndex: index,
        initialPosition: Duration.zero,
      );
      if (_shuffle) await player.shuffle();
      await player.play();
    } catch (_) {}
  }

  Future<void> playShuffled(List<Track> tracks) async {
    if (tracks.isEmpty) return;
    _shuffle = true;
    await player.setShuffleModeEnabled(true);
    await playQueue(tracks, math.Random().nextInt(tracks.length));
  }

  Future<void> toggle() async {
    if (player.playing) {
      await player.pause();
    } else {
      await player.play();
    }
  }

  Future<void> next() => player.seekToNext();

  Future<void> previous() async {
    if (player.position > const Duration(seconds: 3)) {
      await player.seek(Duration.zero);
    } else {
      await player.seekToPrevious();
    }
  }

  Future<void> seek(Duration position) => player.seek(position);

  Future<void> toggleShuffle() async {
    _shuffle = !_shuffle;
    await player.setShuffleModeEnabled(_shuffle);
    if (_shuffle) await player.shuffle();
    notifyListeners();
  }

  Future<void> cycleLoop() async {
    switch (_loop) {
      case LoopMode.off:
        _loop = LoopMode.all;
        break;
      case LoopMode.all:
        _loop = LoopMode.one;
        break;
      case LoopMode.one:
        _loop = LoopMode.off;
        break;
    }
    await player.setLoopMode(_loop);
    notifyListeners();
  }
}

final playerController = PlayerController();
