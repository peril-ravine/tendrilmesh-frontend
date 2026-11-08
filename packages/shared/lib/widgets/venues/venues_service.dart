import 'package:trellis_shared/trellis_shared.dart';

/// Backs the dashboard "Venues" widget: venue CRUD via /admin/venues.
class VenuesService {
  List<Map<String, dynamic>> venues = [];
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
      final data = await api.getJson('/admin/venues?per_page=200'
          '${search.isEmpty ? '' : '&search=${Uri.encodeQueryComponent(search)}'}');
      final raw = data['data'];
      venues = raw is List
          ? [
              for (final v in raw)
                if (v is Map) v.cast<String, dynamic>(),
            ]
          : const [];
      total = (data['total'] as num?)?.toInt() ?? venues.length;
    } catch (e) {
      error = 'Failed to load venues';
      TrellisLogger.error('VenuesService.refresh failed', e);
    }
    _notify();
  }

  Future<bool> create(Map<String, dynamic> fields) async {
    try {
      await locator
          .get<ApiClient>()
          .postJson('/admin/venues', body: fields);
      return true;
    } catch (e) {
      TrellisLogger.error('venue create failed', e);
      return false;
    }
  }

  Future<bool> update(int id, Map<String, dynamic> fields) async {
    try {
      await locator
          .get<ApiClient>()
          .putJson('/admin/venues/$id', body: fields);
      return true;
    } catch (e) {
      TrellisLogger.error('venue update failed', e);
      return false;
    }
  }

  Future<bool> remove(int id) async {
    try {
      await locator.get<ApiClient>().delete('/admin/venues/$id');
      return true;
    } catch (e) {
      TrellisLogger.error('venue delete failed', e);
      return false;
    }
  }
}
