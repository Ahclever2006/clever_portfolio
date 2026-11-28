import 'package:clever_portfolio/core/widgets/page_scroll.dart';
import 'package:flutter/material.dart';

/// Builds with this widget's scroll progress through the viewport, in 0..1 —
/// for scroll-*scrubbed* effects (a value tied to position, not time).
///
/// Progress is `0` when the widget's top edge sits at [start] × viewport
/// height and `1` when its bottom edge reaches [end] × viewport height.
///
/// Only [builder] reruns per scroll tick (via a [ValueNotifier] that ignores
/// unchanged values); pass expensive, progress-independent content as
/// [child]. Reduced-motion, or no [PageScroll] ancestor → constant `1`.
class ScrollProgressBuilder extends StatefulWidget {
  /// Creates a [ScrollProgressBuilder].
  const ScrollProgressBuilder({
    required this.builder,
    this.child,
    this.start = 1,
    this.end = 1,
    super.key,
  });

  /// Builds the output for the current progress.
  final ValueWidgetBuilder<double> builder;

  /// Progress-independent subtree handed to [builder].
  final Widget? child;

  /// Viewport fraction where the top edge yields progress 0.
  final double start;

  /// Viewport fraction where the bottom edge yields progress 1.
  final double end;

  @override
  State<ScrollProgressBuilder> createState() => _ScrollProgressBuilderState();
}

class _ScrollProgressBuilderState extends State<ScrollProgressBuilder> {
  final GlobalKey _boxKey = GlobalKey();
  final ValueNotifier<double> _progress = ValueNotifier<double>(0);
  ScrollController? _controller;
  double _viewport = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _viewport = MediaQuery.sizeOf(context).height;
    final next = MediaQuery.disableAnimationsOf(context)
        ? null
        : PageScroll.maybeOf(context);
    if (next != _controller) {
      _controller?.removeListener(_sync);
      _controller = next?..addListener(_sync);
    }
    if (_controller == null) {
      _progress.value = 1;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_sync);
    _progress.dispose();
    super.dispose();
  }

  void _sync() {
    if (!mounted) return;
    final box = _boxKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final span = (widget.start - widget.end) * _viewport + box.size.height;
    _progress.value = span <= 0
        ? 1
        : ((widget.start * _viewport - top) / span).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: _boxKey,
      child: ValueListenableBuilder<double>(
        valueListenable: _progress,
        builder: widget.builder,
        child: widget.child,
      ),
    );
  }
}
