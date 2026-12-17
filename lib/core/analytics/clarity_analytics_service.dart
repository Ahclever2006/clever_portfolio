import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:clever_portfolio/core/analytics/analytics_service.dart';
import 'package:clever_portfolio/core/analytics/clarity_tag_ledger.dart';

/// External binding to the global `clarity` function injected by
/// `web/index.html`. Omitted optional args are not passed through to JS.
@JS('clarity')
external void _clarity(JSString command, JSString name, [JSAny? value]);

/// Microsoft Clarity implementation: mirrors every analytics event into
/// Clarity so session recordings are filterable and timeline-annotated.
///
/// Flutter Web paints to `<canvas>`, which Clarity cannot replay (recordings
/// show only the cursor trail). Events + tags are what make those sessions
/// useful: each event becomes a Clarity custom event (`clarity('event', …)`,
/// a marker on the replay timeline), and its params accumulate into custom
/// tags (`clarity('set', …)`) via [ClarityTagLedger].
///
/// The `index.html` snippet installs a queueing stub synchronously, so calls
/// are safe before the Clarity script loads; [_ready] only guards a page
/// served without the snippet.
final class ClarityAnalyticsService implements AnalyticsService {
  /// Creates the Clarity-backed service (stateful: owns the session's tags).
  ClarityAnalyticsService();

  final ClarityTagLedger _tags = ClarityTagLedger();

  bool get _ready => globalContext.has('clarity');

  @override
  void logEvent(String name, {Map<String, Object?> params = const {}}) {
    if (!_ready) return;
    for (final MapEntry(:key, :value) in _tags.record(params).entries) {
      _clarity(
        'set'.toJS,
        key.toJS,
        value.map((tag) => tag.toJS).toList().toJS,
      );
    }
    _clarity('event'.toJS, name.toJS);
  }

  @override
  void logScreenView(String screenName) =>
      logEvent('screen_view', params: {'screen_name': screenName});
}
