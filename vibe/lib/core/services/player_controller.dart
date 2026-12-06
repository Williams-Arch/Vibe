import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../models/track.dart';
import 'user_data_store.dart';

/// Lecteur audio : file d'attente, lecture, pause, suivant, précédent, minuterie...
/// La lecture continue en arrière-plan avec notification (just_audio_background).
class PlayerController extends ChangeNotifier {
  final AudioPlayer player = AudioPlayer();

  List<Track> _queue = [];
  int _index = 0;
  bool _shuffle = false;
  LoopMode _loop = LoopMode.off;

  Timer? _sleepTimer;
  DateTime? _sleepEnd;
  bool _sleepAtTrackEnd = false;

  PlayerController() {
    player.currentIndexStream.listen((i) {
      if (i != null && i != _index && i < _queue.length) {
        if (_sleepAtTrackEnd) {
          _sleepAtTrackEnd = false;
          player.pause();
        }
        _index = i;
        notifyListeners();
      }
    });
    player.playerStateStream.listen((s) {
      if (_sleepAtTrackEnd && s.processingState == ProcessingState.completed) {
        _sleepAtTrackEnd = false;
      }
      notifyListeners();
    });
  }

  List<Track> get queue => _queue;

  /// Morceau en cours (avec titre/artiste modifiés par l'utilisateur).
  Track? get current => (_queue.isEmpty || _index >= _queue.length)
      ? null
      : userDataStore.apply(_queue[_index]);

  bool get playing => player.playing;
  bool get shuffle => _shuffle;
  LoopMode get loop => _loop;

  // ---------- minuterie d'arrêt ----------
  bool get sleepActive => _sleepEnd != null || _sleepAtTrackEnd;

  String get sleepLabel {
    if (_sleepAtTrackEnd) return 'À la fin du morceau';
    final end = _sleepEnd;
    if (end == null) return '';
    final left = end.difference(DateTime.now());
    final minutes = math.max(1, (left.inSeconds / 60).ceil());
    return '$minutes min restantes';
  }

  void setSleepTimer(Duration d) {
    cancelSleep();
    _sleepEnd = DateTime.now().add(d);
    _sleepTimer = Timer(d, _fadeAndPause);
    notifyListeners();
  }

  void sleepAtTrackEnd() {
    cancelSleep();
    _sleepAtTrackEnd = true;
    notifyListeners();
  }

  void cancelSleep() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepEnd = null;
    _sleepAtTrackEnd = false;
    notifyListeners();
  }

  Future<void> _fadeAndPause() async {
    _sleepTimer = null;
    _sleepEnd = null;
    notifyListeners();
    try {
      for (var i = 9; i >= 0; i--) {
        await player.setVolume(i / 10);
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
      await player.pause();
      await player.setVolume(1.0);
    } catch (_) {}
  }

  // ---------- lecture ----------
  Future<void> playQueue(List<Track> tracks, int index) async {
    if (tracks.isEmpty) return;
    _queue = List<Track>.from(tracks);
    _index = index;
    notifyListeners();
    try {
      final sources = _queue.map((raw) {
        final t = userDataStore.apply(raw);
        return AudioSource.uri(
          Uri.file(t.path),
          tag: MediaItem(
            id: t.path,
            title: t.title,
            artist: t.artist,
            album: t.album,
            duration: t.durationMs > 0 ? t.duration : null,
          ),
        );
      }).toList();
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
