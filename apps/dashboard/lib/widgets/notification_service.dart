import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart' show BroadcastChannel;
import 'dart:js_interop';

class NotificationService {
  final orchestratorChannel = BroadcastChannel('trellis:canvas_orchestration');

  void announce(String message) {
    // Explicitly use String for the Map keys so .jsify() can translate it to a JS Object

    orchestratorChannel.postMessage(Map<String, Object?>.from(
        {'action': 'notification', 'message': message}).jsify());
  }
}
