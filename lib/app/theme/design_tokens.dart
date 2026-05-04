import 'package:flutter/material.dart';

class DT {
  // Spacing (4px grid)
  static const s2 = 2.0;
  static const s4 = 4.0;
  static const s6 = 6.0;
  static const s8 = 8.0;
  static const s10 = 10.0;
  static const s12 = 12.0;
  static const s14 = 14.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s28 = 28.0;
  static const s32 = 32.0;
  static const s40 = 40.0;
  static const s48 = 48.0;

  // Radii
  static const r6 = 6.0;
  static const r8 = 8.0;
  static const r10 = 10.0;
  static const r12 = 12.0;
  static const r14 = 14.0;
  static const r16 = 16.0;
  static const r20 = 20.0;
  static const r999 = 999.0;

  // Density multiplier (set by user in settings).
  // Standard = 1.0, Compact = 0.85, Cozy = 1.12
  static double density = 1.0;

  // Helpers
  static EdgeInsets pageHpad = const EdgeInsets.symmetric(horizontal: 32);
  static const Duration anim = Duration(milliseconds: 220);
  static const Curve animCurve = Curves.easeOutCubic;
}

/// The dotted/grid pattern overlay used across all pages.
class DottedPatternPainter extends CustomPainter {
  DottedPatternPainter(
      {this.color = const Color(0x14FFFFFF), this.spacing = 18});

  final Color color;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    for (double y = 0; y < size.height; y += spacing) {
      for (double x = 0; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 0.7, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant DottedPatternPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.spacing != spacing;
}
