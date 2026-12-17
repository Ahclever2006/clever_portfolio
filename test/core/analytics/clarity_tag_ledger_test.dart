import 'package:clever_portfolio/core/analytics/clarity_tag_ledger.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ClarityTagLedger ledger;

  setUp(() => ledger = ClarityTagLedger());

  test('first value of a key is reported as a one-item list', () {
    expect(ledger.record({'section_name': 'hero'}), {
      'section_name': ['hero'],
    });
  });

  test('new values accumulate in first-seen order', () {
    ledger.record({'section_name': 'hero'});
    ledger.record({'section_name': 'work'});

    expect(ledger.record({'section_name': 'contact'}), {
      'section_name': ['hero', 'work', 'contact'],
    });
  });

  test('a repeated value reports nothing (no redundant clarity set)', () {
    ledger.record({'section_name': 'hero'});

    expect(ledger.record({'section_name': 'hero'}), isEmpty);
  });

  test('only keys whose value list grew are reported', () {
    ledger.record({'source': 'hero', 'file_name': 'cv.pdf'});

    expect(ledger.record({'source': 'navbar', 'file_name': 'cv.pdf'}), {
      'source': ['hero', 'navbar'],
    });
  });

  test('null values are skipped and non-strings are stringified', () {
    expect(ledger.record({'missing': null, 'index': 7}), {
      'index': ['7'],
    });
  });

  test('returned lists are snapshots, unaffected by later records', () {
    final first = ledger.record({'store': 'app_store'});
    ledger.record({'store': 'google_play'});

    expect(first['store'], ['app_store']);
  });
}
