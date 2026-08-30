import 'dart:async';
import 'dart:convert';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

class ServerLogViewerService {
  final List<String> logLines = [];
  StreamSubscription<Map<String, dynamic>>? _sub;

  void initialize() {
    TrellisLogger.info('Initializing Server Log Viewer Service...');
    
    // 1. Fetch history from Cascade's API route first, then trigger socket binding
    _backfillHistoricalLogs().then((_) {
      _connectLiveStream();
    });
  }

  /// Request the historical backfill from the Laravel API endpoint
  Future<void> _backfillHistoricalLogs() async {
    try {
      TrellisLogger.debug('Fetching historical server logs from API...');
      
      // Pull the configured ApiClient out of your global container setup
      final apiClient = locator.get<ApiClient>();
      
      // Hit the protected dashboard logs endpoint (returns a String body directly)
      final String responseBody = await apiClient.get('/dashboard/logs');
      
      if (responseBody.isNotEmpty) {
        final dynamic decoded = jsonDecode(responseBody);
        
        // Expecting an array list of log objects back from DashboardController
        if (decoded is List) {
          TrellisLogger.info('Received ${decoded.length} historical logs from backend.');
          
          for (var item in decoded) {
            if (item is Map<String, dynamic>) {
              final timestamp = item['timestamp'] ?? '';
              final level = item['level'] ?? 'INFO';
              final message = item['message'] ?? '';
              
              // Direct internal insertion
              logLines.add('[$timestamp] [${level.toUpperCase()}] $message');
            }
          }
          
          // Cap long log lists cleanly to your max limit parameters
          if (logLines.length > 200) {
            logLines.removeRange(0, logLines.length - 200);
          }
          
          // Notify the renderer to batch-draw the whole container instantly
          window.dispatchEvent(MessageEvent('message'));
        }
      } else {
        TrellisLogger.warn('Backend returned an empty log history string.');
      }
    } catch (e) {
      TrellisLogger.error('Failed to backfill historical server logs via API endpoint: $e');
    }
  }

  /// Bind the real-time event listener down to the shared infrastructure
  void _connectLiveStream() {
    try {
      TrellisLogger.info('Attaching service to shared WebSocket client for live updates...');
      final wsClient = locator.get<WebSocketClient>();

      wsClient.subscribe('server-logs');

      _sub = wsClient.configUpdates.listen((Map<String, dynamic> eventPayload) {
        final String eventName = eventPayload['event'] ?? '';

        if (eventName == 'log-emitted' && eventPayload.containsKey('data')) {
          try {
            final rawData = eventPayload['data'];
            final Map<String, dynamic> decodedData = rawData is String
                ? jsonDecode(rawData) as Map<String, dynamic>
                : rawData as Map<String, dynamic>;

            // Pull the custom log details out of the event wrapper
            final logMap = decodedData['logData'] ?? decodedData;
            if (logMap is Map<String, dynamic>) {
              _processLogMap(logMap);
            }
          } catch (e) {
            TrellisLogger.error('Failed parsing Reverb payload contents: $e');
          }
        } 
        // Fallback for flat development payloads
        else if (eventPayload['type'] == 'log-entry' || eventPayload.containsKey('message')) {
          _processLogMap(eventPayload);
        }
      }, onError: (error) {
        TrellisLogger.error('Error in live Server Log stream socket subscription: $error');
      });
    } catch (e) {
      TrellisLogger.error('Failed to register real-time tracking socket listener: $e');
    }
  }

  void _processLogMap(Map<String, dynamic> logEntry) {
    final rawTimestamp = logEntry['timestamp'] ?? '';
    String formattedTime = rawTimestamp;

    if (rawTimestamp.isNotEmpty) {
      try {
        // 1. Parse the ISO-8601 string into a local DateTime object
        final DateTime dt = DateTime.parse(rawTimestamp).toLocal();

        // 2. Pad zero integers manually for a clean layout (HH:mm:ss)
        final hour = dt.hour.toString().padLeft(2, '0');
        final minute = dt.minute.toString().padLeft(2, '0');
        final second = dt.second.toString().padLeft(2, '0');
        
        formattedTime = '$hour:$minute:$second';
        // Or if you want the full date: '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} $hour:$minute:$second'
      } catch (e) {
        // Fallback to the raw string if parsing fails
      }
    }

    final level = logEntry['level'] ?? '';
    final message = logEntry['message'] ?? '';
    appendLog('[$formattedTime] [$level] $message');
  }

  void appendLog(String newLine) {
    logLines.add(newLine);
    if (logLines.length > 200) logLines.removeAt(0);
    
    // Fire event layout change notify handler
    window.dispatchEvent(MessageEvent('message'));
  }

  void dispose() {
    _sub?.cancel();
  }
}