import 'dart:math' as math;

import 'package:clever_portfolio/core/theme/theme_extensions.dart';
import 'package:flutter/material.dart';

/// A fixed topographic contour-line field behind the page — iso-lines of a
/// seeded gradient-noise height map, traced with marching squares.
///
/// Cost discipline (it sits behind the entire page):
/// * **Static.** No ticker, no timer — zero idle cost. The page content
///   scrolling over a fixed field already gives the depth.
/// * The path is computed once per *size bucket* (viewport rounded up to
///   [_bucket] px) and cached in State, so a window drag-resize only re-traces
///   when it crosses a bucket edge. Theme changes only recolour.
/// * Callers wrap it in a `RepaintBoundary`, so it is rasterised once.
class ContourBackground extends StatefulWidget {
  /// Creates a [ContourBackground].
  const ContourBackground({this.seed = 7, super.key});

  /// Noise seed — different seeds give different terrain.
  final int seed;

  @override
  State<ContourBackground> createState() => _ContourBackgroundState();
}

class _ContourBackgroundState extends State<ContourBackground> {
  static const double _bucket = 256;

  Size? _traced;
  Path? _path;

  Path _pathFor(Size size) {
    final bucketed = Size(
      (size.width / _bucket).ceil() * _bucket,
      (size.height / _bucket).ceil() * _bucket,
    );
    if (_path == null || _traced != bucketed) {
      _path = _ContourTracer(widget.seed).trace(bucketed);
      _traced = bucketed;
    }
    return _path!;
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = context.colors.onSurface.withValues(
      alpha: dark ? 0.065 : 0.075,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        if (!size.isFinite || size.isEmpty) return const SizedBox.shrink();
        return CustomPaint(
          size: size,
          painter: _ContourPainter(path: _pathFor(size), color: color),
        );
      },
    );
  }
}

class _ContourPainter extends CustomPainter {
  const _ContourPainter({required this.path, required this.color});

  final Path path;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = color,
      );
  }

  @override
  bool shouldRepaint(_ContourPainter old) =>
      !identical(old.path, path) || old.color != color;
}

/// Marching-squares iso-line tracer over fractal gradient noise.
class _ContourTracer {
  _ContourTracer(int seed) : _noise = _GradientNoise(seed);

  final _GradientNoise _noise;

  /// Grid cell in px — small enough that the piecewise-linear lines read as
  /// smooth curves.
  static const double _cell = 12;

  /// Terrain feature scale (lower = broader hills).
  static const double _freq = 0.0026;

  /// Iso-levels traced across the normalised height range.
  static const int _levels = 14;

  double _height(double x, double y) {
    final fx = x * _freq;
    final fy = y * _freq;
    // 3-octave fBm, roughly in −1..1.
    return (_noise.at(fx, fy) +
            0.5 * _noise.at(fx * 2.03, fy * 2.03) +
            0.25 * _noise.at(fx * 4.01, fy * 4.01)) /
        1.1;
  }

  Path trace(Size size) {
    final cols = (size.width / _cell).ceil() + 1;
    final rows = (size.height / _cell).ceil() + 1;
    final field = List<double>.generate(
      cols * rows,
      (i) => _height((i % cols) * _cell, (i ~/ cols) * _cell),
    );
    double v(int c, int r) => field[r * cols + c];

    final path = Path();
    for (var l = 0; l < _levels; l++) {
      final level = -0.8 + 1.6 * (l + 0.5) / _levels;
      for (var r = 0; r < rows - 1; r++) {
        for (var c = 0; c < cols - 1; c++) {
          final a = v(c, r); // top-left
          final b = v(c + 1, r); // top-right
          final cc = v(c + 1, r + 1); // bottom-right
          final d = v(c, r + 1); // bottom-left
          final index =
              (a > level ? 8 : 0) |
              (b > level ? 4 : 0) |
              (cc > level ? 2 : 0) |
              (d > level ? 1 : 0);
          if (index == 0 || index == 15) continue;

          final x = c * _cell;
          final y = r * _cell;
          double t(double p, double q) => (level - p) / (q - p);
          Offset top() => Offset(x + _cell * t(a, b), y);
          Offset right() => Offset(x + _cell, y + _cell * t(b, cc));
          Offset bottom() => Offset(x + _cell * t(d, cc), y + _cell);
          Offset left() => Offset(x, y + _cell * t(a, d));

          void seg(Offset p, Offset q) => path
            ..moveTo(p.dx, p.dy)
            ..lineTo(q.dx, q.dy);

          switch (index) {
            case 1 || 14:
              seg(left(), bottom());
            case 2 || 13:
              seg(bottom(), right());
            case 3 || 12:
              seg(left(), right());
            case 4 || 11:
              seg(top(), right());
            case 5:
              seg(left(), top());
              seg(bottom(), right());
            case 6 || 9:
              seg(top(), bottom());
            case 7 || 8:
              seg(left(), top());
            case 10:
              seg(top(), right());
              seg(left(), bottom());
          }
        }
      }
    }
    return path;
  }
}

/// Classic 2D gradient (Perlin) noise with a seeded permutation table.
class _GradientNoise {
  _GradientNoise(int seed) {
    final p = List<int>.generate(256, (i) => i)..shuffle(math.Random(seed));
    _perm = [...p, ...p];
  }

  late final List<int> _perm;

  static double _fade(double t) => t * t * t * (t * (t * 6 - 15) + 10);

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  static double _grad(int hash, double x, double y) => switch (hash & 7) {
    0 => x + y,
    1 => -x + y,
    2 => x - y,
    3 => -x - y,
    4 => x,
    5 => -x,
    6 => y,
    _ => -y,
  };

  double at(double x, double y) {
    final xi = x.floor() & 255;
    final yi = y.floor() & 255;
    final xf = x - x.floor();
    final yf = y - y.floor();
    final u = _fade(xf);
    final w = _fade(yf);
    final aa = _perm[_perm[xi] + yi];
    final ab = _perm[_perm[xi] + yi + 1];
    final ba = _perm[_perm[xi + 1] + yi];
    final bb = _perm[_perm[xi + 1] + yi + 1];
    return _lerp(
      _lerp(_grad(aa, xf, yf), _grad(ba, xf - 1, yf), u),
      _lerp(_grad(ab, xf, yf - 1), _grad(bb, xf - 1, yf - 1), u),
      w,
    );
  }
}
