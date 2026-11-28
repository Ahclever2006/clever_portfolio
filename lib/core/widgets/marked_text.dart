import 'dart:ui' show lerpDouble;

import 'package:clever_portfolio/core/theme/theme_extensions.dart';
import 'package:clever_portfolio/core/utils/markup.dart';
import 'package:clever_portfolio/core/widgets/page_scroll.dart';
import 'package:flutter/material.dart';

/// Text whose `*emphasised*` runs sit on a highlighter marker
/// (`brand.marker`, ink text on top).
class MarkedText extends StatelessWidget {
  /// Creates a [MarkedText] for already-translated [text].
  const MarkedText(this.text, {this.style, this.textAlign, super.key});

  /// Text with optional `*marker*` markup.
  final String text;

  /// Base style (colour defaults to `onSurface`).
  final TextStyle? style;

  /// Alignment.
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final ink = _MarkerInk.of(context);
    return Text.rich(
      TextSpan(
        children: [
          for (final run in parseMarkup(text))
            ink.span(run.text, emphasis: run.emphasis, lit: 1),
        ],
      ),
      style: style,
      textAlign: textAlign,
    );
  }
}

/// A large statement paragraph whose words light up one by one as it scrolls
/// through the viewport — scrubbed to the scroll position, so scrolling back
/// dims them again. `*emphasised*` words also fill in a highlighter marker.
///
/// Timing: lighting starts when the paragraph's top crosses 85% of the
/// viewport height and completes when its bottom crosses 45%.
///
/// Cost discipline: progress is quantised to quarter-word steps and the widget
/// only rebuilds when the step changes (~4×word-count rebuilds over the whole
/// scroll, not one per scroll tick). Each rebuild changes span *colours* only,
/// which `RenderParagraph` treats as a repaint — no text relayout.
///
/// Reduced-motion, or no [PageScroll] ancestor → rendered fully lit.
class ScrollWordReveal extends StatefulWidget {
  /// Creates a [ScrollWordReveal] for already-resolved [text].
  const ScrollWordReveal(this.text, {this.style, super.key});

  /// Paragraph text with optional `*marker*` markup.
  final String text;

  /// Base style.
  final TextStyle? style;

  @override
  State<ScrollWordReveal> createState() => _ScrollWordRevealState();
}

class _ScrollWordRevealState extends State<ScrollWordReveal> {
  static const double _start = 0.85;
  static const double _end = 0.45;

  /// Sub-steps per word: how finely a word's fade-in is quantised.
  static const int _steps = 4;

  final GlobalKey _boxKey = GlobalKey();
  ScrollController? _controller;
  late List<_Word> _words = _split(widget.text);
  double _viewport = 0;
  int _step = 0;
  bool _scrub = false;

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
    _scrub = _controller != null;
    if (_scrub) WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void didUpdateWidget(ScrollWordReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _words = _split(widget.text);
  }

  @override
  void dispose() {
    _controller?.removeListener(_sync);
    super.dispose();
  }

  void _sync() {
    if (!mounted) return;
    final box = _boxKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    // 0 when top is at 85% of the viewport; 1 when bottom is at 45%.
    final span = (_start - _end) * _viewport + box.size.height;
    final p = span <= 0
        ? 1.0
        : ((_start * _viewport - top) / span).clamp(0.0, 1.0);
    final step = (p * _words.length * _steps).floor();
    if (step != _step) setState(() => _step = step);
  }

  static List<_Word> _split(String text) {
    final words = <_Word>[];
    for (final run in parseMarkup(text)) {
      // Keep whitespace attached to the preceding word so a marker spans the
      // gaps *inside* an emphasised phrase but not the gap after it.
      for (final m in RegExp(r'\s*\S+\s*').allMatches(run.text)) {
        words.add(_Word(m.group(0)!, emphasis: run.emphasis));
      }
    }
    return words;
  }

  @override
  Widget build(BuildContext context) {
    final ink = _MarkerInk.of(context);
    final lit = _step / _steps;
    return Text.rich(
      key: _boxKey,
      TextSpan(
        children: [
          for (var i = 0; i < _words.length; i++)
            ink.span(
              _words[i].text,
              emphasis: _words[i].emphasis,
              lit: _scrub ? (lit - i).clamp(0.0, 1.0) : 1,
            ),
        ],
      ),
      style: widget.style,
    );
  }
}

class _Word {
  const _Word(this.text, {required this.emphasis});

  final String text;
  final bool emphasis;
}

/// Resolves span colours for a "lit" amount in 0..1 from the theme tokens.
class _MarkerInk {
  const _MarkerInk({
    required this.text,
    required this.marker,
    required this.onMarker,
  });

  factory _MarkerInk.of(BuildContext context) => _MarkerInk(
    text: context.colors.onSurface,
    marker: context.brand.marker,
    onMarker: context.brand.onMarker,
  );

  final Color text;
  final Color marker;
  final Color onMarker;

  /// Unlit words keep a ghost of themselves so the paragraph's shape reads
  /// before it lights up.
  static const double _dimAlpha = 0.16;
  static const double _dimMarkerAlpha = 0.22;

  TextSpan span(String value, {required bool emphasis, required double lit}) {
    final alpha = lerpDouble(_dimAlpha, 1, lit)!;
    if (!emphasis) {
      return TextSpan(
        text: value,
        style: TextStyle(color: text.withValues(alpha: alpha)),
      );
    }
    return TextSpan(
      text: value,
      style: TextStyle(
        color: Color.lerp(text.withValues(alpha: _dimAlpha), onMarker, lit),
        background: Paint()
          ..color = marker.withValues(
            alpha: lerpDouble(_dimMarkerAlpha, 1, lit),
          ),
      ),
    );
  }
}
