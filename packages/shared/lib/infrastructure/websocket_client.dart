library trellis_shared.infrastructure.websocket_client;

import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'logger.dart';

/// WebSocket client for real-time updates
class WebSocketClient {
  final WebSocketChannel _channel;
  final StreamController<Map<String, dynamic>> _eventController =
      StreamController.broadcast();

  // Heartbeat tracking
  Timer? _heartbeatTimer;
  static const Duration _pingInterval = Duration(seconds: 25);

  WebSocketClient({required String url})
      : _channel = WebSocketChannel.connect(Uri.parse(url)) {
    TrellisLogger.info('Connecting to WebSocket: $url');

    // Start initial heartbeat timer
    _resetHeartbeat();

    _channel.stream.listen(
      (data) {
        // Any incoming packet proves the connection is alive
        _resetHeartbeat();

        try {
          final event = jsonDecode(data as String) as Map<String, dynamic>;
          final String eventName = event['event'] ?? '';

          // Handle incoming server pings instantly
          if (eventName == 'pusher:ping') {
            _channel.sink.add(jsonEncode({'event': 'pusher:pong'}));
            return;
          }

          // Clean protocol noise out of normal logs
          if (eventName.startsWith('pusher_internal:') ||
              eventName == 'pusher:connection_established') {
            TrellisLogger.info('WebSocket protocol event: $eventName');
          } else {
            // TrellisLogger.wsMessage('updates', event);
          }

          _eventController.add(event);
        } catch (e) {
          TrellisLogger.error('Error parsing WebSocket message', e);
        }
      },
      onError: (error) {
        TrellisLogger.error('WebSocket error', error);
        TrellisLogger.wsConnection(url, false);
        _cancelHeartbeat();
      },
      onDone: () {
        TrellisLogger.warn('WebSocket connection closed');
        TrellisLogger.wsConnection(url, false);
        _cancelHeartbeat();
      },
    );
    TrellisLogger.wsConnection(url, true);
  }

  /// Reset the connection safety timer
  void _resetHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer(_pingInterval, _sendProactivePing);
  }

  /// Send a ping frame to keep Reverb satisfied
  void _sendProactivePing() {
    try {
      _channel.sink.add(jsonEncode({'event': 'pusher:ping'}));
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

  /// Subscribe to a specific channel
  void subscribe(String channel) {
    TrellisLogger.debug('Subscribing to WebSocket channel: $channel');
    _channel.sink.add(jsonEncode({
      'event': 'pusher:subscribe',
      'data': {'channel': channel},
    }));
  }

  /// Close the WebSocket connection
  void close() {
    TrellisLogger.info('Closing WebSocket connection');
    _cancelHeartbeat();
    _channel.sink.close();
    _eventController.close();
  }
}
