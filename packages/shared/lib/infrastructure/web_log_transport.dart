library tendrilmesh_shared.infrastructure.web_log_transport;

import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart';

import '../application/services/app_logger.dart';
import '../domain/logging/log_entry.dart';

/// Web presentation transport for [TendrilMeshLogger]: persists entries to
/// localStorage (`ui_logs`, bounded) and rebroadcasts them on the
/// `tendrilmesh:logger_stream` BroadcastChannel consumed by the log viewer.
/// Register once at app start: `TendrilMeshLogger.addTransport(WebLogTransport())`.
class WebLogTransport implements LogTransport {
  static const String _logKey = 'ui_logs';
  static const int _maxLogEntries = 1000;

  late final BroadcastChannel _logChannel =
      BroadcastChannel('tendrilmesh:logger_stream');

  @override
  void onLog(LogEntry entry) {
    _store(entry.toMap());
    // Same wire shape the log viewer already expects.
    _logChannel.postMessage(
        Map<Object, Object?>.from(entry.toMap()).jsify());
  }

  @override
  List<Map<String, dynamic>> get history {
    try {
      final logsJson = window.localStorage.getItem(_logKey);
      if (logsJson != null) {
        return (jsonDecode(logsJson) as List<dynamic>)
            .cast<Map<String, dynamic>>();
      }
    } catch (_) {}
    return const [];
  }

  @override
  void onLevelChange() {
    try {
      window.localStorage.removeItem(_logKey);
    } catch (_) {}
  }

  void _store(Map<String, dynamic> entry) {
    try {
      final storage = window.localStorage;
      final logsJson = storage.getItem(_logKey);
      final logs =
          logsJson != null ? jsonDecode(logsJson) as List<dynamic> : <dynamic>[];
      logs.add(entry);
      if (logs.length > _maxLogEntries) {
        logs.removeRange(0, logs.length - _maxLogEntries);
      }
      storage.setItem(_logKey, jsonEncode(logs));
    } catch (_) {}
  }
}
