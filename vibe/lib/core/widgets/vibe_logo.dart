import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Logo Vibe : onde sonore néon rose et cyan.
class VibeLogo extends StatelessWidget {
  final double width;
  final double phase;

  const VibeLogo({super.key, this.width = 240, this.phase = 0});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 0.5,
      child: CustomPaint(painter: _WavePainter(phase)),
    );
  }
}

class _WavePainter extends CustomPainter {
  final double phase;

  _WavePainter(this.phase);

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;

    void drawWave(
        Color color, double amp, double freq, double ph, double strokeWidth) {
      final path = Path();
      const steps = 120;
      for (int i = 0; i <= steps; i++) {
        final t = i / steps;
        final x = t * size.width;
        final envelope = math.sin(t * math.pi);
        final y = midY +
            math.sin(t * freq * 2 * math.pi + ph) *
                amp *
                envelope *
                size.height /
                2;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      final glow = Paint()
        ..color = color.withAlpha(110)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 3
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      final line = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, glow);
      canvas.drawPath(path, line);
    }

    drawWave(const Color(0xFFFF4FD8), 0.9, 2.0, phase, 2.2);
    drawWave(const Color(0xFF22D3EE), 0.7, 3.0, -phase * 1.3 + 1, 2.0);
    drawWave(const Color(0xFFFFFFFF), 0.4, 1.5, phase * 0.7, 1.4);

    final center = Offset(size.width / 2, midY);
    canvas.drawCircle(
      center,
      9,
      Paint()
        ..color = const Color(0xFF22D3EE).withAlpha(140)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(center, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) =>
      oldDelegate.phase != phase;
}
