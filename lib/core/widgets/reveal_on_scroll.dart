import 'package:clever_portfolio/core/theme/theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// How a [RevealOnScroll] child enters.
enum RevealEffect {
  /// Fade in while rising `motion.revealOffset` px.
  fadeUp,

  /// Slide up out of a clip — the child rises from below its own baseline
  /// into place, as if pushed up through a slot (editorial "line mask").
  mask,
}

/// Reveals [child] once it scrolls into view (plan.md §3.5). Honors
/// reduced-motion (renders [child] immediately).
class RevealOnScroll extends StatefulWidget {
  /// Fade-up reveal of [child] after an optional [delay].
  const RevealOnScroll({
    required this.child,
    this.delay = Duration.zero,
    super.key,
  }) : effect = RevealEffect.fadeUp;

  /// Masked line reveal of [child] after an optional [delay]. Use on display
  /// text — the clip bleeds past the box so descenders/italic overhang survive.
  const RevealOnScroll.mask({
    required this.child,
    this.delay = Duration.zero,
    super.key,
  }) : effect = RevealEffect.mask;

  /// The content to reveal.
  final Widget child;

  /// Stagger delay before the entrance animation.
  final Duration delay;

  /// The entrance style.
  final RevealEffect effect;

  @override
  State<RevealOnScroll> createState() => _RevealOnScrollState();
}

class _RevealOnScrollState extends State<RevealOnScroll>
    with SingleTickerProviderStateMixin {
  /// Unique per [State] — [VisibilityDetector] keys its global registry by this.
  final Key _detectorKey = UniqueKey();

  late final AnimationController _controller = AnimationController(vsync: this);
  Curve _curve = Curves.easeOutExpo;
  double _offset = 40;
  bool _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.motion;
    final mask = widget.effect == RevealEffect.mask;
    _controller.duration = mask ? motion.reveal : motion.entrance;
    _curve = mask ? motion.curveReveal : motion.curveEntrance;
    _offset = motion.revealOffset;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _reveal() {
    if (_shown) return;
    // Flips IgnorePointer.ignoring and — via the null callback below — detaches
    // the visibility detector.
    setState(() => _shown = true);
    if (widget.delay == Duration.zero) {
      _controller.forward();
      return;
    }
    Future<void>.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final mask = widget.effect == RevealEffect.mask;
    return VisibilityDetector(
      key: _detectorKey,
      // Detach once revealed: passing null makes VisibilityDetector `forget()`
      // this key and cancel its composition callback. ~70 of these stay mounted
      // for the life of the page, and every one still listening walks its
      // ancestor transforms on each frame — even on an idle, untouched page.
      //
      // Reveal as soon as ANY part enters the viewport. The previous `> 0.1`
      // gate never fired for sections taller than ~10× the viewport (e.g. the
      // 1-column featured stack on mobile), leaving them permanently hidden.
      onVisibilityChanged: _shown
          ? null
          : (info) {
              if (mounted && info.visibleFraction > 0) _reveal();
            },
      child: AnimatedBuilder(
        animation: _controller,
        builder: mask ? _buildMask : _buildFadeUp,
        // `child` is built ONCE and handed through the child slot, so revealing
        // never changes widget *type*. The previous
        // `_shown ? child.animate(…) : IgnorePointer(Opacity(0, child))` swap
        // failed `canUpdate` and re-inflated the entire subtree mid-scroll —
        // ~44 project cards on the Work boundary, 17 PageControllers on
        // Featured — costing several dropped frames at each section entrance.
        //
        // While hidden this also blocks hit-testing: a bare Opacity(0) stays
        // tappable, which let users tap "empty" space and open a hidden card.
        child: IgnorePointer(ignoring: !_shown, child: widget.child),
      ),
    );
  }

  Widget _buildFadeUp(BuildContext context, Widget? child) {
    final t = _curve.transform(_controller.value);
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, _offset * (1 - t)),
        child: child,
      ),
    );
  }

  Widget _buildMask(BuildContext context, Widget? child) {
    final t = _curve.transform(_controller.value);
    // Same widget shape at every t (no subtree re-inflation when the animation
    // ends); once settled the clip is simply switched off so nothing — e.g. a
    // hover lift — is cut off.
    return ClipRect(
      clipper: const _BleedClipper(),
      clipBehavior: t >= 1 ? Clip.none : Clip.hardEdge,
      child: FractionalTranslation(
        // Start fully below the (bled) clip so no sliver shows at t = 0.
        translation: Offset(0, _BleedClipper.start * (1 - t)),
        child: child,
      ),
    );
  }
}

/// Clip rect that bleeds past the child's box: display type is set with a line
/// height < 1.2, so descenders, accents and italic overhang paint outside the
/// layout box — a tight [ClipRect] would shave them off mid-animation.
class _BleedClipper extends CustomClipper<Rect> {
  const _BleedClipper();

  static const double _side = 0.15;
  static const double _top = 0.25;
  static const double _bottom = 0.3;

  /// Start translation (fraction of child height) — just past the bottom bleed.
  static const double start = 1 + _bottom + 0.1;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    -size.height * _side,
    -size.height * _top,
    size.width + size.height * _side,
    size.height * (1 + _bottom),
  );

  @override
  bool shouldReclip(_BleedClipper oldClipper) => false;
}
