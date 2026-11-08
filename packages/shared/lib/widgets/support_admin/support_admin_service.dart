import 'package:trellis_shared/trellis_shared.dart';

/// Backs the dashboard "Support" widget: cross-node ticket triage.
/// Prefers /admin/support/tickets (trellis-control), falls back to the
/// node-local /support/tickets endpoint for admin actors.
class SupportAdminService {
  List<Map<String, dynamic>> tickets = [];
  Map<String, dynamic> summary = {};
  int total = 0;
  String statusFilter = 'open';
  String error = '';

  final List<void Function()> _listeners = [];

  void addListener(void Function() listener) => _listeners.add(listener);

  void _notify() {
    for (final l in List.of(_listeners)) {
      l();
    }
  }

  void setStatusFilter(String status) {
    statusFilter = status;
    _notify();
  }

  Future<void> refresh() async {
    error = '';
    try {
      final api = locator.get<ApiClient>();
      final statusParam =
          statusFilter == 'all' ? '' : '&status=$statusFilter';
      Map<String, dynamic> data;
      try {
        data = await api.getJson(
            '/admin/support/tickets?per_page=100$statusParam');
      } catch (_) {
        data = await api.getJson('/support/tickets?per_page=100$statusParam');
      }
      final raw = data['data'];
      tickets = raw is List
          ? [
              for (final t in raw)
                if (t is Map) t.cast<String, dynamic>(),
            ]
          : const [];
      total = (data['total'] as num?)?.toInt() ?? tickets.length;
      final s = data['summary'];
      summary = s is Map ? s.cast<String, dynamic>() : {};
    } catch (e) {
      error = 'Failed to load tickets';
      TrellisLogger.error('SupportAdminService.refresh failed', e);
    }
    _notify();
  }

  Future<bool> setStatus(int id, String status) async {
    try {
      final api = locator.get<ApiClient>();
      try {
        await api.putJson('/admin/support/tickets/$id',
            body: {'status': status});
      } catch (_) {
        await api.putJson('/support/tickets/$id',
            body: {'status': status});
      }
      return true;
    } catch (e) {
      TrellisLogger.error('ticket status failed', e);
      return false;
    }
  }
}
