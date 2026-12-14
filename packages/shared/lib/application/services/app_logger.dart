library tendrilmesh_shared.application.services.app_logger;

import '../../domain/logging/log_bus.dart';
import '../../domain/logging/log_entry.dart';

/// Sink that receives every log entry passing the level filter.
/// Implementations own presentation/persistence — e.g.
/// `WebLogTransport` (localStorage + BroadcastChannel) on web.
abstract class LogTransport {
  void onLog(LogEntry entry);

  /// Persisted history for backlogs (developer view). Empty when the
  /// transport keeps no history — callers fall back to [LogBus.recent].
  List<Map<String, dynamic>> get history => const [];

  /// Called when the log level changes (transports may clear caches).
  void onLevelChange() {}
}

/// Application logging service: level filtering, transport fan-out,
/// and scoped subsystem loggers. Platform-neutral — register an
/// [AppLogger] in the service locator and attach transports
/// (`WebLogTransport` on web) at app start. The static
/// `TendrilMeshLogger` facade delegates here for convenience.
class AppLogger {
  static const String _prefix = '[TendrilMesh]';

  static const int DEBUG = 0;
  static const int INFO = 1;
  static const int WARN = 2;
  static const int ERROR = 3;

  int _currentLevel = INFO;
  final List<LogTransport> _transports = [];

  void setLevel(int level) {
    _currentLevel = level;
    LogBus.instance.clear();
    for (final t in _transports) {
      t.onLevelChange();
    }
  }

  /// Register a transport (idempotent per instance).
  void addTransport(LogTransport transport) {
    if (!_transports.contains(transport)) _transports.add(transport);
  }

  void removeTransport(LogTransport transport) =>
      _transports.remove(transport);

  /// [source] tags the emitting subsystem ('api', 'ws', 'video', …).
  void debug(String message,
      [Object? error, StackTrace? stackTrace, String? source]) {
    if (_currentLevel <= DEBUG) {
      _log('DEBUG', message, error, stackTrace, source);
    }
  }

  void info(String message,
      [Object? error, StackTrace? stackTrace, String? source]) {
    if (_currentLevel <= INFO) {
      _log('INFO', message, error, stackTrace, source);
    }
  }

  void warn(String message,
      [Object? error, StackTrace? stackTrace, String? source]) {
    if (_currentLevel <= WARN) {
      _log('WARN', message, error, stackTrace, source);
    }
  }

  void error(String message,
      [Object? error, StackTrace? stackTrace, String? source]) {
    if (_currentLevel <= ERROR) {
      _log('ERROR', message, error, stackTrace, source);
    }
  }

  void _log(String level, String message,
      [Object? error, StackTrace? stackTrace, String? source]) {
    final timestamp = DateTime.now().toIso8601String();
    final logMessage = '$_prefix [$timestamp] [$level] $message';

    print(logMessage);
    if (error != null) print('  Error: $error');
    if (stackTrace != null) print('  Stack trace: $stackTrace');

    final entry = LogEntry(
      timestamp: timestamp,
      level: level,
      message: message,
      source: source,
      error: error?.toString(),
      stackTrace: stackTrace?.toString(),
    );
    LogBus.instance.add(entry);
    for (final t in _transports) {
      t.onLog(entry);
    }
  }

  /// Log history for diagnostic views — transport-persisted entries when
  /// a transport keeps them (web localStorage), else the memory buffer.
  List<Map<String, dynamic>> getLogs() {
    for (final t in _transports) {
      final history = t.history;
      if (history.isNotEmpty) return history;
    }
    return LogBus.instance.recent.map((e) => e.toMap()).toList();
  }

  /// Logger bound to a subsystem tag — infrastructure modules use this
  /// so entries carry `source` without touching every call site.
  ScopedLogger scope(String source) => ScopedLogger(this, source);
}

/// Level-logging facade bound to a [source] tag. Obtained via
/// `AppLogger.scope('api')` — delegates to the owning [AppLogger] so
/// filtering stays centralized.
class ScopedLogger {
  const ScopedLogger(this._logger, this.source);

  final AppLogger _logger;
  final String source;

  void debug(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.debug(message, error, stackTrace, source);
  void info(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.info(message, error, stackTrace, source);
  void warn(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.warn(message, error, stackTrace, source);
  void error(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.error(message, error, stackTrace, source);
}
