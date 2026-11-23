import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

/// Pusher-protocol client for Laravel Reverb, shared by the WASM and
/// Flutter clients. Public channels only (Trellis broadcasts are
/// capability-addressed by channel name).
///
/// Emits decoded event maps `{channel, event, data}`; protocol noise
/// (`pusher:*`, `pusher_internal:*`) is handled internally.
class ReverbClient {
  /// Optional log sink — platform apps wire this to their logger.
  static void Function(String message)? log;

  ReverbClient({required String url}) : _url = url;

  final String _url;
  WebSocketChannel? _channel;
  final _events = StreamController<Map<String, dynamic>>.broadcast();
  final _subscribed = <String>{};
  Timer? _heartbeat;
  bool _closed = false;

  bool get isOpen => _channel != null && !_closed;

  /// Broadcast stream of channel events.
  Stream<Map<String, dynamic>> get events => _events.stream;

  /// Fires once when the socket closes (caller may reconnect).
  final _done = StreamController<void>.broadcast();
  Stream<void> get onDone => _done.stream;

  /// Connect the socket (idempotent).
  void connect() {
    if (_channel != null || _closed) return;
    try {
      _channel = WebSocketChannel.connect(Uri.parse(_url));
    } catch (e) {
      _log('ReverbClient: connect failed: $e');
      return;
    }
    _channel!.stream.listen(
      _onMessage,
      onError: (Object e) {
        _log('ReverbClient: error $e');
        _teardown();
      },
      onDone: _teardown,
      cancelOnError: false,
    );
    _resetHeartbeat();
    _log('ReverbClient: connected $_url');
  }

  /// Subscribe to a channel (idempotent per channel name).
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
    _heartbeat?.cancel();
    _channel?.sink.close();
    _channel = null;
    if (!_events.isClosed) _events.close();
    if (!_done.isClosed) _done.close();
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
        // (Re)subscribe everything — covers connect and reconnect.
        for (final ch in _subscribed) {
          _send({
            'event': 'pusher:subscribe',
            'data': {'channel': ch},
          });
        }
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

  void _teardown() {
    _heartbeat?.cancel();
    _heartbeat = null;
    _channel = null;
    if (!_closed) _done.add(null);
  }
}

void _log(String message) => ReverbClient.log?.call(message);
