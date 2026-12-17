import 'package:clever_portfolio/core/analytics/analytics_service.dart';

/// Non-web analytics: a no-op.
///
/// Selected by `analytics_factory.dart` whenever `dart:js_interop` is NOT
/// available, so non-web compiles never reference JS interop. Mirrors the
/// `createPlatformAnalyticsService()` symbol of `web_analytics_services.dart`.
AnalyticsService createPlatformAnalyticsService() =>
    const NoopAnalyticsService();

/// No-op [AnalyticsService] for the Dart VM / tests / any non-web target.
final class NoopAnalyticsService implements AnalyticsService {
  /// Creates the no-op service.
  const NoopAnalyticsService();

  @override
  void logEvent(String name, {Map<String, Object?> params = const {}}) {}

  @override
  void logScreenView(String screenName) {}
}
