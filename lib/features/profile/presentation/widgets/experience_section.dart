import 'package:clever_portfolio/core/constants/app_strings.dart';
import 'package:clever_portfolio/core/responsive/responsive.dart';
import 'package:clever_portfolio/core/theme/app_typography.dart';
import 'package:clever_portfolio/core/theme/theme_extensions.dart';
import 'package:clever_portfolio/core/widgets/display_title.dart';
import 'package:clever_portfolio/core/widgets/ping_dot.dart';
import 'package:clever_portfolio/core/widgets/reveal_on_scroll.dart';
import 'package:clever_portfolio/core/widgets/section_scaffold.dart';
import 'package:clever_portfolio/features/profile/domain/entities/profile.dart';
import 'package:clever_portfolio/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:clever_portfolio/features/profile/presentation/cubit/profile_state.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Experience section (folio 07): an editorial accordion — one hairline row
/// per employer (company set large in caps, role · location, period, and a
/// `+` that turns into `×`). The most recent roles start open so the current
/// work is readable without a click; older roles are one tap away.
class ExperienceSection extends StatelessWidget {
  /// Creates an [ExperienceSection].
  const ExperienceSection({super.key});

  /// How many of the newest roles start expanded.
  static const int _openByDefault = 2;

  @override
  Widget build(BuildContext context) {
    return SectionScaffold(
      folio: '07',
      eyebrow: AppStrings.experienceEyebrow.tr(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DisplayTitle(AppStrings.experienceTitle.tr()),
          SizedBox(height: context.spacing.xl.h),
          const _ExperienceList(),
        ],
      ),
    );
  }
}

class _ExperienceList extends StatelessWidget {
  const _ExperienceList();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProfileCubit>().state;
    if (state is! ProfileLoaded) return const SizedBox.shrink();
    final items = state.profile.experience;
    final stagger = context.motion.stagger;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.colors.outline)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            RevealOnScroll(
              delay: stagger * i,
              child: _RoleRow(
                item: items[i],
                isCurrent: items[i].period.toLowerCase().contains('present'),
                initiallyOpen: i < ExperienceSection._openByDefault,
              ),
            ),
        ],
      ),
    );
  }
}

/// One accordion row: a tappable header and the role's bullets, which
/// expand/collapse with a size + fade transition.
class _RoleRow extends StatefulWidget {
  const _RoleRow({
    required this.item,
    required this.isCurrent,
    required this.initiallyOpen,
  });

  final ExperienceItem item;
  final bool isCurrent;
  final bool initiallyOpen;

  @override
  State<_RoleRow> createState() => _RoleRowState();
}

class _RoleRowState extends State<_RoleRow>
    with SingleTickerProviderStateMixin {
  late bool _open = widget.initiallyOpen;
  bool _hovered = false;

  late final AnimationController _c = AnimationController(
    vsync: this,
    value: _open ? 1 : 0,
    duration: const Duration(milliseconds: 650),
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOutExpo,
    reverseCurve: Curves.easeInOutCubic,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) _c.duration = Duration.zero;
  }

  @override
  void dispose() {
    _curve.dispose();
    _c.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _open = !_open);
    _open ? _c.forward() : _c.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final hot = _hovered || _open;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.outline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            expanded: _open,
            child: InkWell(
              onTap: _toggle,
              onHover: (v) => setState(() => _hovered = v),
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              splashFactory: NoSplash.splashFactory,
              child: AnimatedPadding(
                // Hover nudges the row inward — a quiet "this opens" cue.
                padding: EdgeInsetsDirectional.only(
                  start: _hovered ? context.spacing.md.w : 0,
                  top: context.spacing.lg.h,
                  bottom: context.spacing.lg.h,
                ),
                duration: motion.hover,
                curve: motion.curveHover,
                child: _Header(
                  item: widget.item,
                  isCurrent: widget.isCurrent,
                  open: _open,
                  hot: hot,
                ),
              ),
            ),
          ),
          SizeTransition(
            sizeFactor: _curve,
            alignment: AlignmentDirectional.topStart,
            child: FadeTransition(
              opacity: _curve,
              child: _Bullets(bullets: widget.item.bullets),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.item,
    required this.isCurrent,
    required this.open,
    required this.hot,
  });

  final ExperienceItem item;
  final bool isCurrent;
  final bool open;
  final bool hot;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final size = AppTypography.rowTitleSize(MediaQuery.sizeOf(context).width);
    final company = AnimatedDefaultTextStyle(
      duration: motion.hover,
      curve: motion.curveHover,
      style: context.text.displayMedium!.copyWith(
        fontSize: size,
        height: 1.05,
        letterSpacing: -0.8,
        color: hot ? context.colors.primary : context.colors.onSurface,
      ),
      child: Text(item.company.toUpperCase()),
    );
    final role = Text(
      '${item.role} · ${item.location}', // no-tr: profile content
      style: context.text.bodyMedium?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    );
    final period = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isCurrent) ...[
          const PingDot(),
          SizedBox(width: context.spacing.xs.w),
        ],
        Flexible(
          child: Text(
            item.period,
            style: AppTypography.captionMono.copyWith(
              color: isCurrent
                  ? context.colors.primary
                  : context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
    final icon = AnimatedRotation(
      // + → × : an eighth of a turn.
      turns: open ? 0.125 : 0,
      duration: motion.hover * 2,
      curve: motion.curveHover,
      child: Icon(Icons.add, size: 28.r, color: context.colors.onSurface),
    );

    if (context.isDesktop) {
      return Row(
        children: [
          Expanded(flex: 6, child: company),
          SizedBox(width: context.spacing.lg.w),
          Expanded(flex: 4, child: role),
          SizedBox(width: 200.w, child: period),
          icon,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              company,
              SizedBox(height: context.spacing.xs.h),
              role,
              SizedBox(height: context.spacing.xs.h),
              period,
            ],
          ),
        ),
        SizedBox(width: context.spacing.md.w),
        icon,
      ],
    );
  }
}

/// The role's outcome bullets, indented under the header.
class _Bullets extends StatelessWidget {
  const _Bullets({required this.bullets});

  final List<String> bullets;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: context.isDesktop ? context.spacing.xxl.w : 0,
        bottom: context.spacing.lg.h,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 820.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final bullet in bullets)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  bottom: context.spacing.sm.h,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '—  ', // no-tr
                      style: context.text.bodyLarge?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                    Expanded(
                      child: Text(bullet, style: context.text.bodyLarge),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
