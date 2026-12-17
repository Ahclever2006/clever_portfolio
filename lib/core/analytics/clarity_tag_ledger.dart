/// Accumulates analytics event parameters into Microsoft Clarity custom tags.
///
/// Clarity tags (`clarity('set', key, value)`) are session-scoped and become
/// recording filters ("Custom tags" in the Clarity dashboard). Re-setting a key
/// is not documented as additive, so the ledger keeps every distinct value seen
/// for a key this session and hands back the full list — a session that viewed
/// `hero`, `work` and `contact` stays filterable by each of them, not just the
/// last one.
///
/// Pure Dart (no JS interop) so the accumulation rules are unit-testable on
/// the VM; `ClarityAnalyticsService` owns the actual `window.clarity` calls.
final class ClarityTagLedger {
  /// Creates an empty ledger (one per page session).
  ClarityTagLedger();

  // Default `{}` literals are LinkedHashSets — values keep first-seen order.
  final Map<String, Set<String>> _values = {};

  /// Records [params] and returns only the tags whose value list grew, each
  /// mapped to its complete value list. `null` values are skipped; non-string
  /// values are stringified (Clarity tag values are strings).
  Map<String, List<String>> record(Map<String, Object?> params) {
    final changed = <String, List<String>>{};
    for (final MapEntry(:key, :value) in params.entries) {
      if (value == null) continue;
      final values = _values.putIfAbsent(key, () => <String>{});
      if (values.add(value.toString())) {
        changed[key] = values.toList(growable: false);
      }
    }
    return changed;
  }
}
