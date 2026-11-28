import 'dart:math' as math;

import 'package:clever_portfolio/core/theme/theme_extensions.dart';
import 'package:clever_portfolio/core/widgets/page_scroll.dart';
import 'package:clever_portfolio/features/projects/domain/entities/app_project.dart';
import 'package:clever_portfolio/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:clever_portfolio/features/projects/presentation/cubit/projects_state.dart';
import 'package:clever_portfolio/features/projects/presentation/widgets/app_icon_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The hero's visual: a hand of real app icons that deals itself open on load
/// (stacked deck → fan) and keeps opening as the page scrolls away — the
/// shipped catalogue as the first thing a visitor sees.
///
/// Cards are featured apps with a bundled icon (from `apps.json`, never
/// inlined). Each card is a [RepaintBoundary]; per frame only the fan's
/// transforms change. Reduced-motion → rendered fully open, static.
class HeroAppFan extends StatefulWidget {
  /// Creates a [HeroAppFan] with cards of [tile] logical px.
  const HeroAppFan({this.tile = 112, super.key});

  /// Card edge length (before `.r` scaling).
  final double tile;

  @override
  State<HeroAppFan> createState() => _HeroAppFanState();
}

class _HeroAppFanState extends State<HeroAppFan>
    with SingleTickerProviderStateMixin {
  static const int _maxCards = 7;
  static const double _introSpreadDeg = 11;
  static const double _scrollSpreadDeg = 5;

  /// Pivot distance below each card's centre, in card heights.
  static const double _pivot = 3.2;

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  bool _scheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else if (!_scheduled) {
      _scheduled = true;
      // Deal the hand just after the hero copy starts rising.
      final wait = context.motion.heroIntroDelay + context.motion.stagger * 2;
      Future<void>.delayed(wait, () {
        if (mounted) _intro.forward();
      });
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  static List<AppProject> _pick(ProjectsState state) {
    if (state is! ProjectsLoaded) return const [];
    final withIcon = state.all.where((p) => p.iconAsset != null);
    final featured = withIcon.where((p) => p.featured).take(_maxCards);
    return (featured.length >= 3 ? featured : withIcon.take(_maxCards))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final picks = _pick(context.watch<ProjectsCubit>().state);
    final tile = widget.tile.r;
    final height = tile * 2.4;
    if (picks.isEmpty) return SizedBox(height: height);

    final cards = [for (final p in picks) _FanCard(project: p, size: tile)];
    final mid = (cards.length - 1) / 2;
    // Paint outermost first so the centre card sits on top of the deck.
    final order = List<int>.generate(cards.length, (i) => i)
      ..sort((a, b) => (b - mid).abs().compareTo((a - mid).abs()));

    final page = MediaQuery.disableAnimationsOf(context)
        ? null
        : PageScroll.maybeOf(context);
    final viewport = MediaQuery.sizeOf(context).height;
    final curve = context.motion.curveEntrance;

    return SizedBox(
      height: height,
      child: AnimatedBuilder(
        animation: Listenable.merge([_intro, ?page]),
        builder: (context, _) {
          final intro = curve.transform(_intro.value);
          final scrolled = page != null && page.hasClients
              ? (page.offset / (viewport * 0.9)).clamp(0.0, 1.0)
              : 0.0;
          final spread =
              (_introSpreadDeg * intro + _scrollSpreadDeg * scrolled) *
              math.pi /
              180;
          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              for (final i in order)
                Transform.translate(
                  // Rise in with the deal; drift up as the page scrolls.
                  offset: Offset(
                    0,
                    tile * 0.35 * (1 - intro) - tile * 0.5 * scrolled,
                  ),
                  child: Transform.rotate(
                    angle: (i - mid) * spread,
                    origin: Offset(0, tile * _pivot),
                    child: cards[i],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FanCard extends StatelessWidget {
  const _FanCard({required this.project, required this.size});

  final AppProject project;
  final double size;

  @override
  Widget build(BuildContext context) {
    final pad = context.spacing.sm.r;
    return RepaintBoundary(
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(pad),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(context.radii.card.r * 2),
          border: Border.all(color: context.colors.outline),
          boxShadow: [
            BoxShadow(
              color: context.colors.shadow.withValues(alpha: 0.22),
              blurRadius: 28.r,
              offset: Offset(0, 12.r),
            ),
          ],
        ),
        child: Semantics(
          label: project.name,
          child: AppIconTile(project: project, size: (size - pad * 2) / 1.r),
        ),
      ),
    );
  }
}
