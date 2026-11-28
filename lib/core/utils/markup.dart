import 'package:flutter/foundation.dart';

/// One run of a content string, optionally emphasised.
@immutable
class MarkupRun {
  /// Creates a [MarkupRun].
  const MarkupRun(this.text, {this.emphasis = false});

  /// The run's text (markup stripped).
  final String text;

  /// Whether the run was wrapped in `*…*`.
  final bool emphasis;

  @override
  bool operator ==(Object other) =>
      other is MarkupRun && other.text == text && other.emphasis == emphasis;

  @override
  int get hashCode => Object.hash(text, emphasis);

  @override
  String toString() => emphasis ? '*$text*' : text;
}

final RegExp _emphasis = RegExp(r'\*([^*]+)\*');

/// Parses the lightweight `*emphasis*` markup content strings use to flag
/// words for styling — **without** naming those words in widget code (content
/// stays in `profile.json` / the translation files).
///
/// What "emphasis" looks like is the rendering widget's call: `DisplayTitle`
/// sets it in the serif-italic accent, `MarkedText` / `ScrollWordReveal` draw
/// a highlighter marker behind it. An unmatched `*` is kept as literal text.
List<MarkupRun> parseMarkup(String source) {
  final runs = <MarkupRun>[];
  var last = 0;
  for (final m in _emphasis.allMatches(source)) {
    if (m.start > last) runs.add(MarkupRun(source.substring(last, m.start)));
    runs.add(MarkupRun(m.group(1)!, emphasis: true));
    last = m.end;
  }
  if (last < source.length) runs.add(MarkupRun(source.substring(last)));
  return runs;
}

/// [source] with `*…*` markers removed — for plain-text consumers.
String stripMarkup(String source) =>
    source.replaceAllMapped(_emphasis, (m) => m.group(1)!);
