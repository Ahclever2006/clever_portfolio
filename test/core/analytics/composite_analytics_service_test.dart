import 'package:clever_portfolio/core/analytics/analytics_service.dart';
import 'package:clever_portfolio/core/analytics/composite_analytics_service.dart';
import 'package:flutter_test/flutter_test.dart';

final class _RecordingService implements AnalyticsService {
  final List<String> calls = [];

  @override
  void logEvent(String name, {Map<String, Object?> params = const {}}) =>
      calls.add('event:$name:$params');

  @override
  void logScreenView(String screenName) => calls.add('screen:$screenName');
}

final class _ThrowingService implements AnalyticsService {
  @override
  void logEvent(String name, {Map<String, Object?> params = const {}}) =>
      throw StateError('vendor script broken');

  @override
  void logScreenView(String screenName) =>
      throw StateError('vendor script broken');
}

void main() {
  test('fans events (with params) out to every delegate', () {
    final ga = _RecordingService();
    final clarity = _RecordingService();

    CompositeAnalyticsService([ga, clarity]).cvDownload('hero');

    expect(ga.calls, hasLength(1));
    expect(ga.calls.single, startsWith('event:${AnalyticsEvent.cvDownload}:'));
    expect(ga.calls.single, contains('hero'));
    expect(clarity.calls, ga.calls);
  });

  test('fans screen views out to every delegate', () {
    final ga = _RecordingService();
    final clarity = _RecordingService();

    CompositeAnalyticsService([ga, clarity]).logScreenView('home');

    expect(ga.calls, ['screen:home']);
    expect(clarity.calls, ['screen:home']);
  });

  test('a throwing delegate neither propagates nor starves the others', () {
    final clarity = _RecordingService();
    final composite = CompositeAnalyticsService([_ThrowingService(), clarity]);

    expect(() => composite.contactSubmit(), returnsNormally);
    expect(() => composite.logScreenView('home'), returnsNormally);
    expect(clarity.calls, [
      'event:${AnalyticsEvent.contactSubmit}:{}',
      'screen:home',
    ]);
  });
}
