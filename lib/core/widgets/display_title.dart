import 'package:clever_portfolio/core/theme/app_typography.dart';
import 'package:clever_portfolio/core/theme/theme_extensions.dart';
import 'package:clever_portfolio/core/utils/markup.dart';
import 'package:clever_portfolio/core/widgets/reveal_on_scroll.dart';
import 'package:flutter/material.dart';

/// Editorial section title: heavy grotesk with `*accent*` words set in the
/// serif italic (in the primary colour), sized fluidly, and revealed with a
/// line-mask as it scrolls in.
///
/// ```dart
/// DisplayTitle(AppStrings.workTitle.tr()) // "The *Index*"
/// ```
///
/// Strings without markup render as plain grotesk — e.g. the `ar` titles,
/// which carry no markers (the serif has no Arabic glyphs).
class DisplayTitle extends StatelessWidget {
  /// Creates a [DisplayTitle] for already-translated [text].
  const DisplayTitle(
    this.text, {
    this.textAlign,
    this.delay = Duration.zero,
    this.fontSize,
    super.key,
  });

  /// Title text, optionally with `*accent*` markup.
  final String text;

  /// Alignment (defaults to start).
  final TextAlign? textAlign;

  /// Reveal delay (for staggering against a sibling).
  final Duration delay;

  /// Size override (defaults to `AppTypography.sectionTitleSize`).
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final size =
        fontSize ??
        AppTypography.sectionTitleSize(MediaQuery.sizeOf(context).width);
    final base = context.text.displayMedium!.copyWith(fontSize: size);
    final accent = AppTypography.accentOf(base)
        .copyWith(color: context.colors.primary);

    return RevealOnScroll.mask(
      delay: delay,
      child: Text.rich(
        TextSpan(
          children: [
            for (final run in parseMarkup(text))
              TextSpan(text: run.text, style: run.emphasis ? accent : null),
          ],
        ),
        style: base,
        textAlign: textAlign,
      ),
    );
  }
}
