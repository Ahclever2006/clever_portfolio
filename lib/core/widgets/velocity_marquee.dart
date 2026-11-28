import 'dart:math' as math;

import 'package:clever_portfolio/core/widgets/page_scroll.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/scheduler.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// An endless horizontal band that drifts on its own and **reacts to the page
/// scroll**: scrolling down speeds it up (up to ~7×) in its own direction,
/// scrolling up flips it — the band feels physically coupled to the wheel.
///
/// [child] is one repeat *unit*; it is tiled as often as needed to cover the
/// viewport twice and wrapped seamlessly.
///
/// Cost discipline:
/// * The ticker runs **only while the band is on screen** (and never under
///   reduced-motion) — off-screen it costs nothing.
/// * Per frame only a `Transform` offset changes; the tiled row sits in a
///   [RepaintBoundary], so its glyphs are recorded once and the compositor
///   just slides the cached layer.
class VelocityMarquee extends StatefulWidget {
  /// Creates a [VelocityMarquee] tiling [child].
  const VelocityMarquee({
    required this.child,
    this.speed = 1,
    this.reverse = false,
    super.key,
  });

  /// One repeat unit (laid out at its intrinsic width).
  final Widget child;

  /// Base drift in px per 60 Hz frame.
  final double speed;

  /// Drift rightwards instead of leftwards (for counter-moving rows).
  final bool reverse;

  @override
  State<VelocityMarquee> createState() => _VelocityMarqueeState();
}

class _VelocityMarqueeState extends State<VelocityMarquee>
    with SingleTickerProviderStateMixin {
  static const double _boostPerPx = 0.2;
  static const double _maxBoost = 6;

  final Key _detectorKey = UniqueKey();
  final GlobalKey _unitKey = GlobalKey();
  final ValueNotifier<double> _x = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(_onTick);

  ScrollController? _page;
  double _unit = 0;
  int _copies = 3;
  double? _lastPage;
  Duration _lastTick = Duration.zero;
  int _dir = 1;
  bool _visible = false;
  bool _motion = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _page = PageScroll.maybeOf(context);
    _motion = !MediaQuery.disableAnimationsOf(context);
    _syncTicker();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _x.dispose();
    super.dispose();
  }

  void _measure() {
    if (!mounted) return;
    final box = _unitKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || box.size.width <= 0) return;
    final width = MediaQuery.sizeOf(context).width;
    final copies = math.max(2, (width * 2 / box.size.width).ceil() + 1);
    _unit = box.size.width;
    if (copies != _copies) setState(() => _copies = copies);
  }

  void _syncTicker() {
    final run = _visible && _motion;
    if (run && !_ticker.isActive) {
      _lastTick = Duration.zero;
      _lastPage = null;
      _ticker.start();
    } else if (!run && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    if (_unit <= 0) return;
    // Frame-rate independent: dt in 60 Hz frames (clamped across hitches).
    final dt = _lastTick == Duration.zero
        ? 1.0
        : ((elapsed - _lastTick).inMicroseconds / 16667).clamp(0.0, 4.0);
    _lastTick = elapsed;

    var boost = 1.0;
    final page = _page;
    if (page != null && page.hasClients) {
      final now = page.offset;
      final last = _lastPage ?? now;
      _lastPage = now;
      final velocity = dt == 0 ? 0.0 : (now - last) / dt;
      if (velocity > 0.5) _dir = 1;
      if (velocity < -0.5) _dir = -1;
      boost = 1 + math.min(velocity.abs() * _boostPerPx, _maxBoost);
    }

    final sign = widget.reverse ? -1 : 1;
    var x = _x.value - widget.speed * _dir * sign * boost * dt;
    // Seamless wrap within one unit.
    if (x <= -_unit) x += _unit;
    if (x > 0) x -= _unit;
    _x.value = x;
  }

  @override
  Widget build(BuildContext context) {
    final row = RepaintBoundary(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          KeyedSubtree(key: _unitKey, child: widget.child),
          for (var i = 1; i < _copies; i++) widget.child,
        ],
      ),
    );

    return VisibilityDetector(
      key: _detectorKey,
      onVisibilityChanged: (info) {
        if (!mounted) return;
        _visible = info.visibleFraction > 0;
        _syncTicker();
      },
      // The band is decorative and tiles in absolute x, so it is laid out LTR
      // regardless of locale (an RTL row would tile from the wrong edge).
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ClipRect(
          child: OverflowBox(
            alignment: AlignmentDirectional.centerStart,
            maxWidth: double.infinity,
            fit: OverflowBoxFit.deferToChild,
            child: ValueListenableBuilder<double>(
              valueListenable: _x,
              child: row,
              builder: (context, x, child) =>
                  Transform.translate(offset: Offset(x, 0), child: child),
            ),
          ),
        ),
      ),
    );
  }
}
