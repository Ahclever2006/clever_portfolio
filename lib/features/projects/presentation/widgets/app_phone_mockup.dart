import 'package:clever_portfolio/core/theme/theme_extensions.dart';
import 'package:clever_portfolio/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:clever_portfolio/features/projects/presentation/cubit/projects_state.dart';
import 'package:clever_portfolio/features/projects/presentation/widgets/app_icon_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A stylised phone whose home screen is a grid of the real shipped app icons
/// (from `apps.json`) — the closing CTA's "your app goes here" visual.
///
/// Colours come from the ambient theme, so inside an inverted panel the frame
/// flips with it (bone phone on ink / ink phone on paper). Pure layout; the
/// caller animates it.
class AppPhoneMockup extends StatelessWidget {
  /// Creates an [AppPhoneMockup] [width] logical px wide.
  const AppPhoneMockup({required this.width, super.key});

  /// Phone body width; height follows a modern ~9:19.5 aspect.
  final double width;

  /// Body height as a multiple of [width].
  static const double aspect = 2.05;

  static const int _columns = 4;
  static const int _rows = 5;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProjectsCubit>().state;
    final icons = state is ProjectsLoaded
        ? state.all
              .where((p) => p.iconAsset != null)
              .take(_columns * _rows)
              .toList()
        : const <Never>[];

    final bezel = width * 0.045;
    final frame = context.colors.onSurface;
    final screenRadius = width * 0.14;
    final gap = width * 0.05;
    final screenWidth = width - bezel * 2;
    final tile = (screenWidth - gap * (_columns + 1)) / _columns;

    return RepaintBoundary(
      child: Container(
        width: width,
        height: width * aspect,
        padding: EdgeInsets.all(bezel),
        decoration: BoxDecoration(
          color: frame,
          borderRadius: BorderRadius.circular(screenRadius + bezel),
          boxShadow: [
            BoxShadow(
              color: context.colors.shadow.withValues(alpha: 0.35),
              blurRadius: width * 0.18,
              offset: Offset(0, width * 0.06),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(screenRadius),
          child: ColoredBox(
            color: context.colors.primary,
            child: Column(
              children: [
                SizedBox(height: gap * 0.8),
                // Dynamic-island pill.
                Container(
                  width: width * 0.3,
                  height: width * 0.085,
                  decoration: BoxDecoration(
                    color: frame,
                    borderRadius: BorderRadius.circular(width),
                  ),
                ),
                SizedBox(height: gap * 1.4),
                Padding(
                  padding: EdgeInsetsDirectional.symmetric(horizontal: gap),
                  child: Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final p in icons)
                        SizedBox.square(
                          dimension: tile,
                          // AppIconTile scales its size by `.r`; feed the
                          // pre-scale value so the tile is exactly [tile].
                          child: AppIconTile(project: p, size: tile / 1.r),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
