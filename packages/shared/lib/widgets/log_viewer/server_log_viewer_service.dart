import 'dart:async';
import 'dart:convert';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Streams server-side logs into the dashboard.
///
/// Backfills history from `GET /dashboard/logs` (returns
/// `{logs:[...], total, page, limit, pages}`), then attaches to the live
/// `server-logs` broadcast through the unified [RealtimeService] so it works
/// under Reverb OR the LAMP REST-polling fallback.
class ServerLogViewerService {
  final List<String> logLines = [];
  StreamSubscription<Map<String, dynamic>>? _sub;

  /// Active level filter (null/empty = all). Applied to the backfill query.
  String? levelFilter;

  /// Monotonic counter bumped whenever the whole buffer is replaced (backfill
  /// or poll snapshot), so the renderer knows to rebuild rather than diff.
  int replaceRevision = 0;

  void initialize() {
    TrellisLogger.info('Initializing Server Log Viewer Service...');
    _backfillHistoricalLogs().then((_) => _connectLiveStream());
  }

  /// Re-fetch history with the current [levelFilter] (used by the UI filter).
  Future<void> reload() => _backfillHistoricalLogs();

  /// Request the historical backfill from the Laravel API endpoint.
  Future<void> _backfillHistoricalLogs() async {
    try {
      final apiClient = locator.get<ApiClient>();

      final params = <String>['limit=200'];
      if (levelFilter != null && levelFilter!.isNotEmpty) {
        params.add('level=${Uri.encodeQueryComponent(levelFilter!)}');
      }
      final data = await apiClient.getJson('/dashboard/logs?${params.join('&')}');

      // New response shape: {logs: [...], total, page, limit, pages}
      final logs = data['logs'];
      logLines.clear();

      if (logs is List) {
        TrellisLogger.info('Received ${logs.length} historical logs.');
        // Backend returns most-recent-first; show oldest-first in the buffer.
        for (final item in logs.reversed) {
          if (item is Map) {
            final ts = item['timestamp'] ?? '';
            final level = (item['level'] ?? 'INFO').toString().toUpperCase();
            final message = item['message'] ?? '';
            logLines.add('[$ts] [$level] $message');
          }
        }
        if (logLines.length > 200) {
          logLines.removeRange(0, logLines.length - 200);
        }
      }
      replaceRevision++;
      window.dispatchEvent(MessageEvent('message'));
    } catch (e) {
      TrellisLogger.error('Failed to backfill server logs: $e');
    }
  }

  /// Bind the real-time listener via RealtimeService (WS or polling fallback).
  void _connectLiveStream() {
    try {
      final realtime = locator.get<RealtimeService>();
      realtime.subscribe('server-logs');

      // If there's no live socket, poll the logs endpoint periodically so the
      // viewer still refreshes on a cheap LAMP host with no Reverb daemon.
      if (!realtime.isLive) {
        realtime.pollEndpoint('server-logs-poll', '/dashboard/logs?limit=200',
            interval: const Duration(seconds: 15));
      }

      _sub = realtime.events.listen((Map<String, dynamic> eventPayload) {
        final String eventName =
            (eventPayload['event'] ?? eventPayload['type'] ?? '').toString();

        if (eventName == 'log-emitted' && eventPayload.containsKey('data')) {
          _handleLiveLog(eventPayload['data']);
        } else if (eventName == 'server-logs-poll') {
          // Polling fallback delivered a fresh /dashboard/logs snapshot.
          _handlePolledSnapshot(eventPayload['data']);
        } else if (eventPayload['type'] == 'log-entry' ||
            eventPayload.containsKey('message')) {
          _processLogMap(eventPayload);
        }
      }, onError: (error) {
        TrellisLogger.error('Server log stream error: $error');
      });
    } catch (e) {
      TrellisLogger.error('Failed to attach realtime log listener: $e');
    }
  }

  void _handleLiveLog(dynamic rawData) {
    try {
      final Map<String, dynamic> decodedData = rawData is String
          ? jsonDecode(rawData) as Map<String, dynamic>
          : rawData as Map<String, dynamic>;
      final logMap = decodedData['logData'] ?? decodedData;
      if (logMap is Map<String, dynamic>) {
        _processLogMap(logMap);
      }
    } catch (e) {
      TrellisLogger.error('Failed parsing live log payload: $e');
    }
  }

  void _handlePolledSnapshot(dynamic rawData) {
    try {
      final data = rawData is String
          ? jsonDecode(rawData) as Map<String, dynamic>
          : rawData as Map<String, dynamic>;
      final logs = data['logs'];
      if (logs is List) {
        logLines.clear();
        for (final item in logs.reversed) {
          if (item is Map) {
            final ts = item['timestamp'] ?? '';
            final level = (item['level'] ?? 'INFO').toString().toUpperCase();
            final message = item['message'] ?? '';
            logLines.add('[$ts] [$level] $message');
          }
        }
        if (logLines.length > 200) {
          logLines.removeRange(0, logLines.length - 200);
        }
        replaceRevision++;
        window.dispatchEvent(MessageEvent('message'));
      }
    } catch (e) {
      TrellisLogger.debug('Polled log snapshot parse failed: $e');
    }
  }

  void _processLogMap(Map<String, dynamic> logEntry) {
    final rawTimestamp = (logEntry['timestamp'] ?? '').toString();
    String formattedTime = rawTimestamp;

    if (rawTimestamp.isNotEmpty) {
      try {
        final DateTime dt = DateTime.parse(rawTimestamp).toLocal();
        final hour = dt.hour.toString().padLeft(2, '0');
        final minute = dt.minute.toString().padLeft(2, '0');
        final second = dt.second.toString().padLeft(2, '0');
        formattedTime = '$hour:$minute:$second';
      } catch (e) {
        // keep raw string on parse failure
      }
    }

    final level = logEntry['level'] ?? '';
    final message = logEntry['message'] ?? '';
    appendLog('[$formattedTime] [$level] $message');
  }

  void appendLog(String newLine) {
    logLines.add(newLine);
    if (logLines.length > 200) logLines.removeAt(0);
    window.dispatchEvent(MessageEvent('message'));
  }

  void dispose() {
    _sub?.cancel();
    try {
      locator.get<RealtimeService>().stopPolling('server-logs-poll');
    } catch (_) {}
  }
}
