import 'package:clever_portfolio/core/constants/app_strings.dart';
import 'package:clever_portfolio/core/responsive/responsive.dart';
import 'package:clever_portfolio/core/theme/app_typography.dart';
import 'package:clever_portfolio/core/theme/theme_extensions.dart';
import 'package:clever_portfolio/core/widgets/display_title.dart';
import 'package:clever_portfolio/core/widgets/marked_text.dart';
import 'package:clever_portfolio/core/widgets/section_scaffold.dart';
import 'package:clever_portfolio/features/profile/domain/entities/profile.dart';
import 'package:clever_portfolio/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:clever_portfolio/features/profile/presentation/cubit/profile_state.dart';
import 'package:clever_portfolio/features/projects/presentation/cubit/published_app_count.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// "About" section (folio 03, plan.md §3.4): the profile summary as a large
/// statement whose words light up as it scrolls through the viewport (its
/// `*marked*` phrases fill in a highlighter), then an accent-bordered
/// pull-quote paired with a mono `career.log` of experience entries — two
/// columns on desktop, stacked on mobile.
class AboutSection extends StatelessWidget {
  /// Creates an [AboutSection].
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionScaffold(
      folio: '03',
      eyebrow: AppStrings.aboutEyebrow.tr(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DisplayTitle(AppStrings.aboutTitle.tr()),
          SizedBox(height: context.spacing.lg.h),
          const _AboutBody(),
        ],
      ),
    );
  }
}

class _AboutBody extends StatelessWidget {
  const _AboutBody();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProfileCubit>().state;
    if (state is! ProfileLoaded) return const SizedBox.shrink();
    final profile = state.profile;
    final appCount = context.watchPublishedAppCount()?.toString() ?? '…';

    final statementSize = AppTypography.statementSize(
      MediaQuery.sizeOf(context).width,
    );
    final statement = ScrollWordReveal(
      profile.summary.withAppCount(appCount),
      style: AppTypography.statement.copyWith(fontSize: statementSize),
    );
    final quote = _PullQuote(appCount: appCount);
    final log = _CareerLog(experience: profile.experience);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        statement,
        SizedBox(height: context.spacing.xxl.h),
        if (context.isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: quote),
              SizedBox(width: context.spacing.xl.w),
              Expanded(child: log),
            ],
          )
        else ...[
          quote,
          SizedBox(height: context.spacing.xl.h),
          log,
        ],
      ],
    );
  }
}

class _PullQuote extends StatelessWidget {
  const _PullQuote({required this.appCount});

  final String appCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.all(context.spacing.md.w),
      decoration: BoxDecoration(
        color: context.brand.accentSoft,
        border: BorderDirectional(
          start: BorderSide(color: context.colors.primary, width: 3.w),
        ),
      ),
      child: Text(
        // no-tr
        '15 years in oilfields. Now $appCount apps in the stores.',
        style: context.text.titleMedium,
      ),
    );
  }
}

class _CareerLog extends StatelessWidget {
  const _CareerLog({required this.experience});

  final List<ExperienceItem> experience;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'career.log', // no-tr
          style: AppTypography.captionMono.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        SizedBox(height: context.spacing.md.h),
        for (final item in experience) ...[
          Text(
            '> ${item.company} — ${item.period}',
            style: AppTypography.captionMono.copyWith(
              color: context.brand.codeText,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: context.spacing.sm.h),
        ],
      ],
    );
  }
}
