import 'package:clever_portfolio/core/constants/app_strings.dart';
import 'package:clever_portfolio/core/responsive/responsive.dart';
import 'package:clever_portfolio/core/theme/app_typography.dart';
import 'package:clever_portfolio/core/theme/theme_extensions.dart';
import 'package:clever_portfolio/core/utils/app_launcher.dart';
import 'package:clever_portfolio/core/widgets/app_text_link.dart';
import 'package:clever_portfolio/core/widgets/reveal_on_scroll.dart';
import 'package:clever_portfolio/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:clever_portfolio/features/profile/presentation/cubit/profile_state.dart';
import 'package:clever_portfolio/shared/navigation/section_id.dart';
import 'package:clever_portfolio/shared/navigation/widgets/closing_panel.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Folio 10 — the closing band: a full-bleed primary-colour band framing the
/// [ClosingPanel], then three link columns (sections · elsewhere · contact)
/// and the colophon row.
class FooterSection extends StatelessWidget {
  /// Creates a [FooterSection].
  const FooterSection({
    required this.onNavTap,
    required this.onBackToTop,
    super.key,
  });

  /// Scrolls to a page section.
  final ValueChanged<SectionId> onNavTap;

  /// Scrolls back to the top.
  final VoidCallback onBackToTop;

  @override
  Widget build(BuildContext context) {
    final frame = context.responsive(
      mobile: context.spacing.md,
      desktop: context.spacing.xl,
    );
    final hPad = context.responsive(
      mobile: context.spacing.gutterMobile,
      desktop: context.spacing.gutterDesktop,
    );
    final ink = context.colors.onPrimary;

    return ColoredBox(
      color: context.colors.primary,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          top: frame.h,
          start: frame.w,
          end: frame.w,
        ),
        child: Column(
          children: [
            const ClosingPanel(),
            Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: (hPad - frame).clamp(0.0, hPad).w,
                vertical: context.spacing.xxl.h,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: context.spacing.maxContentWidth,
                  ),
                  child: RevealOnScroll(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Columns(onNavTap: onNavTap),
                        SizedBox(height: context.spacing.xxl.h),
                        Container(
                          height: 1,
                          color: ink.withValues(alpha: 0.25),
                        ),
                        SizedBox(height: context.spacing.md.h),
                        _Colophon(onBackToTop: onBackToTop),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Columns extends StatelessWidget {
  const _Columns({required this.onNavTap});

  final ValueChanged<SectionId> onNavTap;

  static const Map<SectionId, String> _sections = {
    SectionId.about: AppStrings.navAbout,
    SectionId.skills: AppStrings.navSkills,
    SectionId.work: AppStrings.navWork,
    SectionId.featured: AppStrings.navFeatured,
    SectionId.experience: AppStrings.navExperience,
    SectionId.contact: AppStrings.navContact,
  };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProfileCubit>().state;
    final profile = state is ProfileLoaded ? state.profile : null;
    final link = context.text.titleMedium?.copyWith(
      color: context.colors.onPrimary,
    );

    final columns = [
      _Column(
        title: AppStrings.footerSections.tr(),
        children: [
          for (final e in _sections.entries)
            AppTextLink(
              label: e.value.tr(),
              style: link,
              onTap: () => onNavTap(e.key),
            ),
        ],
      ),
      _Column(
        title: AppStrings.footerElsewhere.tr(),
        children: [
          if (profile != null) ...[
            for (final social in profile.socials)
              AppTextLink(
                label: social.label,
                style: link,
                onTap: () => AppLauncher.open(social.url),
              ),
            AppTextLink(
              label: AppStrings.contactWhatsapp.tr(),
              style: link,
              onTap: () => AppLauncher.whatsApp(profile.phone),
            ),
          ],
        ],
      ),
      _Column(
        title: AppStrings.footerContact.tr(),
        children: [
          if (profile != null) ...[
            AppTextLink(
              label: profile.email,
              style: link,
              onTap: () => AppLauncher.email(profile.email),
            ),
            AppTextLink(
              label: profile.phone,
              style: link,
              onTap: () => AppLauncher.open('tel:${profile.phone}'),
            ),
            Text(
              profile.location,
              style: link?.copyWith(
                color: context.colors.onPrimary.withValues(alpha: 0.72),
              ),
            ),
          ],
        ],
      ),
    ];

    if (context.isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < columns.length; i++) ...[
            if (i > 0) SizedBox(height: context.spacing.xl.h),
            columns[i],
          ],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final c in columns) Expanded(child: c)],
    );
  }
}

class _Column extends StatelessWidget {
  const _Column({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: AppTypography.captionMono.copyWith(
            color: context.colors.onPrimary.withValues(alpha: 0.72),
            letterSpacing: 1.2,
          ),
        ),
        SizedBox(height: context.spacing.md.h),
        for (final child in children)
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: context.spacing.sm.h),
            child: child,
          ),
      ],
    );
  }
}

class _Colophon extends StatelessWidget {
  const _Colophon({required this.onBackToTop});

  final VoidCallback onBackToTop;

  @override
  Widget build(BuildContext context) {
    final year = DateTime.now().year.toString();
    final quiet = AppTypography.captionMono.copyWith(
      color: context.colors.onPrimary.withValues(alpha: 0.72),
    );
    final linkStyle = AppTypography.captionMono.copyWith(
      color: context.colors.onPrimary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Full width so spaceBetween can push "back to top" to the far edge.
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: context.spacing.lg.w,
            runSpacing: context.spacing.sm.h,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: context.spacing.md.w,
                runSpacing: context.spacing.xs.h,
                children: [
                  Text(
                    AppStrings.footerRights.tr(namedArgs: {'year': year}),
                    style: linkStyle,
                  ),
                  AppTextLink(
                    label: AppStrings.footerPrivacy.tr(),
                    style: linkStyle,
                    onTap: () => AppLauncher.open('privacy.html'),
                  ),
                  Text(AppStrings.footerBuiltWith.tr(), style: quiet),
                ],
              ),
              AppTextLink(
                label: '${AppStrings.footerBackToTop.tr()} ↑', // no-tr: arrow
                style: linkStyle,
                onTap: onBackToTop,
              ),
            ],
          ),
        ),
        SizedBox(height: context.spacing.sm.h),
        Text(AppStrings.footerAnalytics.tr(), style: quiet),
      ],
    );
  }
}
