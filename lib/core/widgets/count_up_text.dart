import 'package:clever_portfolio/core/theme/theme_extensions.dart';
import 'package:flutter/material.dart';

/// Animates a numeric metric from 0 → its value (e.g. "44", "5+"), preserving a
/// non-numeric suffix. Honors reduced-motion (shows the final value).
class CountUpText extends StatelessWidget {
  /// Creates a [CountUpText] for [value] in [style].
  const CountUpText({
    required this.value,
    this.style,
    this.suffixStyle,
    super.key,
  });

  /// The metric string (leading digits are animated; the rest is a suffix).
  final String value;

  /// Text style.
  final TextStyle? style;

  /// Optional override for the non-numeric suffix (e.g. an accent "+").
  final TextStyle? suffixStyle;

  Widget _text(String number, String suffix) => suffixStyle == null
      ? Text('$number$suffix', style: style) // no-tr: a metric value
      : Text.rich(
          TextSpan(
            text: number,
            children: [TextSpan(text: suffix, style: suffixStyle)],
          ),
          style: style,
        );

  @override
  Widget build(BuildContext context) {
    final match = RegExp(r'^(\d+)(.*)$').firstMatch(value.trim());
    if (match == null) return _text(value, '');

    final target = int.parse(match.group(1)!);
    final suffix = match.group(2) ?? '';

    if (MediaQuery.disableAnimationsOf(context)) {
      return _text('$target', suffix);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: target.toDouble()),
      duration: context.motion.counter,
      curve: context.motion.curveCounter,
      builder: (context, v, _) => _text('${v.round()}', suffix),
    );
  }
}
