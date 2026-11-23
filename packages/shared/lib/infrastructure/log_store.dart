library trellis_shared.infrastructure.log_store;

import 'dart:async';

/// One structured log record — the currency passed between the
/// platform-neutral log bus and whatever transport displays it.
class LogEntry {
  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.message,
    this.error,
    this.stackTrace,
  });

  final String timestamp;
  final String level;
  final String message;
  final String? error;
  final String? stackTrace;

  Map<String, dynamic> toMap() => {
        'timestamp': timestamp,
        'level': level,
        'message': message,
        if (error != null) 'error': error,
        if (stackTrace != null) 'stack_trace': stackTrace,
      };
}

/// In-memory log buffer + broadcast stream. Pure Dart — infrastructure
/// code (API clients, realtime) can emit here on any platform; a
/// registered [LogTransport] decides where entries surface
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
