import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Pulls [child] toward the mouse while hovered and springs it back with an
/// elastic overshoot on exit — the "magnetic button" micro-interaction.
///
/// The hover region is the *untransformed* box, so the child drifting never
/// changes what counts as "inside". Reduced-motion → static.
class Magnetic extends StatefulWidget {
  /// Creates a [Magnetic] wrapper.
  const Magnetic({required this.child, this.strength = 0.3, super.key});

  /// The element to attract.
  final Widget child;

  /// Fraction of the pointer's offset-from-centre the child follows.
  final double strength;

  @override
  State<Magnetic> createState() => _MagneticState();
}

class _MagneticState extends State<Magnetic> {
  static const Duration _follow = Duration(milliseconds: 350);
  static const Duration _release = Duration(milliseconds: 900);

  Offset _target = Offset.zero;
  bool _released = true;

  void _onHover(PointerHoverEvent e) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    setState(() {
      _released = false;
      _target =
          (e.localPosition - box.size.center(Offset.zero)) * widget.strength;
    });
  }

  void _onExit(PointerExitEvent e) => setState(() {
    _released = true;
    _target = Offset.zero;
  });

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return MouseRegion(
      opaque: false,
      onHover: _onHover,
      onExit: _onExit,
      child: TweenAnimationBuilder<Offset>(
        // Retargeting restarts from the current value — no jumps mid-flight.
        tween: Tween<Offset>(end: _target),
        duration: _released ? _release : _follow,
        curve: _released ? Curves.elasticOut : Curves.easeOutCubic,
        child: widget.child,
        builder: (context, offset, child) =>
            Transform.translate(offset: offset, child: child),
      ),
    );
  }
}
