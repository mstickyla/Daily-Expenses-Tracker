import 'dart:math' as math;

import 'package:flutter/material.dart';

enum ParticleBurstStyle { action, budgetAlert }

void showActionParticleEffect(
  BuildContext context, {
  required ParticleBurstStyle style,
  required Offset anchorGlobal,
  Rect? boundsGlobal,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  final overlayObject = overlay.context.findRenderObject();
  if (overlayObject is! RenderBox) return;

  final anchor = overlayObject.globalToLocal(anchorGlobal);
  final bounds = boundsGlobal == null
      ? null
      : Rect.fromPoints(
          overlayObject.globalToLocal(boundsGlobal.topLeft),
          overlayObject.globalToLocal(boundsGlobal.bottomRight),
        );
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _ParticleBurst(
      style: style,
      anchor: anchor,
      bounds: bounds,
      onComplete: () {
        if (entry.mounted) {
          entry.remove();
          entry.dispose();
        }
      },
    ),
  );
  overlay.insert(entry);
}

class _ParticleBurst extends StatefulWidget {
  const _ParticleBurst({required this.style, required this.anchor, required this.bounds, required this.onComplete});

  final ParticleBurstStyle style;
  final Offset anchor;
  final Rect? bounds;
  final VoidCallback onComplete;

  @override
  State<_ParticleBurst> createState() => _ParticleBurstState();
}

class _ParticleBurstState extends State<_ParticleBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..addStatusListener((status) {
    if (status == AnimationStatus.completed) widget.onComplete();
  })..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => CustomPaint(
            key: ValueKey('particle-burst-overlay-${widget.style.name}'),
            painter: _ParticleBurstPainter(
              progress: _controller.value,
              style: widget.style,
              anchor: widget.anchor,
              bounds: widget.bounds,
            ),
            size: Size.infinite,
          ),
        ),
      ),
    ),
  );
}

class _ParticleBurstPainter extends CustomPainter {
  _ParticleBurstPainter({required this.progress, required this.style, required this.anchor, required this.bounds});

  final double progress;
  final ParticleBurstStyle style;
  final Offset anchor;
  final Rect? bounds;

  static const int _particleCount = 18;
  static const List<Color> _ambientColors = [
    Color(0xFF31B8AA),
    Color(0xFF9878D6),
    Color(0xFF75AEE5),
  ];
  static const List<Color> _alertColors = [
    Color(0xFFF15D4B),
    Color(0xFFFF8756),
    Color(0xFFFFB05C),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final eased = Curves.easeOutCubic.transform(progress);
    final opacity = math.pow(1 - progress, 1.35).toDouble();
    final rect = bounds;

    for (var index = 0; index < _particleCount; index++) {
      final angle = (math.pi * 2 * index / _particleCount) - math.pi / 2;
      final color = style == ParticleBurstStyle.action
          ? _ambientColors[index % _ambientColors.length]
          : _alertColors[index % _alertColors.length];
      final Offset position;

      if (style == ParticleBurstStyle.action || rect == null) {
        final distance = eased * (34 + (index % 4) * 11);
        position = anchor + Offset(math.cos(angle) * distance, math.sin(angle) * distance);
      } else {
        final horizontal = math.cos(angle) * (rect.width / 2 + 5 + eased * 15);
        final vertical = math.sin(angle) * (rect.height / 2 + 5 + eased * 15);
        position = rect.center + Offset(horizontal, vertical);
      }

      final radius = (2.6 + (index % 3) * .8) * (1 - progress * .3);
      canvas.drawCircle(
        position,
        radius * 2.4,
        Paint()
          ..color = color.withValues(alpha: opacity * .32)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 2.2),
      );
      canvas.drawCircle(position, radius, Paint()..color = color.withValues(alpha: opacity));
    }
  }

  @override
  bool shouldRepaint(covariant _ParticleBurstPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.style != style || oldDelegate.anchor != anchor || oldDelegate.bounds != bounds;
}