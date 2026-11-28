import 'package:clever_portfolio/core/utils/markup.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseMarkup', () {
    test('plain text is a single unemphasised run', () {
      expect(parseMarkup('The Index'), const [MarkupRun('The Index')]);
    });

    test('splits emphasised runs out of surrounding text', () {
      expect(parseMarkup('The *Index* page'), const [
        MarkupRun('The '),
        MarkupRun('Index', emphasis: true),
        MarkupRun(' page'),
      ]);
    });

    test('handles leading, trailing and multiple emphasis', () {
      expect(parseMarkup('*Selected* work and *more*'), const [
        MarkupRun('Selected', emphasis: true),
        MarkupRun(' work and '),
        MarkupRun('more', emphasis: true),
      ]);
    });

    test('an unmatched asterisk stays literal', () {
      expect(parseMarkup('5* rating'), const [MarkupRun('5* rating')]);
    });

    test('empty input yields no runs', () {
      expect(parseMarkup(''), isEmpty);
    });
  });

  test('stripMarkup removes markers but keeps the words', () {
    expect(
      stripMarkup('Senior *Flutter engineer* with *6+ years*'),
      'Senior Flutter engineer with 6+ years',
    );
  });
}
