@TestOn('browser')
library;

import 'package:tendrilmesh_shared/application/services/widget_poller.dart';
import 'package:test/test.dart';

void main() {
  group('WidgetPoller', () {
    late WidgetPoller poller;

    setUp(() {
      poller = WidgetPoller(tickInterval: const Duration(hours: 1));
    });

    tearDown(() => poller.dispose());

    test('runs due ticks and skips entries inside their interval', () async {
      var fastRuns = 0;
      var slowRuns = 0;

      poller.register('fast', const Duration(seconds: 1), () async {
        fastRuns++;
      });
      poller.register('slow', const Duration(days: 1), () async {
        slowRuns++;
      });

      // 'fast' is due (lastRun epoch), 'slow' is also technically due on
      // first tick — both should run once.
      await poller.tickNow();
      expect(fastRuns, 1);
      expect(slowRuns, 1);

      // Immediate second tick: neither interval has elapsed.
      await poller.tickNow();
      expect(fastRuns, 1);
      expect(slowRuns, 1);
    });

    test('unregister removes the entry', () async {
      var runs = 0;
      poller.register('gone', Duration.zero, () async {
        runs++;
      });
      await poller.tickNow();
      expect(runs, 1);

      poller.unregister('gone');
      await poller.tickNow();
      expect(runs, 1);
      expect(poller.size, 0);
    });

    test('re-registering the same id replaces the callback', () async {
      var first = 0;
      var second = 0;
      poller.register('dup', Duration.zero, () async {
        first++;
      });
      poller.register('dup', Duration.zero, () async {
        second++;
      });
      await poller.tickNow();
      expect(first, 0);
      expect(second, 1);
      expect(poller.size, 1);
    });

    test('tick errors are swallowed and do not stop other entries',
        () async {
      var okRuns = 0;
      poller.register('bad', Duration.zero, () async {
        throw StateError('boom');
      });
      poller.register('good', Duration.zero, () async {
        okRuns++;
      });
      await poller.tickNow();
      expect(okRuns, 1);
    });
  });
}
