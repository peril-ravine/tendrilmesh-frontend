import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Backs the dashboard "Messages" widget: contact-form inbox plus
/// newsletter subscriber list, both admin-gated node endpoints.
class MessagesService {
  List<Map<String, dynamic>> messages = [];
  List<Map<String, dynamic>> subscribers = [];
  int messagesTotal = 0;
  String statusFilter = 'new';
  String? error;

  Future<void> refresh() async {
    error = null;
    try {
      final api = locator.get<ApiClient>();
      final results = await Future.wait([
        api.getJson('/admin/messages?status=$statusFilter&per_page=100'),
        api.getJson('/admin/newsletter-subscribers'),
      ]);
      final msgData = results[0];
      messages = [
        for (final m in (msgData['data'] as List? ?? const []))
          if (m is Map) m.cast<String, dynamic>(),
      ];
      messagesTotal = (msgData['total'] as num?)?.toInt() ?? messages.length;
      subscribers = [
        for (final s in (results[1]['subscribers'] as List? ?? const []))
          if (s is Map) s.cast<String, dynamic>(),
      ];
    } catch (e) {
      error = e.toString();
      TrellisLogger.error('MessagesService.refresh failed', e);
    }
    window.dispatchEvent(MessageEvent('message'));
  }

  Future<void> setMessageStatus(int id, String status) async {
    try {
      final api = locator.get<ApiClient>();
      await api.putJson('/admin/messages/$id/status', body: {'status': status});
      await refresh();
    } catch (e) {
      error = e.toString();
      TrellisLogger.error('MessagesService.setMessageStatus failed', e);
      window.dispatchEvent(MessageEvent('message'));
    }
  }
}
