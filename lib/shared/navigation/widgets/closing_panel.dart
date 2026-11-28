import 'package:clever_portfolio/core/analytics/analytics.dart';
import 'package:clever_portfolio/core/constants/app_assets.dart';
import 'package:clever_portfolio/core/constants/app_icons.dart';
import 'package:clever_portfolio/core/constants/app_strings.dart';
import 'package:clever_portfolio/core/responsive/responsive.dart';
import 'package:clever_portfolio/core/theme/app_theme.dart';
import 'package:clever_portfolio/core/theme/app_typography.dart';
import 'package:clever_portfolio/core/theme/theme_extensions.dart';
import 'package:clever_portfolio/core/utils/app_launcher.dart';
import 'package:clever_portfolio/core/widgets/app_button.dart';
import 'package:clever_portfolio/core/widgets/contour_background.dart';
import 'package:clever_portfolio/core/widgets/display_title.dart';
import 'package:clever_portfolio/core/widgets/magnetic.dart';
import 'package:clever_portfolio/core/widgets/ping_dot.dart';
import 'package:clever_portfolio/core/widgets/scroll_progress_builder.dart';
import 'package:clever_portfolio/features/profile/domain/entities/profile.dart';
import 'package:clever_portfolio/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:clever_portfolio/features/profile/presentation/cubit/profile_state.dart';
import 'package:clever_portfolio/features/projects/presentation/cubit/published_app_count.dart';
import 'package:clever_portfolio/features/projects/presentation/widgets/app_phone_mockup.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The closing call-to-action: a large panel in the **inverse** theme (ink on
/// the light site, paper on the dark one) with contour lines, a huge headline
/// naming the *next* app number ("App #45 could be yours."), the email as a
/// big magnetic pill, and a phone of real app icons that rises out of the
/// panel's bottom edge as it scrolls into view.
class ClosingPanel extends StatelessWidget {
  /// Creates a [ClosingPanel].
  const ClosingPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.radii.card.r * 2.5);
    // Every descendant (buttons, text, contours, phone) flips at once.
    return ClipRRect(
      borderRadius: radius,
      child: Theme(
        data: AppTheme.inverseOf(Theme.of(context).brightness),
        child: const _PanelBody(),
      ),
    );
  }
}

class _PanelBody extends StatelessWidget {
  const _PanelBody();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProfileCubit>().state;
    final profile = state is ProfileLoaded ? state.profile : null;
    final count = context.watchPublishedAppCount();
    final next = count == null ? '…' : '${count + 1}';
    final width = MediaQuery.sizeOf(context).width;

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Stack(
        children: [
          const Positioned.fill(
            child: RepaintBoundary(
              child: IgnorePointer(child: ContourBackground(seed: 23)),
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              top: context.responsive(mobile: 56.0, desktop: 112.0).h,
              start: context.spacing.lg.w,
              end: context.spacing.lg.w,
            ),
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const PingDot(),
                    SizedBox(width: context.spacing.xs.w),
                    Flexible(
                      child: Text(
                        AppStrings.closingEyebrow.tr(),
                        style: AppTypography.eyebrowMono.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: context.spacing.lg.h),
                DisplayTitle(
                  AppStrings.closingTitle.tr(namedArgs: {nextAppArg: next}),
                  textAlign: TextAlign.center,
                  fontSize: AppTypography.closingTitleSize(width),
                ),
                SizedBox(height: context.spacing.xl.h),
                if (profile != null) ...[
                  Magnetic(child: _EmailPill(email: profile.email)),
                  SizedBox(height: context.spacing.lg.h),
                  _SecondaryActions(profile: profile),
                ],
                SizedBox(height: context.spacing.xxl.h),
                const _RisingPhone(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The email as a big highlighter-coloured pill — the panel's one primary act.
class _EmailPill extends StatelessWidget {
  const _EmailPill({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final size = AppTypography.statementSize(MediaQuery.sizeOf(context).width);
    return Material(
      color: context.brand.marker,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => AppLauncher.email(email),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: context.spacing.xl.w,
            vertical: context.spacing.md.h,
          ),
          child: Text(
            email,
            style: context.text.titleLarge?.copyWith(
              fontSize: size * 0.7,
              color: context.brand.onMarker,
            ),
          ),
        ),
      ),
    );
  }
}

class _SecondaryActions extends StatelessWidget {
  const _SecondaryActions({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: context.spacing.md.w,
      runSpacing: context.spacing.sm.h,
      children: [
        AppButton.ghost(
          label: AppStrings.contactWhatsapp.tr(),
          icon: AppIcons.whatsapp,
          onPressed: () => AppLauncher.whatsApp(profile.phone),
        ),
        AppButton.ghost(
          label: AppStrings.contactDownloadCv.tr(),
          icon: Icons.download_outlined,
          onPressed: () {
            Analytics.cvDownload('closing');
            AppLauncher.open(AppAssets.cvDownloadUrl);
          },
        ),
      ],
    );
  }
}

/// The phone sits in a window cut by the panel's bottom edge and rises into
/// it, scrubbed to scroll, as the panel arrives.
class _RisingPhone extends StatelessWidget {
  const _RisingPhone();

  /// Fraction of the phone's height the window shows once fully risen.
  static const double _reveal = 0.52;

  @override
  Widget build(BuildContext context) {
    final width = context.responsive(mobile: 190.0, desktop: 280.0).r;
    final height = width * AppPhoneMockup.aspect;
    final window = height * _reveal;
    return ScrollProgressBuilder(
      child: AppPhoneMockup(width: width),
      builder: (context, t, phone) {
        final rise = Curves.easeOutCubic.transform(t);
        return SizedBox(
          height: window,
          width: width,
          child: OverflowBox(
            alignment: Alignment.topCenter,
            maxHeight: height,
            child: Transform.translate(
              offset: Offset(0, window * 0.85 * (1 - rise)),
              child: phone,
            ),
          ),
        );
      },
    );
  }
}
