import 'package:clever_portfolio/core/theme/theme_extensions.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

/// A trailing ring that follows the mouse (desktop only): it lags the native
/// cursor by `motion.cursorLerp` per frame and swells into a soft disc over
/// anything clickable. The native cursor is kept — the ring is decoration,
/// never the pointer itself, so precision and accessibility are untouched.
///
/// "Clickable" is detected generically: once per frame (only while the mouse
/// moved) it hit-tests the pointer position and asks the first
/// [RenderMouseRegion] that declares a cursor whether it is
/// [SystemMouseCursors.click] — exactly what the engine uses to pick the
/// native cursor. No widget has to opt in.
///
/// Cost discipline: the ticker runs only while the ring is catching up or
/// morphing; per frame only a `Transform` offset changes over a tiny
/// [RepaintBoundary]. Touch-only devices never emit hover, so it never shows.
/// Reduced-motion → disabled.
class CursorFollower extends StatefulWidget {
  /// Wraps [child] (the whole page) with the trailing ring.
  const CursorFollower({required this.child, super.key});

  /// The page.
  final Widget child;

  @override
  State<CursorFollower> createState() => _CursorFollowerState();
}

class _CursorFollowerState extends State<CursorFollower>
    with SingleTickerProviderStateMixin {
  static const double _box = 72;

  late final Ticker _ticker = createTicker(_onTick);
  final ValueNotifier<Offset> _pos = ValueNotifier<Offset>(Offset.zero);
  final ValueNotifier<double> _hot = ValueNotifier<double>(0);

  Offset? _pointer;
  bool _moved = false;
  bool _hotTarget = false;
  bool _visible = false;
  bool _enabled = true;
  double _lerp = 0.18;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lerp = context.motion.cursorLerp;
    _enabled = !MediaQuery.disableAnimationsOf(context);
    if (!_enabled && _visible) setState(() => _visible = false);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _pos.dispose();
    _hot.dispose();
    super.dispose();
  }

  void _onHover(PointerHoverEvent e) {
    if (!_enabled || e.kind != PointerDeviceKind.mouse) return;
    if (_pointer == null) _pos.value = e.position; // first sighting: no fly-in
    _pointer = e.position;
    _moved = true;
    if (!_visible) setState(() => _visible = true);
    if (!_ticker.isActive) _ticker.start();
  }

  void _onExit(PointerExitEvent e) {
    if (_visible) setState(() => _visible = false);
    _pointer = null;
  }

  bool _clickableAt(Offset global) {
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(
      result,
      global,
      View.of(context).viewId,
    );
    for (final entry in result.path) {
      final target = entry.target;
      if (target is RenderMouseRegion && target.cursor != MouseCursor.defer) {
        return target.cursor == SystemMouseCursors.click;
      }
    }
    return false;
  }

  void _onTick(Duration _) {
    final pointer = _pointer;
    if (pointer == null) return _ticker.stop();
    if (_moved) {
      _hotTarget = _clickableAt(pointer);
      _moved = false;
    }
    final delta = pointer - _pos.value;
    final hotDelta = (_hotTarget ? 1.0 : 0.0) - _hot.value;
    if (delta.distance < 0.1 && hotDelta.abs() < 0.01) {
      _pos.value = pointer;
      _hot.value = _hotTarget ? 1 : 0;
      return _ticker.stop();
    }
    _pos.value += delta * _lerp;
    _hot.value += hotDelta * 0.2;
  }

  @override
  Widget build(BuildContext context) {
    final color = context.colors.primary;
    return MouseRegion(
      opaque: false,
      onHover: _onHover,
      onExit: _onExit,
      child: Stack(
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _visible ? 1 : 0,
                duration: context.motion.hover,
                child: ValueListenableBuilder<Offset>(
                  valueListenable: _pos,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      size: const Size.square(_box),
                      painter: _RingPainter(hot: _hot, color: color),
                    ),
                  ),
                  builder: (context, pos, child) => Align(
                    alignment: AlignmentDirectional.topStart,
                    child: Transform.translate(
                      offset: pos - const Offset(_box / 2, _box / 2),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.hot, required this.color}) : super(repaint: hot);

  final ValueNotifier<double> hot;
  final Color color;

  static const double _rest = 16;
  static const double _swell = 32;

  @override
  void paint(Canvas canvas, Size size) {
    final t = hot.value.clamp(0.0, 1.0);
    final center = size.center(Offset.zero);
    final radius = _rest + (_swell - _rest) * t;
    if (t > 0) {
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = color.withValues(alpha: 0.14 * t),
      );
    }
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = color.withValues(alpha: 0.9 - 0.5 * t),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.color != color;
}
