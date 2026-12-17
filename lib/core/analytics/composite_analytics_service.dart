import 'package:clever_portfolio/core/analytics/analytics_service.dart';
import 'package:flutter/foundation.dart';

/// Fans every analytics call out to several vendors (GA4 + Clarity on web).
///
/// Each delegate runs in isolation: analytics must never break the tap handler
/// that fired it, and one broken vendor must not starve the others.
final class CompositeAnalyticsService implements AnalyticsService {
  /// Creates a fan-out over [delegates] (called in list order).
  const CompositeAnalyticsService(this._delegates);

  final List<AnalyticsService> _delegates;

  @override
  void logEvent(String name, {Map<String, Object?> params = const {}}) =>
      _each((service) => service.logEvent(name, params: params));

  @override
  void logScreenView(String screenName) =>
      _each((service) => service.logScreenView(screenName));

  void _each(void Function(AnalyticsService service) call) {
    for (final service in _delegates) {
      try {
        call(service);
      } on Object catch (error) {
        if (kDebugMode) {
          debugPrint('Analytics (${service.runtimeType}): $error');
        }
      }
    }
  }
}
