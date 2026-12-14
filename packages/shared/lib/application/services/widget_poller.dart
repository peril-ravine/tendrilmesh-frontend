library tendrilmesh_shared.application.widget_poller;

import 'dart:async';

import 'package:web/web.dart' as web;

import '../../infrastructure/logger.dart';

/// Central live-update scheduler for dashboard widgets.
///
/// Widgets register a refresh callback with an interval; a single timer
/// ticks every [tickInterval] and runs callbacks whose interval has
/// elapsed. Ticks are skipped while the tab is hidden so background
/// dashboards don't hammer the node. Registration is idempotent per id —
/// re-registering replaces the entry (used when a widget re-mounts).
class WidgetPoller {
  WidgetPoller({this.tickInterval = const Duration(seconds: 15)});

  final Duration tickInterval;

  final Map<String, _PollEntry> _entries = {};
  Timer? _timer;

  int get size => _entries.length;

  /// Register [id] to run [tick] at most once per [interval].
  void register(String id, Duration interval, Future<void> Function() tick) {
    _entries[id] = _PollEntry(interval, tick);
    _ensureTimer();
  }

  /// Remove a registration (widget unmounted).
  void unregister(String id) => _entries.remove(id);

  /// Run every due entry once — exposed for tests.
  Future<void> tickNow() async {
    if (_entries.isEmpty) return;
    final now = DateTime.now();
    final due = _entries.values.where((e) => now.difference(e.lastRun) >= e.interval).toList();
    for (final entry in due) {
      entry.lastRun = now;
      try {
        await entry.tick();
      } catch (e) {
        TendrilMeshLogger.debug('WidgetPoller tick failed: $e');
      }
    }
  }

  void _ensureTimer() {
    _timer ??= Timer.periodic(tickInterval, (_) {
      // Skip background tabs — widgets catch up on the next visible tick.
      if (web.document.hidden) return;
      unawaited(tickNow());
    });
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    _entries.clear();
  }
}

class _PollEntry {
  _PollEntry(this.interval, this.tick);

  final Duration interval;
  final Future<void> Function() tick;
  DateTime lastRun = DateTime.fromMillisecondsSinceEpoch(0);
}
