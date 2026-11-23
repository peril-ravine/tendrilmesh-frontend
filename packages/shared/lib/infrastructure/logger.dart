library trellis_shared.infrastructure.logger;

import 'log_store.dart';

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

/// Logging facade for Trellis applications. Platform-neutral: entries
/// go to [LogBus] (memory + stream) and every registered [LogTransport].
/// Register a transport once at app start — see `WebLogTransport`.
class TrellisLogger {
  static const String _prefix = '[Trellis]';

  static const int DEBUG = 0;
  static const int INFO = 1;
  static const int WARN = 2;
  static const int ERROR = 3;

  static int _currentLevel = INFO;
  static final List<LogTransport> _transports = [];

  static void setLevel(int level) {
    _currentLevel = level;
    LogBus.instance.clear();
    for (final t in _transports) {
      t.onLevelChange();
    }
  }

  /// Register a transport (idempotent per instance).
  static void addTransport(LogTransport transport) {
    if (!_transports.contains(transport)) _transports.add(transport);
  }

  static void removeTransport(LogTransport transport) =>
      _transports.remove(transport);

  static void debug(String message, [Object? error, StackTrace? stackTrace]) {
    if (_currentLevel <= DEBUG) _log('DEBUG', message, error, stackTrace);
  }

  static void info(String message, [Object? error, StackTrace? stackTrace]) {
    if (_currentLevel <= INFO) _log('INFO', message, error, stackTrace);
  }

  static void warn(String message, [Object? error, StackTrace? stackTrace]) {
    if (_currentLevel <= WARN) _log('WARN', message, error, stackTrace);
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (_currentLevel <= ERROR) _log('ERROR', message, error, stackTrace);
  }

  static void _log(String level, String message,
      [Object? error, StackTrace? stackTrace]) {
    final timestamp = DateTime.now().toIso8601String();
    final logMessage = '$_prefix [$timestamp] [$level] $message';

    print(logMessage);
    if (error != null) print('  Error: $error');
    if (stackTrace != null) print('  Stack trace: $stackTrace');

    final entry = LogEntry(
      timestamp: timestamp,
      level: level,
      message: message,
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
  static List<Map<String, dynamic>> getLogs() {
    for (final t in _transports) {
      final history = t.history;
      if (history.isNotEmpty) return history;
    }
    return LogBus.instance.recent.map((e) => e.toMap()).toList();
  }

  // Pass-through utility signatures left unchanged for compatibility...
  static void configLoad(String domain, bool success) =>
      success ? info('Config loaded: $domain') : error('Failed: $domain');
  static void initStep(String step) => info('Init Step: $step');
  static void initComplete() => info('Initialization complete');
  static void initFailed(String reason) =>
      error('Initialization failed: $reason');
  static void pageNavigation(String from, String to) =>
      info('Navigation: $from -> $to');
  static void sectionRender(String type, String id) =>
      debug('Rendering section: $type (id: $id)');
  static void apiRequest(String method, String endpoint) =>
      debug('API Request: $method $endpoint');
  static void apiResponse(String url, int status,
          [Object? error, StackTrace? stackTrace]) =>
      debug('API Response: $url (status: $status)', error, stackTrace);
  static void wsMessage(String message, Map<String, dynamic> data) =>
      debug('WebSocket message: $message', data);
  static void wsConnection(String url, bool connected) =>
      info('WebSocket ${connected ? 'connected' : 'disconnected'}: $url');
  static void sectionInteraction(String sectionId, String action) =>
      debug('Section interaction: $sectionId - $action');
  static void userAction(String action, [Map<String, dynamic>? details]) =>
      info('User action: $action', details);
}
