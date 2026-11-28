import 'package:clever_portfolio/core/theme/theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A mouse outline whose wheel-dot rolls down and fades — "scroll" hint for
/// the hero. Plays a few cycles then rests (a forever-looping controller
/// would request frames on an idle page). Reduced-motion → static.
class ScrollCue extends StatefulWidget {
  /// Creates a [ScrollCue].
  const ScrollCue({super.key});

  @override
  State<ScrollCue> createState() => _ScrollCueState();
}

class _ScrollCueState extends State<ScrollCue>
    with SingleTickerProviderStateMixin {
  static const int _cycles = 6;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 0;
    } else if (!_c.isAnimating && _c.value == 0) {
      _c.repeat(count: _cycles);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onSurfaceVariant;
    return RepaintBoundary(
      child: CustomPaint(
        size: Size(22.r, 34.r),
        painter: _MousePainter(
          progress: _c,
          curve: context.motion.curveEntrance,
          color: color,
        ),
      ),
    );
  }
}

class _MousePainter extends CustomPainter {
  _MousePainter({
    required this.progress,
    required this.curve,
    required this.color,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Curve curve;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final body = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width / 2),
    );
    canvas.drawRRect(
      body.deflate(0.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = color,
    );
    final t = curve.transform(progress.value);
    final travel = size.height * 0.28;
    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.28 + travel * t),
      size.width * 0.09,
      Paint()..color = color.withValues(alpha: 1 - t),
    );
  }

  @override
  bool shouldRepaint(_MousePainter old) => old.color != color;
}
