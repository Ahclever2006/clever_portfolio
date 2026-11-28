import 'package:clever_portfolio/core/theme/theme_extensions.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Smooths **mouse-wheel** scrolling of [controller]: each notch moves a target
/// and the real offset eases toward it every frame (`motion.wheelLerp`), the
/// way Lenis does on the web — instead of Flutter Web's raw ~100 px jumps.
///
/// Place this **inside** the scroll view, wrapping its content: pointer-signal
/// claims are first-come, and hit-testing reaches this (deeper) listener
/// before the `Scrollable`'s own, so the wheel is ours and the default jump
/// never runs. Nested horizontal scrollables still claim their own axis.
///
/// Scope, deliberately narrow:
/// * Only `PointerDeviceKind.mouse` — trackpads already deliver smooth,
///   inertial deltas and keep native handling (smoothing them adds lag).
/// * Yields to any other driver: if something else animates the position
///   (nav `ensureVisible`, back-to-top, keyboard, scrollbar drag), the next
///   frame sees a non-idle activity and drops its own target.
/// * Reduced-motion → disabled (native wheel).
/// * The ticker runs only while easing toward a target.
class SmoothWheelScroll extends StatefulWidget {
  /// Creates a [SmoothWheelScroll] driving [controller].
  const SmoothWheelScroll({
    required this.controller,
    required this.child,
    super.key,
  });

  /// The page scroll controller to drive.
  final ScrollController controller;

  /// The scroll view's content.
  final Widget child;

  @override
  State<SmoothWheelScroll> createState() => _SmoothWheelScrollState();
}

class _SmoothWheelScrollState extends State<SmoothWheelScroll>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  double? _target;
  double _lerp = 0.11;
  bool _enabled = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lerp = context.motion.wheelLerp;
    _enabled = !MediaQuery.disableAnimationsOf(context);
    if (!_enabled) _stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _stop() {
    _target = null;
    if (_ticker.isActive) _ticker.stop();
  }

  void _onSignal(PointerSignalEvent event) {
    if (!_enabled || event is! PointerScrollEvent) return;
    if (event.kind != PointerDeviceKind.mouse) return;
    if (!widget.controller.hasClients) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (e) {
      final position = widget.controller.position;
      final from = _ticker.isActive
          ? (_target ?? position.pixels)
          : position.pixels;
      _target = (from + (e as PointerScrollEvent).scrollDelta.dy).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      if (!_ticker.isActive) _ticker.start();
    });
  }

  void _onTick(Duration _) {
    final target = _target;
    if (target == null || !widget.controller.hasClients) return _stop();
    final position = widget.controller.position;
    // Someone else is driving (ensureVisible / animateTo / drag / fling) —
    // their activity reports isScrolling; our own jumpTo leaves it idle.
    if (position.isScrollingNotifier.value) return _stop();
    final diff = target - position.pixels;
    if (diff.abs() < 0.5) {
      position.jumpTo(target);
      return _stop();
    }
    position.jumpTo(position.pixels + diff * _lerp);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      // Translucent: claim wheel events over gaps between children too.
      behavior: HitTestBehavior.translucent,
      onPointerSignal: _onSignal,
      child: widget.child,
    );
  }
}
