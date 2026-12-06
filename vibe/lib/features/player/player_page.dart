import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/models/track.dart';
import '../../core/services/cover_loader.dart';
import '../../core/services/library_controller.dart';
import '../../core/services/player_controller.dart';
import '../../core/services/track_style_store.dart';
import '../../core/settings/app_settings.dart';
import '../../core/widgets/soon_placeholder.dart';

/// Écran de lecture, style Neon Green : anneau de progression autour de la pochette.
class PlayerPage extends StatefulWidget {
  const PlayerPage({super.key});

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  double? _dragProgress;
  Duration _lastTotal = Duration.zero;

  @override
  void initState() {
    super.initState();
    playerController.addListener(_sync);
    appSettings.addListener(_sync);
    _sync();
  }

  void _sync() {
    final run = playerController.playing && !appSettings.lightEffects;
    if (run && !_anim.isAnimating) {
      _anim.repeat();
    } else if (!run && _anim.isAnimating) {
      _anim.stop();
    }
  }

  @override
  void dispose() {
    playerController.removeListener(_sync);
    appSettings.removeListener(_sync);
    _anim.dispose();
    super.dispose();
  }

  String _fmt(Duration d) {
    final s = d.inSeconds;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  void _drag(Offset p) {
    final dx = p.dx - 150;
    final dy = p.dy - 150;
    var a = math.atan2(dy, dx) + math.pi / 2;
    if (a < 0) a += 2 * math.pi;
    setState(() => _dragProgress = (a / (2 * math.pi)).clamp(0.0, 1.0));
  }

  Future<void> _endDrag() async {
    final p = _dragProgress;
    if (p != null && _lastTotal.inMilliseconds > 0) {
      await playerController.seek(
        Duration(milliseconds: (p * _lastTotal.inMilliseconds).round()),
      );
    }
    if (mounted) setState(() => _dragProgress = null);
  }

  Future<void> _pickImage(Track track) async {
    try {
      final picker = ImagePicker();
      final x = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (x == null) return;
      await trackStyleStore.setImage(track.path, x.path);
    } catch (_) {}
  }

  void _showStyleSheet(Track track) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        final style = trackStyleStore.styleFor(track.path);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choisir une image dans la galerie'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(track);
                },
              ),
              if (style != null) ...[
                ListTile(
                  leading: Icon(
                    !style.asBackground
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                  ),
                  title: const Text('Afficher dans le cadre'),
                  onTap: () {
                    Navigator.pop(ctx);
                    trackStyleStore.setBackground(track.path, false);
                  },
                ),
                ListTile(
                  leading: Icon(
                    style.asBackground
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                  ),
                  title: const Text('Afficher en fond d’écran'),
                  onTap: () {
                    Navigator.pop(ctx);
                    trackStyleStore.setBackground(track.path, true);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.restore),
                  title: const Text('Retirer l’image (retour automatique)'),
                  onTap: () {
                    Navigator.pop(ctx);
                    trackStyleStore.clear(track.path);
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showSleepSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        void pick(String msg, VoidCallback action) {
          Navigator.pop(ctx);
          action();
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(msg)));
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text('Minuterie d’arrêt'),
                subtitle: Text('La musique s’arrête après ce délai'),
              ),
              for (final m in const [15, 30, 45, 60])
                ListTile(
                  leading: const Icon(Icons.bedtime_outlined),
                  title: Text('$m minutes'),
                  onTap: () => pick(
                    'Arrêt dans $m minutes',
                    () => playerController.setSleepTimer(Duration(minutes: m)),
                  ),
                ),
              ListTile(
                leading: const Icon(Icons.music_note),
                title: const Text('À la fin du morceau'),
                onTap: () => pick(
                  'Arrêt à la fin du morceau',
                  playerController.setSleepEndOfTrack,
                ),
              ),
              if (playerController.sleepActive)
                ListTile(
                  leading: const Icon(Icons.timer_off_outlined),
                  title: const Text('Annuler la minuterie'),
                  onTap: () => pick('Minuterie annulée', playerController.cancelSleep),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _editTrack(Track track) async {
    final titleCtrl = TextEditingController(text: track.title);
    final artistCtrl = TextEditingController(text: track.artist);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modifier le morceau'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Titre'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: artistCtrl,
              decoration: const InputDecoration(labelText: 'Artiste'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Seul le nom affiché dans Vibe change, pas le fichier.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    final newTitle = titleCtrl.text;
    final newArtist = artistCtrl.text;
    titleCtrl.dispose();
    artistCtrl.dispose();
    if (ok == true) {
      await libraryController.editTrack(track, newTitle, newArtist);
    }
  }

  void _showInfo(Track track) {
    final mb = track.sizeBytes / (1024 * 1024);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Infos du morceau'),
        content: SingleChildScrollView(
          child: Text(
            'Titre : ${track.title}\n'
            'Artiste : ${track.artist}\n'
            'Album : ${track.album}\n'
            'Durée : ${track.durationLabel}\n'
            'Taille : ${mb.toStringAsFixed(1)} Mo\n'
            'Dossier : ${track.folder}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _icon(ColorScheme cs) =>
      Container(color: cs.surface, child: Icon(Icons.music_note, size: 90, color: cs.primary));

  Widget _cover(Track track, TrackStyle? style, ColorScheme cs) {
    if (style != null && !style.asBackground) {
      return Image.file(
        File(style.imagePath),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => _icon(cs),
      );
    }
    return FutureBuilder<Uint8List?>(
      future: coverLoader.coverFor(track.path),
      builder: (context, snap) {
        final bytes = snap.data;
        if (bytes == null) return _icon(cs);
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (context, error, stack) => _icon(cs),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([playerController, trackStyleStore, appSettings]),
      builder: (context, _) => _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final track = playerController.current;

    if (track == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lecture en cours')),
        body: const SoonPlaceholder(
          icon: Icons.music_off,
          message: 'Aucun morceau en lecture. Choisis une musique dans ta bibliothèque.',
        ),
      );
    }

    final style = trackStyleStore.styleFor(track.path);
    final asBg = style != null && style.asBackground;
    final onBg = asBg ? Colors.white : cs.onSurface;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: onBg,
        title: const Text('Lecture en cours'),
        centerTitle: true,
        actions: [
          if (playerController.sleepActive)
            const Icon(Icons.bedtime_outlined, size: 20),
          IconButton(
            tooltip: 'Image du thème',
            icon: const Icon(Icons.image_outlined),
            onPressed: () => _showStyleSheet(track),
          ),
          PopupMenuButton<String>(
            tooltip: 'Plus',
            onSelected: (v) {
              if (v == 'sleep') _showSleepSheet();
              if (v == 'edit') _editTrack(track);
              if (v == 'info') _showInfo(track);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'sleep', child: Text('Minuterie d’arrêt')),
              PopupMenuItem(value: 'edit', child: Text('Modifier titre et artiste')),
              PopupMenuItem(value: 'info', child: Text('Infos du morceau')),
            ],
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (asBg) ...[
            Image.file(
              File(style.imagePath),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => const SizedBox.shrink(),
            ),
            Container(color: Colors.black.withAlpha(150)),
          ],
          if (!asBg && !appSettings.lightEffects)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 140,
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _anim,
                    builder: (context, _) => CustomPaint(
                      painter: _BarsPainter(t: _anim.value, color: cs.primary),
                    ),
                  ),
                ),
              ),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  StreamBuilder<Duration?>(
                    stream: playerController.player.durationStream,
                    builder: (context, ds) {
                      final total = ds.data ?? track.duration;
                      _lastTotal = total;
                      return StreamBuilder<Duration>(
                        stream: playerController.player.positionStream,
                        builder: (context, ps) {
                          final pos = ps.data ?? Duration.zero;
                          final progress = _dragProgress ??
                              (total.inMilliseconds == 0
                                  ? 0.0
                                  : (pos.inMilliseconds / total.inMilliseconds)
                                      .clamp(0.0, 1.0));
                          final shownPos = _dragProgress != null
                              ? Duration(
                                  milliseconds:
                                      (_dragProgress! * total.inMilliseconds)
                                          .round(),
                                )
                              : pos;
                          return Column(
                            children: [
                              GestureDetector(
                                onPanStart: (d) => _drag(d.localPosition),
                                onPanUpdate: (d) => _drag(d.localPosition),
                                onPanEnd: (_) => _endDrag(),
                                child: SizedBox(
                                  width: 300,
                                  height: 300,
                                  child: CustomPaint(
                                    painter: _RingPainter(
                                      progress: progress,
                                      color: cs.primary,
                                      track: onBg.withAlpha(40),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(28),
                                      child: ClipOval(
                                        child: SizedBox.expand(
                                          child: _cover(track, style, cs),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                track.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: tt.titleLarge?.copyWith(color: onBg),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                track.artist,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tt.bodyMedium?.copyWith(
                                  color: onBg.withAlpha(180),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _fmt(shownPos),
                                    style: tt.bodySmall?.copyWith(color: onBg),
                                  ),
                                  Text(
                                    _fmt(total),
                                    style: tt.bodySmall?.copyWith(color: onBg),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _SoftButton(
                        icon: Icons.shuffle,
                        active: playerController.shuffle,
                        onTap: playerController.toggleShuffle,
                      ),
                      _SoftButton(
                        icon: Icons.skip_previous,
                        size: 56,
                        onTap: playerController.previous,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: cs.primary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: cs.primary.withAlpha(110),
                              blurRadius: 24,
                            ),
                          ],
                        ),
                        child: IconButton(
                          iconSize: 44,
                          color: cs.onPrimary,
                          onPressed: playerController.toggle,
                          icon: Icon(
                            playerController.playing
                                ? Icons.pause
                                : Icons.play_arrow,
                          ),
                        ),
                      ),
                      _SoftButton(
                        icon: Icons.skip_next,
                        size: 56,
                        onTap: playerController.next,
                      ),
                      _SoftButton(
                        icon: playerController.loop == LoopMode.one
                            ? Icons.repeat_one
                            : Icons.repeat,
                        active: playerController.loop != LoopMode.off,
                        onTap: playerController.cycleLoop,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bouton rond avec effet de relief doux.
class _SoftButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  final double size;

  const _SoftButton({
    required this.icon,
    required this.onTap,
    this.active = false,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: cs.surface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(dark ? 120 : 40),
              offset: const Offset(4, 4),
              blurRadius: 10,
            ),
            BoxShadow(
              color: Colors.white.withAlpha(dark ? 14 : 200),
              offset: const Offset(-4, -4),
              blurRadius: 10,
            ),
          ],
        ),
        child: Icon(
          icon,
          color: active ? cs.primary : cs.onSurface.withAlpha(200),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color track;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.track,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 10;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );

    final rect = Rect.fromCircle(center: center, radius: radius);
    final sweep = 2 * math.pi * progress;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..color = color.withAlpha(110)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );

    final angle = -math.pi / 2 + sweep;
    final knob = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    canvas.drawCircle(knob, 9, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.track != track;
}

/// Barres décoratives animées pendant la lecture (elles ne réagissent pas encore au son).
class _BarsPainter extends CustomPainter {
  final double t;
  final Color color;

  _BarsPainter({required this.t, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const n = 36;
    final w = size.width / n;
    final paint = Paint()
      ..color = color.withAlpha(90)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w * 0.45;
    for (var i = 0; i < n; i++) {
      final v = (math.sin(t * 2 * math.pi * (1 + (i % 3)) + i * 0.55) + 1) / 2;
      final weight = 0.35 + 0.65 * ((i * 37) % 10) / 10;
      final h = 12 + v * (size.height - 12) * weight;
      final x = i * w + w / 2;
      canvas.drawLine(Offset(x, size.height), Offset(x, size.height - h), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BarsPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.color != color;
}
