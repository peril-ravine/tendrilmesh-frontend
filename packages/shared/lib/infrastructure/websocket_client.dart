library tendrilmesh_shared.infrastructure.websocket_client;

import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'logger.dart';

final _log = TendrilMeshLogger.scope('ws');

/// WebSocket client for real-time updates.
///
/// Failover: accepts an ordered list of candidate URLs (the node's
/// `ws_urls` — primary Reverb plus fan-out backups the node also
/// publishes to). On connect failure or drop it rotates to the next
/// URL and keeps retrying, resubscribing all channels on every
/// (re)connect. Polling remains the floor when every endpoint is down.
class WebSocketClient {
  WebSocketClient({required String url, List<String>? urls})
      : _urls = _dedupe([url, ...?urls]) {
    _connect();
  }

  static List<String> _dedupe(List<String> urls) =>
      urls.where((u) => u.isNotEmpty).toSet().toList();

  final List<String> _urls;
  int _urlIndex = 0;
  WebSocketChannel? _channel;
  bool _closed = false;
  Timer? _retryTimer;
  final _subscribed = <String>{};
  final StreamController<Map<String, dynamic>> _eventController =
      StreamController.broadcast();

  /// Connection state for status indicators — true once the server
  /// sends `pusher:connection_established`, false on drop/retry/close.
  final StreamController<bool> _stateController =
      StreamController<bool>.broadcast();
  bool _connected = false;

  Stream<bool> get connectionState => _stateController.stream;
  bool get isConnected => _connected;

  void _setConnected(bool v) {
    if (_connected == v) return;
    _connected = v;
    _stateController.add(v);
  }

  // Heartbeat tracking
  Timer? _heartbeatTimer;
  static const Duration _pingInterval = Duration(seconds: 25);
  static const Duration _retryDelay = Duration(seconds: 3);

  void _connect() {
    if (_closed || _urls.isEmpty) return;
    final url = _urls[_urlIndex % _urls.length];
    _log.info('Connecting to WebSocket: $url');
    try {
      _channel = WebSocketChannel.connect(Uri.parse(url));
    } catch (e) {
      _log.warn('WebSocket connect failed: $e');
      _setConnected(false);
      _scheduleRetry();
      return;
    }

    _resetHeartbeat();
    _channel!.stream.listen(
      _onMessage,
      onError: (error) {
        _log.error('WebSocket error', error);
        TendrilMeshLogger.wsConnection(url, false);
        _onDrop();
      },
      onDone: () {
        _log.warn('WebSocket connection closed');
        TendrilMeshLogger.wsConnection(url, false);
        _onDrop();
      },
    );
    TendrilMeshLogger.wsConnection(url, true);
  }

  void _onMessage(dynamic data) {
    // Any incoming packet proves the connection is alive
    _resetHeartbeat();

    try {
      final event = jsonDecode(data as String) as Map<String, dynamic>;
      final String eventName = '${event['event'] ?? ''}';

      // Handle incoming server pings instantly
      if (eventName == 'pusher:ping') {
        _channel?.sink.add(jsonEncode({'event': 'pusher:pong'}));
        return;
      }

      if (eventName == 'pusher:connection_established') {
        _setConnected(true);
        // (Re)subscribe everything — covers initial connect, failover,
        // and reconnect to the same endpoint.
        for (final ch in _subscribed) {
          _send({'event': 'pusher:subscribe', 'data': {'channel': ch}});
        }
        return;
      }

      // Clean protocol noise out of normal logs
      if (eventName.startsWith('pusher_internal:')) {
        _log.info('WebSocket protocol event: $eventName');
      }

      _eventController.add(event);
    } catch (e) {
      _log.error('Error parsing WebSocket message', e);
    }
  }

  void _onDrop() {
    _setConnected(false);
    _cancelHeartbeat();
    _channel = null;
    _scheduleRetry();
  }

  void _scheduleRetry() {
    if (_closed || _retryTimer != null) return;
    _setConnected(false);
    // Rotate to the next candidate — with one URL this is a plain
    // reconnect; with several it fails over to a backup Reverb.
    _urlIndex = (_urlIndex + 1) % _urls.length;
    _retryTimer = Timer(_retryDelay, () {
      _retryTimer = null;
      _connect();
    });
  }

  /// Reset the connection safety timer
  void _resetHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer(_pingInterval, _sendProactivePing);
  }

  /// Send a ping frame to keep Reverb satisfied
  void _sendProactivePing() {
    try {
      _channel?.sink.add(jsonEncode({'event': 'pusher:ping'}));
      // Expect a pusher:pong back, which will trigger the stream listener and reset the loop
    } catch (_) {
      _cancelHeartbeat();
    }
  }

  void _cancelHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  /// Stream of configuration update events
  Stream<Map<String, dynamic>> get configUpdates => _eventController.stream;

  /// Subscribe to a specific channel (re-applied on every reconnect).
  void subscribe(String channel) {
    _subscribed.add(channel);
    _log.debug('Subscribing to WebSocket channel: $channel');
    _send({'event': 'pusher:subscribe', 'data': {'channel': channel}});
  }

  void _send(Map<String, dynamic> message) {
    try {
      _channel?.sink.add(jsonEncode(message));
    } catch (_) {}
  }

  /// Close the WebSocket connection (no auto-reconnect after this).
  void close() {
    _log.info('Closing WebSocket connection');
    _closed = true;
    _setConnected(false);
    _retryTimer?.cancel();
    _cancelHeartbeat();
    _channel?.sink.close();
    _channel = null;
    _eventController.close();
    _stateController.close();
  }
}
