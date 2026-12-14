import 'package:test/test.dart';
import 'package:tendrilmesh_shared/infrastructure/logger.dart';
import 'package:tendrilmesh_shared/domain/logging/log_bus.dart';
import 'package:tendrilmesh_shared/domain/logging/log_entry.dart';
import 'package:tendrilmesh_shared/application/services/app_logger.dart';

LogEntry _entry(String msg, [String? source]) => LogEntry(
    timestamp: '2026-01-01T00:00:00Z',
    level: 'INFO',
    message: msg,
    source: source);

void main() {
  group('LogBus', () {
    test('buffers entries and broadcasts on stream', () async {
      final bus = LogBus.instance;
      bus.clear();
      final seen = <LogEntry>[];
      final sub = bus.stream.listen(seen.add);
      bus.add(_entry('one'));
      bus.add(_entry('two', 'api'));
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(bus.recent.map((e) => e.message), ['one', 'two']);
      expect(seen.map((e) => e.source), [null, 'api']);
    });

    test('bounds history at maxEntries', () {
      final bus = LogBus.instance;
      bus.clear();
      for (var i = 0; i < LogBus.maxEntries + 10; i++) {
        bus.add(_entry('m$i'));
      }
      expect(bus.recent, hasLength(LogBus.maxEntries));
      expect(bus.recent.first.message, 'm10');
      expect(bus.recent.last.message, 'm${LogBus.maxEntries + 9}');
    });
  });

  group('AppLogger + transports', () {
    test('level filter gates entries before transports', () {
      final logger = AppLogger()..setLevel(AppLogger.WARN);
      final got = <LogEntry>[];
      logger.addTransport(_CollectingTransport(got));
      logger.debug('hidden');
      logger.info('hidden too');
      logger.warn('shown', null, null, 'ws');
      expect(got, hasLength(1));
      expect(got.single.message, 'shown');
      expect(got.single.source, 'ws');
    });

    test('scoped logger injects source into every entry', () {
      final logger = AppLogger()..setLevel(AppLogger.DEBUG);
      final got = <LogEntry>[];
      logger.addTransport(_CollectingTransport(got));
      final api = logger.scope('api');
      api.info('request');
      api.error('boom');
      expect(got.map((e) => e.source), ['api', 'api']);
    });

    test('facade delegates to attached service', () {
      final logger = AppLogger()..setLevel(AppLogger.ERROR);
      TendrilMeshLogger.attach(logger);
      final got = <LogEntry>[];
      logger.addTransport(_CollectingTransport(got));
      TendrilMeshLogger.warn('dropped');
      TendrilMeshLogger.error('kept');
      expect(got.map((e) => e.message), ['kept']);
      // restore a default facade for other tests
      TendrilMeshLogger.attach(AppLogger());
    });
  });
}

class _CollectingTransport extends LogTransport {
  _CollectingTransport(this.entries);
  final List<LogEntry> entries;
  @override
  void onLog(LogEntry entry) => entries.add(entry);
}
