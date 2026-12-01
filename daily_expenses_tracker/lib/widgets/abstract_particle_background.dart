import 'dart:math' as math;

import 'package:flutter/material.dart';

class AbstractParticleBackground extends StatefulWidget {
  const AbstractParticleBackground({super.key});

  @override
  State<AbstractParticleBackground> createState() => _AbstractParticleBackgroundState();
}

class _AbstractParticleBackgroundState extends State<AbstractParticleBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 72),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: SizedBox.expand(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => CustomPaint(
            painter: _AbstractParticlePainter(_controller.value),
          ),
        ),
      ),
    ),
  );
}

class _AbstractParticlePainter extends CustomPainter {
  _AbstractParticlePainter(this.progress);

  final double progress;
  static const int _particleCount = 24;
  static const List<Color> _colors = [
    Color(0xFF31B8AA),
    Color(0xFF9878D6),
    Color(0xFF75AEE5),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final phase = progress * math.pi * 2;
    for (var index = 0; index < _particleCount; index++) {
      final seed = index * 2.399963;
      final baseX = ((index * .618034 + .13) % 1) * size.width;
      final baseY = ((index * .754878 + .21) % 1) * size.height;
      final x = baseX + math.sin(phase + seed) * size.width * .018;
      final y = baseY + math.cos(phase + seed * 1.37) * size.height * .018;
      final radius = 13.0 + (index % 5) * 5.0;
      final color = _colors[index % _colors.length];

      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()
          ..color = color.withValues(alpha: .075)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 1.35),
      );
      canvas.drawCircle(
        Offset(x, y),
        radius * .55,
        Paint()..color = color.withValues(alpha: .018),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AbstractParticlePainter oldDelegate) => oldDelegate.progress != progress;
}