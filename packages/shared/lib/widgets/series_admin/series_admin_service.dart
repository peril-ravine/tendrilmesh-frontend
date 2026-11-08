import 'package:trellis_shared/trellis_shared.dart';

/// Backs the dashboard "Series" widget: series CRUD via /admin/series.
class SeriesAdminService {
  List<Map<String, dynamic>> series = [];
  int total = 0;
  String search = '';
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
      final data = await api.getJson('/admin/series?per_page=200'
          '${search.isEmpty ? '' : '&search=${Uri.encodeQueryComponent(search)}'}');
      final raw = data['data'];
      series = raw is List
          ? [
              for (final s in raw)
                if (s is Map) s.cast<String, dynamic>(),
            ]
          : const [];
      total = (data['total'] as num?)?.toInt() ?? series.length;
    } catch (e) {
      error = 'Failed to load series';
      TrellisLogger.error('SeriesAdminService.refresh failed', e);
    }
    _notify();
  }

  Future<bool> save(Map<String, dynamic> fields, int? id) async {
    try {
      final api = locator.get<ApiClient>();
      if (id == null) {
        await api.postJson('/admin/series', body: fields);
      } else {
        await api.putJson('/admin/series/$id', body: fields);
      }
      return true;
    } catch (e) {
      TrellisLogger.error('series save failed', e);
      return false;
    }
  }

  Future<bool> remove(int id) async {
    try {
      await locator.get<ApiClient>().delete('/admin/series/$id');
      return true;
    } catch (e) {
      TrellisLogger.error('series delete failed', e);
      return false;
    }
  }
}
