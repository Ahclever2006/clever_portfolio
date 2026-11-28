import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Named text styles — the type scale from plan.md §3.2.
///
/// This file is the typography source (exempt from the design-token gate). Sizes
/// use `.sp` (flutter_screenutil) for responsive scaling.
///
/// Fonts: Space Grotesk (display) · Instrument Serif *italic* (editorial
/// accent — the serif half of the serif/sans title mix) · Inter (body) ·
/// JetBrains Mono (engineer signal). All four are **bundled** under `assets/fonts/` and declared in
/// `pubspec.yaml` — they are no longer fetched from gstatic at runtime, which
/// removed ~500 KB from the post-boot path and the font-swap reflow with it.
///
/// **Arabic:** seven `apps.json` descriptions are Arabic and render even in the
/// `en` locale (see `screenshot_viewer.dart`'s RTL detector), but only inside
/// the screenshot-viewer modal — never on the landing page. Rather than ship an
/// Arabic face every visitor pays for, those glyphs resolve through the engine's
/// own Noto fallback, on demand. To give Arabic an intentional typeface (or when
/// re-enabling the `ar` locale — see `bootstrap.dart` → `startLocale`), add a
/// Cairo `.ttf` to `assets/fonts/`, declare it in `pubspec.yaml`, and pass
/// `fontFamilyFallback: const ['Cairo']` on the styles below.
abstract final class AppTypography {
  const AppTypography._();

  /// Display family — Space Grotesk (w600 is the only bundled weight).
  static const String _display = 'SpaceGrotesk';

  /// Body family — Inter (w400 + w500 bundled).
  static const String _body = 'Inter';

  /// Engineer-signal family — JetBrains Mono (w400 + w500 bundled).
  static const String _mono = 'JetBrainsMono';

  /// Editorial accent family — Instrument Serif (italic only bundled).
  static const String _serif = 'InstrumentSerif';

  /// Optical size match: the serif's cap height sits ~12% below Space
  /// Grotesk's, so accent words are scaled up to read as the same size.
  static const double _serifScale = 1.12;

  /// CSS `clamp()` equivalent: interpolates [min]→[max] as the viewport grows
  /// from 360 → 1280 px wide, flat outside that range.
  static double _fluid(double width, double min, double max) {
    final t = ((width - 360) / (1280 - 360)).clamp(0.0, 1.0);
    return min + (max - min) * t;
  }

  /// Hero name size for a viewport [width].
  static double heroNameSize(double width) => _fluid(width, 64, 172);

  /// Section title size for a viewport [width].
  static double sectionTitleSize(double width) => _fluid(width, 38, 76);

  /// About statement size for a viewport [width].
  static double statementSize(double width) => _fluid(width, 24, 40);

  /// Large list-row heading (Experience company names) for a viewport [width].
  static double rowTitleSize(double width) => _fluid(width, 24, 46);

  /// Closing-panel headline size for a viewport [width].
  static double closingTitleSize(double width) => _fluid(width, 44, 120);

  /// Skills marquee size for a viewport [width].
  static double marqueeSize(double width) => _fluid(width, 56, 132);

  /// The serif-italic accent twin of [base] (same colour, optically matched
  /// size) — used for `*accent*` words in display titles and the hero name.
  static TextStyle accentOf(TextStyle base) => base.copyWith(
    fontFamily: _serif,
    fontStyle: FontStyle.italic,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    fontSize: base.fontSize == null ? null : base.fontSize! * _serifScale,
  );

  /// Hero headline. Base desktop size; the hero applies a fluid clamp(48→88).
  static TextStyle get displayHero => TextStyle(
    fontFamily: _display,
    fontSize: 64.sp,
    fontWeight: FontWeight.w600,
    height: 0.98,
    letterSpacing: -2,
  );

  /// Section titles. Base size; `DisplayTitle` applies [sectionTitleSize].
  static TextStyle get displaySection => TextStyle(
    fontFamily: _display,
    fontSize: 44.sp,
    fontWeight: FontWeight.w600,
    height: 1.04,
    letterSpacing: -1.2,
  );

  /// Large scroll-lit statement paragraph (About).
  static TextStyle get statement => TextStyle(
    fontFamily: _display,
    fontSize: 34.sp,
    fontWeight: FontWeight.w600,
    height: 1.22,
    letterSpacing: -0.6,
  );

  /// Oversized marquee band text (Skills). Fluid size applied at call site.
  static TextStyle get marquee => const TextStyle(
    fontFamily: _display,
    fontWeight: FontWeight.w600,
    height: 1.05,
    letterSpacing: -2,
  );

  static TextStyle get title => TextStyle(
    fontFamily: _display,
    fontSize: 22.sp,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: -0.2,
  );

  static TextStyle get eyebrowMono => TextStyle(
    fontFamily: _mono,
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    height: 1.3,
    letterSpacing: 0.5,
  );

  static TextStyle get body => TextStyle(
    fontFamily: _body,
    fontSize: 17.sp,
    fontWeight: FontWeight.w400,
    height: 1.65,
  );

  static TextStyle get bodySmall => TextStyle(
    fontFamily: _body,
    fontSize: 15.sp,
    fontWeight: FontWeight.w400,
    height: 1.55,
  );

  static TextStyle get label => TextStyle(
    fontFamily: _body,
    fontSize: 13.sp,
    fontWeight: FontWeight.w500,
    height: 1.3,
    letterSpacing: 0.3,
  );

  static TextStyle get folioMono => TextStyle(
    fontFamily: _mono,
    fontSize: 12.sp,
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: 0.5,
  );

  static TextStyle get captionMono => TextStyle(
    fontFamily: _mono,
    fontSize: 12.sp,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );
}
