@TestOn('browser')
library;

import 'package:tendrilmesh_shared/application/services/service_locator.dart';
import 'package:tendrilmesh_shared/infrastructure/api_client.dart';
import 'package:tendrilmesh_shared/widgets/widget_smoke/widget_smoke_service.dart';
import 'package:test/test.dart';

/// ApiClient stub — [get] resolves '{}' for every endpoint except those
/// listed in [failures], which throw.
class _FakeApiClient extends ApiClient {
  _FakeApiClient({this.failures = const {}}) : super(baseUrl: 'http://test');

  final Map<String, String> failures;

  @override
  Future<String> get(String endpoint) async {
    final failure = failures[endpoint];
    if (failure != null) throw Exception(failure);
    return '{}';
  }
}

void main() {
  group('WidgetSmokeService', () {
    test('probes every widget channel and reports catalog order', () async {
      locator.register<ApiClient>(_FakeApiClient());
      final service = WidgetSmokeService();

      final results = await service.run();

      expect(results.length, WidgetSmokeService.probes.length);
      for (var i = 0; i < results.length; i++) {
        expect(results[i].probe.id, WidgetSmokeService.probes[i].id);
        expect(results[i].ok, isTrue);
        expect(results[i].latencyMs, greaterThanOrEqualTo(0));
      }
    });

    test('captures per-probe failures without aborting the battery',
        () async {
      locator.register<ApiClient>(_FakeApiClient(failures: {
        '/admin/nodes': 'HTTP 500',
        '/content/blog': 'HTTP 404',
      }));
      final service = WidgetSmokeService();

      final results = await service.run();
      final byId = {for (final r in results) r.probe.id: r};

      expect(byId['nodes']!.ok, isFalse);
      expect(byId['nodes']!.error, contains('HTTP 500'));
      expect(byId['blogs']!.ok, isFalse);
      expect(byId['blogs']!.error, contains('HTTP 404'));

      // Everything else still passed.
      expect(byId['profile']!.ok, isTrue);
      expect(byId['diagnostics']!.ok, isTrue);
      expect(results.where((r) => !r.ok).length, 2);
    });

    test('probe catalog covers every widget service channel group', () {
      final groups = WidgetSmokeService.probes.map((p) => p.group).toSet();
      expect(groups, containsAll(['session', 'content', 'community', 'network']));

      // Spot-check that each dashboard widget family has a probe.
      final ids = WidgetSmokeService.probes.map((p) => p.id).toSet();
      for (final expected in [
        'blogs', 'projects', 'events', 'media', 'merch', 'statuses',
        'series', 'comments', 'messages', 'support', 'nodes',
        'reputation', 'digital_commons', 'diagnostics', 'users',
        'logs', 'analytics', 'timeline', 'songs', 'venues',
      ]) {
        expect(ids, contains(expected), reason: 'missing probe: $expected');
      }
    });
  });
}
