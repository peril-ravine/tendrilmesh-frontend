import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:tendrilmesh_shared/tendrilmesh_shared.dart';

class LogViewerService {
  final List<String> logLines = [];
  late final BroadcastChannel _logChannel;

  // 1. Create a StreamController to broadcast new lines to the UI
  final StreamController<String> _logStreamController =
      StreamController<String>.broadcast();

  // 2. Expose it as a public stream
  Stream<String> get onNewLog => _logStreamController.stream;

  void initialize() {
    TendrilMeshLogger.info('Starting ui log stream BroadcastChannel listener');

    // 1. Fetch initial diagnostic backlogs from internal storage cache
    final logData = TendrilMeshLogger.getLogs();
    for (var entry in logData) {
      _processLogMap(entry);
    }

    // 2. Attach clean message receiver hook directly into the dedicated port
    _logChannel = BroadcastChannel('tendrilmesh:logger_stream');
    _logChannel.onmessage = ((MessageEvent event) {
      final Object? jsData = event.data;
      if (jsData is JSObject) {
        // 1. Unpack into a generic map structure first
        final dynamic dartedData = jsData.dartify();

        if (dartedData is Map) {
          // 2. Structurally convert keys and values safely without a hard cast smash
          final logEntry = dartedData.cast<String, dynamic>();
          _processLogMap(logEntry);
        } else {
          print("!!! UI-LOGVIEWER - Log entry data is not a Map !!!!");
        }
      } else {
        print("!!! UI-LOGVIEWER - Log entry data is not a JSObject !!!!");
      }
    }).toJS;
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
        print("!!! UI-LOGVIEWER - Log entry parsing failed ${e} !!!!");
      }
    } else {
      print("!!! UI-LOGVIEWER - Timestamp empty !!!!");
    }

    final level = logEntry['level'] ?? '';
    final message = logEntry['message'] ?? '';
    appendLog('[$formattedTime] [$level] $message');
  }

  void appendLog(String newLine) {
    logLines.add(newLine);
    if (logLines.length > 5000) logLines.removeAt(0);

    // 3. Fire the stream event so the UI knows to update!
    _logStreamController.add(newLine);
  }
}
