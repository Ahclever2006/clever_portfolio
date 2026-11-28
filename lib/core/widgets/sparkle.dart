import 'package:flutter/material.dart';

/// A four-point concave star (✦) used as a separator in display bands.
///
/// Painted rather than typed: none of the bundled faces carry U+2726, and on
/// Flutter Web a missing glyph makes the engine download a Noto fallback font
/// at runtime.
class Sparkle extends StatelessWidget {
  /// Creates a [Sparkle] of [size] in [color].
  const Sparkle({required this.size, required this.color, super.key});

  /// Edge length of the square box.
  final double size;

  /// Fill colour.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SparklePainter(color),
    );
  }
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.color != color;
}
