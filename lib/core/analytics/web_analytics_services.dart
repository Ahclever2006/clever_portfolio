import 'package:clever_portfolio/core/analytics/analytics_service.dart';
import 'package:clever_portfolio/core/analytics/clarity_analytics_service.dart';
import 'package:clever_portfolio/core/analytics/composite_analytics_service.dart';
import 'package:clever_portfolio/core/analytics/gtag_analytics_service.dart';

/// Web analytics: GA4 (reports) + Microsoft Clarity (recording filters).
///
/// Selected by `analytics_factory.dart` when `dart:js_interop` is available;
/// `noop_analytics_service.dart` provides the same symbol for VM/tests.
AnalyticsService createPlatformAnalyticsService() => CompositeAnalyticsService([
  const GtagAnalyticsService(),
  ClarityAnalyticsService(),
]);
