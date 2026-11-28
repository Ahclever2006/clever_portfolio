import 'package:flutter/material.dart';

/// Durations + curves for the motion language (plan.md §3.5). No inline literals
/// in widgets — read via `context.motion`.
///
/// One curve family does almost all the work: **expo-out** — a fast start
/// that settles slowly. Using a single curve everywhere is what makes separate
/// animations (fade-ups, masked titles, counters, scroll) feel like one system
/// instead of a pile of effects.
@immutable
class MotionTokens extends ThemeExtension<MotionTokens> {
  const MotionTokens({
    this.entrance = const Duration(milliseconds: 1000),
    this.reveal = const Duration(milliseconds: 1100),
    this.hover = const Duration(milliseconds: 220),
    this.button = const Duration(milliseconds: 120),
    this.link = const Duration(milliseconds: 200),
    this.hairline = const Duration(milliseconds: 900),
    this.counter = const Duration(milliseconds: 2000),
    this.themeFade = const Duration(milliseconds: 300),
    this.stagger = const Duration(milliseconds: 90),
    this.scroll = const Duration(milliseconds: 1100),
    this.heroIntroDelay = const Duration(milliseconds: 750),
    this.revealOffset = 40,
    this.wheelLerp = 0.11,
    this.cursorLerp = 0.18,
    this.curveEntrance = Curves.easeOutExpo,
    this.curveReveal = Curves.easeOutExpo,
    this.curveHover = const Cubic(0.22, 1, 0.36, 1),
    this.curveCounter = Curves.easeOutCubic,
    this.curveScroll = Curves.easeInOutQuart,
  });

  /// Fade-up entrance of a revealed block.
  final Duration entrance;

  /// Masked line reveal (text slides up out of a clip).
  final Duration reveal;
  final Duration hover;
  final Duration button;
  final Duration link;
  final Duration hairline;
  final Duration counter;
  final Duration themeFade;

  /// Delay between consecutive items of a staggered group.
  final Duration stagger;

  /// Programmatic page scroll (nav taps, back-to-top).
  final Duration scroll;

  /// Hero intro hold — lets the HTML boot curtain (web/index.html) lift first.
  final Duration heroIntroDelay;

  /// Fade-up travel distance in logical px.
  final double revealOffset;

  /// Per-frame lerp factor of the smoothed mouse-wheel scroll (0–1; lower =
  /// silkier but laggier).
  final double wheelLerp;

  /// Per-frame lerp factor of the trailing cursor ring.
  final double cursorLerp;

  final Curve curveEntrance;
  final Curve curveReveal;
  final Curve curveHover;
  final Curve curveCounter;
  final Curve curveScroll;

  @override
  MotionTokens copyWith({
    Duration? entrance,
    Duration? reveal,
    Duration? hover,
    Duration? button,
    Duration? link,
    Duration? hairline,
    Duration? counter,
    Duration? themeFade,
    Duration? stagger,
    Duration? scroll,
    Duration? heroIntroDelay,
    double? revealOffset,
    double? wheelLerp,
    double? cursorLerp,
    Curve? curveEntrance,
    Curve? curveReveal,
    Curve? curveHover,
    Curve? curveCounter,
    Curve? curveScroll,
  }) {
    return MotionTokens(
      entrance: entrance ?? this.entrance,
      reveal: reveal ?? this.reveal,
      hover: hover ?? this.hover,
      button: button ?? this.button,
      link: link ?? this.link,
      hairline: hairline ?? this.hairline,
      counter: counter ?? this.counter,
      themeFade: themeFade ?? this.themeFade,
      stagger: stagger ?? this.stagger,
      scroll: scroll ?? this.scroll,
      heroIntroDelay: heroIntroDelay ?? this.heroIntroDelay,
      revealOffset: revealOffset ?? this.revealOffset,
      wheelLerp: wheelLerp ?? this.wheelLerp,
      cursorLerp: cursorLerp ?? this.cursorLerp,
      curveEntrance: curveEntrance ?? this.curveEntrance,
      curveReveal: curveReveal ?? this.curveReveal,
      curveHover: curveHover ?? this.curveHover,
      curveCounter: curveCounter ?? this.curveCounter,
      curveScroll: curveScroll ?? this.curveScroll,
    );
  }

  // Durations/curves don't meaningfully interpolate between themes; snap.
  @override
  MotionTokens lerp(ThemeExtension<MotionTokens>? other, double t) => this;
}
