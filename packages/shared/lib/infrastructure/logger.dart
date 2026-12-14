library tendrilmesh_shared.infrastructure.logger;

import '../application/services/app_logger.dart';

/// Static logging facade — thin delegate over the registered
/// [AppLogger] so existing `TendrilMeshLogger.x` call sites keep working.
/// Apps register the service in the locator and attach transports at
/// startup; until then a private default instance keeps logging
/// functional (console + memory only).
class TendrilMeshLogger {
  static AppLogger? _app;

  /// The backing service — lazily created so the facade works without
  /// explicit registration (Flutter apps, tests).
  static AppLogger get instance => _app ??= AppLogger();

  /// Point the facade at a specific service (e.g. the locator-registered
  /// one). Returns it for chaining.
  static AppLogger attach(AppLogger logger) {
    _app = logger;
    return logger;
  }

  static const int DEBUG = AppLogger.DEBUG;
  static const int INFO = AppLogger.INFO;
  static const int WARN = AppLogger.WARN;
  static const int ERROR = AppLogger.ERROR;

  static void setLevel(int level) => instance.setLevel(level);
  static void addTransport(LogTransport transport) =>
      instance.addTransport(transport);
  static void removeTransport(LogTransport transport) =>
      instance.removeTransport(transport);

  /// [source] tags the emitting subsystem ('api', 'ws', 'video', …).
  static void debug(String message,
          [Object? error, StackTrace? stackTrace, String? source]) =>
      instance.debug(message, error, stackTrace, source);
  static void info(String message,
          [Object? error, StackTrace? stackTrace, String? source]) =>
      instance.info(message, error, stackTrace, source);
  static void warn(String message,
          [Object? error, StackTrace? stackTrace, String? source]) =>
      instance.warn(message, error, stackTrace, source);
  static void error(String message,
          [Object? error, StackTrace? stackTrace, String? source]) =>
      instance.error(message, error, stackTrace, source);

  /// Log history for diagnostic views.
  static List<Map<String, dynamic>> getLogs() => instance.getLogs();

  /// Logger bound to a subsystem tag.
  static ScopedLogger scope(String source) => instance.scope(source);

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
