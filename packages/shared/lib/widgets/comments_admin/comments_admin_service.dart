import 'package:trellis_shared/trellis_shared.dart';

/// Backs the dashboard "Comments" widget: comment moderation via
/// /admin/comments (list + status + delete).
class CommentsAdminService {
  List<Map<String, dynamic>> comments = [];
  int total = 0;
  String statusFilter = 'pending';
  String error = '';

  final List<void Function()> _listeners = [];

  void addListener(void Function() listener) => _listeners.add(listener);

  void _notify() {
    for (final l in List.of(_listeners)) {
      l();
    }
  }

  Future<void> refresh() async {
    error = '';
    try {
      final api = locator.get<ApiClient>();
      final statusParam = statusFilter == 'all' ? '' : '&status=$statusFilter';
      final data = await api.getJson(
          '/admin/comments?per_page=100$statusParam');
      final raw = data['data'];
      comments = raw is List
          ? [
              for (final c in raw)
                if (c is Map) c.cast<String, dynamic>(),
            ]
          : const [];
      total = (data['total'] as num?)?.toInt() ?? comments.length;
    } catch (e) {
      error = 'Failed to load comments';
      TrellisLogger.error('CommentsAdminService.refresh failed', e);
    }
    _notify();
  }

  Future<bool> setStatus(int id, String status) async {
    try {
      await locator
          .get<ApiClient>()
          .putJson('/admin/comments/$id/status', body: {'status': status});
      return true;
    } catch (e) {
      TrellisLogger.error('comment status failed', e);
      return false;
    }
  }

  Future<bool> remove(int id) async {
    try {
      await locator.get<ApiClient>().delete('/admin/comments/$id');
      return true;
    } catch (e) {
      TrellisLogger.error('comment delete failed', e);
      return false;
    }
  }
}
