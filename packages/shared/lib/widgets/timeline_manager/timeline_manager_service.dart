import 'package:trellis_shared/trellis_shared.dart';

/// Backs the dashboard "Timeline" widget: CRUD for timeline entries via
/// /admin/timeline-entries.
class TimelineManagerService {
  List<Map<String, dynamic>> entries = [];
  String statusFilter = '';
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
      final data = await api.getJson('/admin/timeline-entries?per_page=200'
          '${statusFilter.isEmpty ? '' : '&status=$statusFilter'}');
      final raw = data['data'];
      entries = raw is List
          ? [
              for (final e in raw)
                if (e is Map) e.cast<String, dynamic>(),
            ]
          : const [];
    } catch (e) {
      error = 'Failed to load timeline entries';
      TrellisLogger.error('TimelineManagerService.refresh failed', e);
    }
    _notify();
  }

  Future<bool> create(Map<String, dynamic> fields) async {
    try {
      await locator
          .get<ApiClient>()
          .postJson('/admin/timeline-entries', body: fields);
      return true;
    } catch (e) {
      TrellisLogger.error('timeline create failed', e);
      return false;
    }
  }

  Future<bool> update(int id, Map<String, dynamic> fields) async {
    try {
      await locator
          .get<ApiClient>()
          .putJson('/admin/timeline-entries/$id', body: fields);
      return true;
    } catch (e) {
      TrellisLogger.error('timeline update failed', e);
      return false;
    }
  }

  Future<bool> remove(int id) async {
    try {
      await locator.get<ApiClient>().delete('/admin/timeline-entries/$id');
      return true;
    } catch (e) {
      TrellisLogger.error('timeline delete failed', e);
      return false;
    }
  }
}
