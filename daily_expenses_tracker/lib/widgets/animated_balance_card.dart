import 'dart:math' as math;

import 'package:flutter/material.dart';

class AnimatedBalanceCard extends StatefulWidget {
  const AnimatedBalanceCard({super.key, required this.balance, required this.income,
    required this.expenses, required this.animate});

  final String balance;
  final String income;
  final String expenses;
  final bool animate;

  @override
  State<AnimatedBalanceCard> createState() => _AnimatedBalanceCardState();
}

class _AnimatedBalanceCardState extends State<AnimatedBalanceCard> with TickerProviderStateMixin {
  late final AnimationController _morph = AnimationController(vsync: this, duration: const Duration(seconds: 9));
  late final AnimationController _particles = AnimationController(vsync: this, duration: const Duration(seconds: 18));

  @override
  void initState() {
    super.initState();
    if (widget.animate) _startAnimations();
  }

  @override
  void didUpdateWidget(covariant AnimatedBalanceCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      if (widget.animate) {
        _startAnimations();
      } else {
        _morph.stop();
        _particles.stop();
      }
    }
  }

  void _startAnimations() {
    _morph.repeat();
    _particles.repeat();
  }

  @override
  void dispose() {
    _morph.dispose();
    _particles.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: Stack(children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(gradient: LinearGradient(
          colors: [Color(0xFF17486A), Color(0xFF2876A5), Color(0xFF4B96C2)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        )),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('TOTAL BALANCE', style: TextStyle(color: Colors.white.withValues(alpha: .72), fontSize: 11,
            fontWeight: FontWeight.w700, letterSpacing: 1.1)),
          const SizedBox(height: 8),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
            child: Text(widget.balance, style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w700))),
          const SizedBox(height: 23),
          Row(children: [
            _BalanceMetric(label: 'INCOME', value: widget.income, icon: Icons.south_west_rounded),
            const SizedBox(width: 26),
            _BalanceMetric(label: 'EXPENSES', value: widget.expenses, icon: Icons.north_east_rounded),
          ]),
        ]),
      ),
      if (widget.animate) ...[
        Positioned.fill(child: IgnorePointer(child: AnimatedBuilder(animation: _morph,
          builder: (context, child) => CustomPaint(painter: _MorphPainter(_morph.value))))),
        Positioned.fill(child: IgnorePointer(child: AnimatedBuilder(animation: _particles,
          builder: (context, child) => CustomPaint(painter: _ParticlePainter(_particles.value))))),
      ],
    ]),
  );
}

class _BalanceMetric extends StatelessWidget {
  const _BalanceMetric({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Icon(icon, size: 14, color: Colors.white70), const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w700))]),
    const SizedBox(height: 5),
    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
      child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600))),
  ]));
}

class _MorphPainter extends CustomPainter {
  _MorphPainter(this.value);
  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = value * math.pi * 2;
    final paint = Paint()..color = Colors.white.withValues(alpha: .045);
    final upper = Path()..moveTo(size.width * .55, 0)
      ..cubicTo(size.width * (.83 + .05 * math.sin(phase)), size.height * .08,
        size.width * (.68 + .08 * math.cos(phase)), size.height * .48, size.width, size.height * .3)
      ..lineTo(size.width, 0)..close();
    canvas.drawPath(upper, paint);
    final lower = Path()..moveTo(size.width * .55, size.height)
      ..cubicTo(size.width * (.74 + .08 * math.sin(phase)), size.height * .7,
        size.width * (.93 + .04 * math.cos(phase)), size.height * .92, size.width, size.height * .58)
      ..lineTo(size.width, size.height)..close();
    canvas.drawPath(lower, paint);
  }

  @override
  bool shouldRepaint(covariant _MorphPainter oldDelegate) => oldDelegate.value != value;
}

class _ParticlePainter extends CustomPainter {
  _ParticlePainter(this.value);
  final double value;
  static const int _count = 18;

  @override
  void paint(Canvas canvas, Size size) {
    for (var index = 0; index < _count; index++) {
      final seed = index * 2.399;
      final x = size.width * (.08 + .84 * ((math.sin(seed * 3) + 1) / 2));
      final y = size.height * ((index / _count + value) % 1);
      final radius = 1.2 + (index % 3) * .55;
      final opacity = .11 + .13 * math.sin(seed + value * 6).abs();
      final glow = Paint()
        ..color = Colors.white.withValues(alpha: opacity * .45)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 2.2);
      canvas.drawCircle(Offset(x, y), radius * 2, glow);
      canvas.drawCircle(Offset(x, y), radius, Paint()..color = Colors.white.withValues(alpha: opacity));
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => oldDelegate.value != value;
}