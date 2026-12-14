library tendrilmesh_shared.domain.logging.log_bus;

import 'dart:async';

import 'log_entry.dart';

/// In-memory log buffer + broadcast stream. Pure Dart — infrastructure
/// code (API clients, realtime) can emit here on any platform; a
/// registered transport decides where entries surface
/// (localStorage/BroadcastChannel on web, console on Flutter, …).
class LogBus {
  LogBus._();

  static final LogBus instance = LogBus._();

  static const int maxEntries = 1000;

  final List<LogEntry> _entries = [];
  final StreamController<LogEntry> _stream =
      StreamController<LogEntry>.broadcast();

  /// Live stream of new entries.
  Stream<LogEntry> get stream => _stream.stream;

  /// Bounded in-memory history (most recent last).
  List<LogEntry> get recent => List.unmodifiable(_entries);

  void add(LogEntry entry) {
    _entries.add(entry);
    if (_entries.length > maxEntries) {
      _entries.removeRange(0, _entries.length - maxEntries);
    }
    _stream.add(entry);
  }

  void clear() => _entries.clear();
}
