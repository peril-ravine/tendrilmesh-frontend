import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../infrastructure/logger.dart';

final _log = TendrilMeshLogger.scope('reverb');

/// Pusher-protocol client for Laravel Reverb, shared by the WASM and
/// Flutter clients. Public channels only (TendrilMesh broadcasts are
/// capability-addressed by channel name).
///
/// Failover: accepts an ordered list of candidate URLs (the node's
/// `ws_urls` — primary Reverb plus fan-out backups the node also
/// publishes to). On connect failure or drop it rotates to the next
/// URL and resubscribes every channel on (re)connect.
///
/// Emits decoded event maps `{channel, event, data}`; protocol noise
/// (`pusher:*`, `pusher_internal:*`) is handled internally.
class ReverbClient {
  /// [url] is the primary; [urls] may supply the full ordered list
  /// (primary first). Deduped, empties dropped.
  ReverbClient({required String url, List<String>? urls})
      : _urls = _dedupe([url, ...?urls]) {
    connect();
  }

  static List<String> _dedupe(List<String> urls) =>
      urls.where((u) => u.isNotEmpty).toSet().toList();

  final List<String> _urls;
  int _urlIndex = 0;
  WebSocketChannel? _channel;
  final _events = StreamController<Map<String, dynamic>>.broadcast();
  final _subscribed = <String>{};
  Timer? _heartbeat;
  Timer? _retryTimer;
  bool _closed = false;

  bool get isOpen => _channel != null && !_closed;

  /// Broadcast stream of channel events.
  Stream<Map<String, dynamic>> get events => _events.stream;

  /// Fires once when the socket closes (caller may reconnect).
  final _done = StreamController<void>.broadcast();
  Stream<void> get onDone => _done.stream;

  /// Fires when a connection is (re)established — after which all
  /// subscribed channels have been re-registered server-side.
  final _connected = StreamController<void>.broadcast();
  Stream<void> get onConnected => _connected.stream;

  /// Connect the socket (idempotent per attempt; auto-retries with
  /// URL failover until [close]).
  void connect() {
    if (_closed || _urls.isEmpty || _channel != null) return;
    final url = _urls[_urlIndex % _urls.length];
    try {
      _channel = WebSocketChannel.connect(Uri.parse(url));
    } catch (e) {
      _log.warn('ReverbClient: connect failed: $e');
      _scheduleRetry();
      return;
    }
    _channel!.stream.listen(
      _onMessage,
      onError: (Object e) {
        _log.warn('ReverbClient: error $e');
        _teardown();
      },
      onDone: _teardown,
      cancelOnError: false,
    );
    _resetHeartbeat();
    _log.debug('ReverbClient: connected $url');
  }

  /// Subscribe to a channel (idempotent per channel name; re-applied
  /// on every reconnect).
  void subscribe(String channel) {
    _subscribed.add(channel);
    if (!isOpen) {
      connect();
      return;
    }
    _send({
      'event': 'pusher:subscribe',
      'data': {'channel': channel},
    });
  }

  /// Send a client event on a channel (rarely needed).
  void sendEvent(String channel, String event, Map<String, dynamic> data) {
    _send({
      'event': 'client-$event',
      'channel': channel,
      'data': data,
    });
  }

  void close() {
    _closed = true;
    _retryTimer?.cancel();
    _heartbeat?.cancel();
    _channel?.sink.close();
    _channel = null;
    if (!_events.isClosed) _events.close();
    if (!_done.isClosed) _done.close();
    if (!_connected.isClosed) _connected.close();
  }

  void _onMessage(dynamic raw) {
    _resetHeartbeat();
    try {
      final event = jsonDecode(raw as String) as Map<String, dynamic>;
      final name = '${event['event'] ?? ''}';
      if (name == 'pusher:ping') {
        _send({'event': 'pusher:pong'});
        return;
      }
      if (name == 'pusher:connection_established') {
        // (Re)subscribe everything — covers connect, failover, and
        // reconnect to the same endpoint.
        for (final ch in _subscribed) {
          _send({
            'event': 'pusher:subscribe',
            'data': {'channel': ch},
          });
        }
        if (!_connected.isClosed) _connected.add(null);
        return;
      }
      if (name.startsWith('pusher')) return;
      // Pusher protocol double-encodes payloads — `data` arrives as a
      // JSON string. Decode once here so subscribers get a Map.
      final rawData = event['data'];
      if (rawData is String) {
        try {
          event['data'] = jsonDecode(rawData);
        } catch (_) {}
      }
      _events.add(event);
    } catch (_) {}
  }

  void _send(Map<String, dynamic> message) {
    try {
      _channel?.sink.add(jsonEncode(message));
    } catch (_) {}
  }

  void _resetHeartbeat() {
    _heartbeat?.cancel();
    _heartbeat = Timer(const Duration(seconds: 25), () {
      _send({'event': 'pusher:ping'});
      _resetHeartbeat();
    });
  }

  void _scheduleRetry() {
    if (_closed || _retryTimer != null || _urls.isEmpty) return;
    _urlIndex = (_urlIndex + 1) % _urls.length;
    _retryTimer = Timer(const Duration(seconds: 3), () {
      _retryTimer = null;
      connect();
    });
  }

  void _teardown() {
    _heartbeat?.cancel();
    _heartbeat = null;
    _channel = null;
    if (!_closed) {
      _done.add(null);
      _scheduleRetry();
    }
  }
}
