import 'package:clever_portfolio/core/widgets/page_scroll.dart';
import 'package:flutter/material.dart';

/// Drifts [child] upward and fades it as the page scrolls past the hero
/// (scroll-scrubbed parallax exit). The child is cached in a
/// [RepaintBoundary], so a scroll frame only re-composites its layer.
class ScrollAway extends StatelessWidget {
  /// Wraps [child] with the scroll-away exit.
  const ScrollAway({required this.child, super.key});

  /// The content to drift away.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final page = PageScroll.maybeOf(context);
    final cached = RepaintBoundary(child: child);
    if (page == null || MediaQuery.disableAnimationsOf(context)) return cached;
    final fadeOver = MediaQuery.sizeOf(context).height * 0.75;
    return AnimatedBuilder(
      animation: page,
      child: cached,
      builder: (context, child) {
        final y = page.hasClients ? page.offset.clamp(0.0, fadeOver) : 0.0;
        return Opacity(
          opacity: 1 - (y / fadeOver) * 0.85,
          child: Transform.translate(offset: Offset(0, -y * 0.3), child: child),
        );
      },
    );
  }
}
