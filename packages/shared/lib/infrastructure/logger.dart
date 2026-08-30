library trellis_shared.infrastructure.logger;

import 'dart:convert';
import 'dart:js_interop';
import 'package:web/web.dart';

/// Logging utility for Trellis applications
class TrellisLogger {
  static const String _prefix = '[Trellis]';
  static const String _logKey = 'ui_logs';
  static const int _maxLogEntries = 1000;

  // Dedicated isolated browser communication channel
  static final BroadcastChannel _logChannel =
      BroadcastChannel('trellis:logger_stream');

  static const int DEBUG = 0;
  static const int INFO = 1;
  static const int WARN = 2;
  static const int ERROR = 3;

  static int _currentLevel = INFO;

  static void setLevel(int level) {
    _currentLevel = level;
    // Clear stored logs when changing levels to avoid confusion
    try {
      window.localStorage.removeItem(_logKey);
    } catch (e) {
      print('Failed to clear logs on level change: $e');
    }
  }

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
    final Map<String, dynamic> logEntry = {
      'timestamp': timestamp,
      'level': level,
      'message': message,
    };

    print(logMessage);
    if (error != null) print('  Error: $error');
    if (stackTrace != null) print('  Stack trace: $stackTrace');

    try {
      _storeLog(logEntry);
    } catch (e) {
      print('Failed to store log: $e');
    }

    // Natively broadcast the structured map downstream safely as compiled JavaScript objects
    _logChannel.postMessage(Map<Object, Object?>.from(logEntry).jsify());
  }

  static List<Map<String, dynamic>> getLogs() {
    try {
      final storage = window.localStorage;
      final logsJson = storage.getItem(_logKey);
      if (logsJson != null) {
        return (jsonDecode(logsJson) as List<dynamic>)
            .cast<Map<String, dynamic>>();
      }
    } catch (e) {
      print('Failed to retrieve logs: $e');
    }
    return [];
  }

  static void _storeLog(Map<String, dynamic> logEntry) {
    try {
      final storage = window.localStorage;
      final logsJson = storage.getItem(_logKey);
      List<dynamic> logs =
          logsJson != null ? jsonDecode(logsJson) as List<dynamic> : [];
      logs.add(logEntry);
      if (logs.length > _maxLogEntries)
        logs = logs.sublist(logs.length - _maxLogEntries);
      storage.setItem(_logKey, jsonEncode(logs));
    } catch (e) {
      print('Failed to store log: $e');
    }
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
