import 'package:clever_portfolio/core/analytics/analytics.dart';
import 'package:clever_portfolio/core/constants/app_assets.dart';
import 'package:clever_portfolio/core/constants/app_strings.dart';
import 'package:clever_portfolio/core/responsive/responsive.dart';
import 'package:clever_portfolio/core/theme/app_typography.dart';
import 'package:clever_portfolio/core/theme/theme_extensions.dart';
import 'package:clever_portfolio/core/utils/app_launcher.dart';
import 'package:clever_portfolio/core/widgets/app_button.dart';
import 'package:clever_portfolio/core/widgets/magnetic.dart';
import 'package:clever_portfolio/core/widgets/marked_text.dart';
import 'package:clever_portfolio/core/widgets/ping_dot.dart';
import 'package:clever_portfolio/core/widgets/reveal_on_scroll.dart';
import 'package:clever_portfolio/core/widgets/scroll_away.dart';
import 'package:clever_portfolio/core/widgets/scroll_cue.dart';
import 'package:clever_portfolio/core/widgets/terminal_status_strip.dart';
import 'package:clever_portfolio/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:clever_portfolio/features/profile/presentation/cubit/profile_state.dart';
import 'package:clever_portfolio/features/projects/presentation/cubit/published_app_count.dart';
import 'package:clever_portfolio/features/projects/presentation/widgets/hero_app_fan.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Folio 01 — full-viewport editorial hero: the name set huge in a serif/sans
/// pair that rises out of line masks once the boot curtain lifts, a marker-lit
/// tagline, magnetic CTAs, and a fan of real app icons. The copy drifts up and
/// fades as the page scrolls away.
class HeroSection extends StatelessWidget {
  /// Creates a [HeroSection]; [onViewWork] scrolls to the Index.
  const HeroSection({required this.onViewWork, super.key});

  /// Tapped by the primary "View Work" CTA.
  final VoidCallback onViewWork;

  @override
  Widget build(BuildContext context) {
    final hPad = context.responsive(
      mobile: context.spacing.gutterMobile,
      desktop: context.spacing.gutterDesktop,
    );
    final copy = ScrollAway(child: _HeroCopy(onViewWork: onViewWork));
    final fan = HeroAppFan(tile: context.responsive(mobile: 76, desktop: 124));

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: context.responsive(mobile: 0.0, desktop: 0.9.sh),
      ),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: hPad.w,
              vertical: context.spacing.xl.h,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: context.spacing.maxContentWidth,
                ),
                child: context.isDesktop
                    ? Row(
                        children: [
                          Expanded(flex: 7, child: copy),
                          Expanded(flex: 5, child: fan),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          copy,
                          SizedBox(height: context.spacing.xxl.h),
                          Center(child: fan),
                          SizedBox(height: context.spacing.xl.h),
                        ],
                      ),
              ),
            ),
          ),
          if (context.isDesktop)
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: context.spacing.lg.h,
              child: const Center(child: ScrollCue()),
            ),
        ],
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.onViewWork});

  final VoidCallback onViewWork;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProfileCubit>().state;
    final name = state is ProfileLoaded ? state.profile.name : 'Ahmed Maher';
    // Live catalog size; the pre-load frame is hidden by the reveal.
    final appCount = context.watchPublishedAppCount()?.toString() ?? '…';

    // Everything waits for the HTML boot curtain to lift, then staggers in.
    final motion = context.motion;
    Duration at(int step) => motion.heroIntroDelay + motion.stagger * step;

    // "Ahmed" in the serif italic, "MAHER" in the grotesk — first word vs rest.
    final space = name.indexOf(' ');
    final first = space < 0 ? name : name.substring(0, space);
    final rest = space < 0 ? '' : name.substring(space + 1).toUpperCase();

    final nameSize = AppTypography.heroNameSize(
      MediaQuery.sizeOf(context).width,
    );
    final sans = context.text.displayLarge!.copyWith(fontSize: nameSize);
    final serif = AppTypography.accentOf(sans)
        .copyWith(color: context.colors.primary, height: 0.9);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RevealOnScroll(
          delay: at(0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PingDot(),
              SizedBox(width: context.spacing.sm.w),
              Flexible(
                child: Text(
                  AppStrings.heroEyebrow.tr(),
                  style: AppTypography.eyebrowMono.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: context.spacing.lg.h),

        // Name — two masked lines, the second indented on wide screens.
        Semantics(
          header: true,
          label: name,
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RevealOnScroll.mask(
                  delay: at(1),
                  child: _FitLine(first, style: serif),
                ),
                if (rest.isNotEmpty)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: context.responsive(
                        mobile: 0.0,
                        tablet: nameSize * 0.45,
                        desktop: nameSize * 0.55,
                      ),
                    ),
                    child: RevealOnScroll.mask(
                      delay: at(2),
                      child: _FitLine(rest, style: sans),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: context.spacing.xl.h),

        RevealOnScroll(
          delay: at(4),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 560.w),
            child: MarkedText(
              AppStrings.heroTagline.tr(namedArgs: {appCountArg: appCount}),
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
        SizedBox(height: context.spacing.xl.h),

        RevealOnScroll(
          delay: at(5),
          child: Wrap(
            spacing: context.spacing.md.w,
            runSpacing: context.spacing.sm.h,
            children: [
              Magnetic(
                child: AppButton(
                  label: AppStrings.heroViewWork.tr(),
                  onPressed: onViewWork,
                ),
              ),
              Magnetic(
                child: AppButton.ghost(
                  label: AppStrings.heroDownloadResume.tr(),
                  icon: Icons.download_outlined,
                  onPressed: () {
                    Analytics.cvDownload('hero');
                    AppLauncher.open(AppAssets.cvDownloadUrl);
                  },
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: context.spacing.xl.h),

        // The "build complete" signal, last to land.
        RevealOnScroll(
          delay: at(6),
          child: TerminalStatusStrip(
            text:
                'apps_shipped: $appCount | platforms: ios + android | status: live', // no-tr
          ),
        ),
      ],
    );
  }
}

/// One line of the hero name: never wraps — scales down to fit its column
/// instead (a 172px "MAHER" must not break into "MAHE / R").
class _FitLine extends StatelessWidget {
  const _FitLine(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(text, style: style, maxLines: 1, softWrap: false),
    );
  }
}
