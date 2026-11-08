import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Backs the dashboard "Messages" widget: contact-form inbox, comment
/// moderation, newsletter subscribers, and the fan registry — all
/// admin-gated node endpoints.
class MessagesService {
  List<Map<String, dynamic>> messages = [];
  List<Map<String, dynamic>> comments = [];
  List<Map<String, dynamic>> subscribers = [];
  List<Map<String, dynamic>> fans = [];
  List<Map<String, dynamic>> fanGroups = [];
  int messagesTotal = 0;
  int commentsTotal = 0;
  String statusFilter = 'new';
  String commentFilter = 'pending';
  String fanSearch = '';
  String? error;

  Future<void> refresh() async {
    error = null;
    try {
      final api = locator.get<ApiClient>();
      final results = await Future.wait([
        api.getJson('/admin/messages?status=$statusFilter&per_page=100'),
        api.getJson('/admin/comments?status=$commentFilter&per_page=100'),
        api.getJson('/admin/newsletter-subscribers'),
        api.getJson('/admin/fans?per_page=100'
            '${fanSearch.isEmpty ? '' : '&search=${Uri.encodeQueryComponent(fanSearch)}'}'),
        api.getJson('/admin/fan-groups?per_page=100'),
      ]);
      final msgData = results[0];
      messages = [
        for (final m in (msgData['data'] as List? ?? const []))
          if (m is Map) m.cast<String, dynamic>(),
      ];
      messagesTotal = (msgData['total'] as num?)?.toInt() ?? messages.length;

      final comData = results[1];
      comments = [
        for (final c in (comData['data'] as List? ?? const []))
          if (c is Map) c.cast<String, dynamic>(),
      ];
      commentsTotal =
          (comData['total'] as num?)?.toInt() ?? comments.length;

      subscribers = [
        for (final s in (results[2]['subscribers'] as List? ?? const []))
          if (s is Map) s.cast<String, dynamic>(),
      ];

      final fanData = results[3];
      fans = [
        for (final f in (fanData['data'] as List? ?? const []))
          if (f is Map) f.cast<String, dynamic>(),
      ];

      final groupData = results[4];
      fanGroups = [
        for (final g in (groupData['data'] as List? ?? const []))
          if (g is Map) g.cast<String, dynamic>(),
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
      _fail('setMessageStatus', e);
    }
  }

  Future<void> setCommentStatus(int id, String status) async {
    try {
      final api = locator.get<ApiClient>();
      await api.putJson('/admin/comments/$id/status',
          body: {'status': status});
      await refresh();
    } catch (e) {
      _fail('setCommentStatus', e);
    }
  }

  Future<void> deleteComment(int id) async {
    try {
      final api = locator.get<ApiClient>();
      await api.delete('/admin/comments/$id');
      await refresh();
    } catch (e) {
      _fail('deleteComment', e);
    }
  }

  Future<void> setFanSubscribed(int id, bool subscribed) async {
    try {
      final api = locator.get<ApiClient>();
      await api.putJson('/admin/fans/$id',
          body: {'is_subscribed': subscribed});
      await refresh();
    } catch (e) {
      _fail('setFanSubscribed', e);
    }
  }

  Future<void> deleteFan(int id) async {
    try {
      final api = locator.get<ApiClient>();
      await api.delete('/admin/fans/$id');
      await refresh();
    } catch (e) {
      _fail('deleteFan', e);
    }
  }

  Future<void> createFanGroup(Map<String, dynamic> fields) async {
    try {
      final api = locator.get<ApiClient>();
      await api.postJson('/admin/fan-groups', body: fields);
      await refresh();
    } catch (e) {
      _fail('createFanGroup', e);
    }
  }

  Future<void> updateFanGroup(int id, Map<String, dynamic> fields) async {
    try {
      final api = locator.get<ApiClient>();
      await api.putJson('/admin/fan-groups/$id', body: fields);
      await refresh();
    } catch (e) {
      _fail('updateFanGroup', e);
    }
  }

  Future<void> deleteFanGroup(int id) async {
    try {
      final api = locator.get<ApiClient>();
      await api.delete('/admin/fan-groups/$id');
      await refresh();
    } catch (e) {
      _fail('deleteFanGroup', e);
    }
  }

  void _fail(String op, Object e) {
    error = e.toString();
    TrellisLogger.error('MessagesService.$op failed', e);
    window.dispatchEvent(MessageEvent('message'));
  }
}
