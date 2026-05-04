import 'dart:math';

import 'package:flutter/material.dart';

import '../app/theme/colors.dart';

/// Concentric arc-ring with the ping value in the center, animated when the
/// ping changes (which the ConnectionController mutates every 2 sec).
class PingOrb extends StatefulWidget {
  const PingOrb({
    super.key,
    required this.pingMs,
    this.size = 160,
    this.label = 'PING',
  });

  final int? pingMs;
  final double size;
  final String label;

  @override
  State<PingOrb> createState() => _PingOrbState();
}

class _PingOrbState extends State<PingOrb> with TickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat();

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
    lowerBound: 0,
    upperBound: 1,
  )..repeat(reverse: true);

  late int? _displayed = widget.pingMs;
  AnimationController? _bump;

  @override
  void didUpdateWidget(covariant PingOrb old) {
    super.didUpdateWidget(old);
    if (old.pingMs != widget.pingMs) {
      _displayed = widget.pingMs;
      _bump?.dispose();
      _bump = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 350),
      )..forward();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    _pulse.dispose();
    _bump?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_spin, _pulse]),
        builder: (_, __) {
          final t = _spin.value * 2 * pi;
          final pulse = 0.85 + 0.15 * (sin(_pulse.value * pi) + 1) / 2;
          return CustomPaint(
            painter: _OrbPainter(
              accent: accent,
              rotation: t,
              pulse: pulse,
              hasPing: _displayed != null,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _displayed?.toString() ?? '—',
                    style: TextStyle(
                      fontSize: widget.size * 0.32,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textHi,
                      height: 1,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'мс  ·  ',
                          style: TextStyle(
                            color: AppColors.textLow,
                            letterSpacing: 1.5,
                            fontSize: widget.size * 0.07,
                          ),
                        ),
                        TextSpan(
                          text: widget.label,
                          style: TextStyle(
                            color: accent,
                            letterSpacing: 1.5,
                            fontSize: widget.size * 0.07,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({
    required this.accent,
    required this.rotation,
    required this.pulse,
    required this.hasPing,
  });

  final Color accent;
  final double rotation;
  final double pulse;
  final bool hasPing;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;

    // Background disc
    final bg = Paint()
      ..shader = RadialGradient(
        colors: [
          accent.withOpacity(0.18 * pulse),
          AppColors.bgPanel,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawCircle(center, r * 0.96, bg);

    // Outer ring
    final outerRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = accent.withOpacity(0.25);
    canvas.drawCircle(center, r * 0.96, outerRing);

    // Tick ring
    final tick = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 60; i++) {
      final ang = i / 60 * 2 * pi + rotation * 0.15;
      final p1 = Offset(
        center.dx + cos(ang) * (r * 0.86),
        center.dy + sin(ang) * (r * 0.86),
      );
      final p2 = Offset(
        center.dx + cos(ang) * (r * 0.92),
        center.dy + sin(ang) * (r * 0.92),
      );
      tick.color =
          (i % 5 == 0) ? accent.withOpacity(0.55) : accent.withOpacity(0.16);
      canvas.drawLine(p1, p2, tick);
    }

    // Sweep arc
    final sweep = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: rotation,
        endAngle: rotation + pi * 0.7,
        colors: [
          accent.withOpacity(0.0),
          accent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: r * 0.78));
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r * 0.78),
      rotation,
      pi * 0.7,
      false,
      sweep,
    );

    // Inner ring
    final inner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = accent.withOpacity(hasPing ? 0.4 : 0.15);
    canvas.drawCircle(center, r * 0.7, inner);
  }

  @override
  bool shouldRepaint(covariant _OrbPainter old) =>
      old.rotation != rotation || old.pulse != pulse || old.hasPing != hasPing;
}
