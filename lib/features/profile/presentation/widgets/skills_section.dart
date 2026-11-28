import 'package:clever_portfolio/core/constants/app_strings.dart';
import 'package:clever_portfolio/core/theme/app_typography.dart';
import 'package:clever_portfolio/core/theme/theme_extensions.dart';
import 'package:clever_portfolio/core/widgets/app_skill_chip.dart';
import 'package:clever_portfolio/core/widgets/display_title.dart';
import 'package:clever_portfolio/core/widgets/section_scaffold.dart';
import 'package:clever_portfolio/core/widgets/sparkle.dart';
import 'package:clever_portfolio/core/widgets/velocity_marquee.dart';
import 'package:clever_portfolio/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:clever_portfolio/features/profile/presentation/cubit/profile_state.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Skills section (folio 04): labelled skill groups, each a mono group label
/// over a wrap of glass skill chips (plan.md §4), closed by a full-bleed
/// two-row marquee of the core stack that reacts to scroll velocity.
class SkillsSection extends StatelessWidget {
  /// Creates a [SkillsSection].
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionScaffold(
          folio: '04',
          eyebrow: AppStrings.skillsEyebrow.tr(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DisplayTitle(AppStrings.skillsTitle.tr()),
              SizedBox(height: context.spacing.lg.h),
              const _SkillsBody(),
            ],
          ),
        ),
        const _SkillsMarquee(),
      ],
    );
  }
}

/// Two counter-drifting bands: the first skill group in the filled grotesk,
/// the second in an outlined serif italic. Content comes from `profile.json`.
class _SkillsMarquee extends StatelessWidget {
  const _SkillsMarquee();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProfileCubit>().state;
    if (state is! ProfileLoaded || state.profile.skillGroups.length < 2) {
      return const SizedBox.shrink();
    }
    final groups = state.profile.skillGroups;
    final size = AppTypography.marqueeSize(MediaQuery.sizeOf(context).width);
    final ink = context.colors.onSurface;

    final filled = AppTypography.marquee.copyWith(fontSize: size, color: ink);
    final outlined =
        AppTypography.accentOf(
          AppTypography.marquee.copyWith(fontSize: size * 0.9),
        ).copyWith(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = ink.withValues(alpha: 0.85),
        );

    return ExcludeSemantics(
      // Decorative echo of the chips above — screen readers get the chips.
      child: Padding(
        padding: EdgeInsetsDirectional.only(bottom: context.spacing.xl.h),
        child: Column(
          children: [
            VelocityMarquee(
              child: _MarqueeUnit(
                items: [for (final s in groups[0].skills) s.toUpperCase()],
                style: filled,
                gap: size * 0.32,
              ),
            ),
            VelocityMarquee(
              speed: 0.8,
              reverse: true,
              child: _MarqueeUnit(
                items: groups[1].skills,
                style: outlined,
                gap: size * 0.32,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One repeat unit: `item ✦ item ✦ … ✦` (ends on a separator so tiles join).
class _MarqueeUnit extends StatelessWidget {
  const _MarqueeUnit({
    required this.items,
    required this.style,
    required this.gap,
  });

  final List<String> items;
  final TextStyle style;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final spark = Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: gap / 2),
      child: Sparkle(size: gap * 0.7, color: context.colors.primary),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in items) ...[Text(item, style: style), spark],
      ],
    );
  }
}

/// Reads [ProfileCubit] and renders the skill groups.
class _SkillsBody extends StatelessWidget {
  const _SkillsBody();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProfileCubit>().state;
    if (state is! ProfileLoaded) return const SizedBox.shrink();
    final groups = state.profile.skillGroups;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < groups.length; i++) ...[
          if (i > 0) SizedBox(height: context.spacing.lg.h),
          Text(
            groups[i].label,
            style: AppTypography.eyebrowMono.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: context.spacing.sm.h),
          Wrap(
            spacing: context.spacing.sm.w,
            runSpacing: context.spacing.sm.h,
            children: [
              for (final skill in groups[i].skills) AppSkillChip(label: skill),
            ],
          ),
        ],
      ],
    );
  }
}
