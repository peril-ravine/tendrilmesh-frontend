library tendrilmesh_shared.application.realtime_service;

import 'dart:async';
import 'package:web/web.dart' as web;
import '../../infrastructure/api_client.dart';
import '../../infrastructure/websocket_client.dart';
import '../../infrastructure/logger.dart';

final _log = TendrilMeshLogger.scope('realtime');

/// Unified real-time source with graceful degradation for the LAMP target.
///
/// On a cheap LAMP host a Reverb daemon may not be running. This service prefers
/// the live WebSocket when one is available, and otherwise polls REST endpoints
/// on an interval so live features (log stream, config reload, node status)
/// still update — just less immediately. Callers consume a single [events]
/// stream regardless of the underlying transport.
///
/// See docs/Planning/LAMP-Deployment.md.
class RealtimeService {
  final ApiClient _apiClient;
  final WebSocketClient? _wsClient;

  final StreamController<Map<String, dynamic>> _events =
      StreamController.broadcast();

  final Map<String, Timer> _pollers = {};

  /// [wsClient] is null when the WebSocket could not connect (no Reverb daemon).
  RealtimeService({required ApiClient apiClient, WebSocketClient? wsClient})
      : _apiClient = apiClient,
        _wsClient = wsClient {
    if (_wsClient != null) {
      _wsClient!.configUpdates.listen(_events.add);
      _log.info('RealtimeService: using live WebSocket transport');
    } else {
      _log.warn(
          'RealtimeService: no WebSocket — falling back to REST polling');
    }
  }

  /// Whether a live socket transport is active (vs. polling fallback).
  bool get isLive => _wsClient != null;

  /// Unified event stream. WebSocket events carry their original shape
  /// (`{event, channel, data}`); polled events are wrapped as
  /// `{event: '<name>', data: <decoded json>, source: 'poll'}`.
  Stream<Map<String, dynamic>> get events => _events.stream;

  /// Subscribe to a live channel when a socket is present. No-op under polling.
  void subscribe(String channel) {
    _wsClient?.subscribe(channel);
  }

  /// Register a polling fallback for an endpoint. Only actually polls when there
  /// is no live socket, so callers can always request it unconditionally.
  ///
  /// Emits `{event: eventName, data: <decoded>, source: 'poll'}` on each tick.
  void pollEndpoint(
    String eventName,
    String endpoint, {
    Duration interval = const Duration(seconds: 10),
  }) {
    if (isLive) return; // socket covers it
    if (_pollers.containsKey(eventName)) return; // already polling

    Future<void> tick() async {
      // Hidden tabs don't poll — events catch up on the next visible tick.
      if (web.document.hidden) return;
      try {
        final raw = await _apiClient.get(endpoint);
        _events.add({'event': eventName, 'data': raw, 'source': 'poll'});
      } catch (e) {
        _log.debug('Poll failed for $endpoint: $e');
      }
    }

    tick();
    _pollers[eventName] = Timer.periodic(interval, (_) => tick());
    _log.info('RealtimeService: polling $endpoint every '
        '${interval.inSeconds}s as "$eventName"');
  }

  /// Stop a specific poller.
  void stopPolling(String eventName) {
    _pollers.remove(eventName)?.cancel();
  }

  /// Tear down all timers and the event stream.
  void dispose() {
    for (final timer in _pollers.values) {
      timer.cancel();
    }
    _pollers.clear();
    _events.close();
  }
}
