import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Petites barres qui bougent : indique le morceau en cours de lecture.
/// Elles s'arrêtent quand la musique est en pause.
class NowPlayingBars extends StatefulWidget {
  final Color color;
  final bool animate;
  final double size;

  const NowPlayingBars({
    super.key,
    required this.color,
    required this.animate,
    this.size = 20,
  });

  @override
  State<NowPlayingBars> createState() => _NowPlayingBarsState();
}

class _NowPlayingBarsState extends State<NowPlayingBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant NowPlayingBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_c.isAnimating) {
      _c.repeat();
    } else if (!widget.animate && _c.isAnimating) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value * 2 * math.pi;
          double h(double phase) => 0.25 + 0.75 * ((math.sin(t + phase) + 1) / 2);
          final heights = [h(0), h(2.1), h(4.2)];
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final v in heights)
                Container(
                  width: widget.size * 0.22,
                  height: widget.size * v,
                  decoration: BoxDecoration(
                    color: widget.color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
