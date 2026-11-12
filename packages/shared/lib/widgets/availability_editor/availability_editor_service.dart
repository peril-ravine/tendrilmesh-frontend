import 'package:trellis_shared/trellis_shared.dart';

/// Backs the dashboard "Availability" widget: manage a provider's
/// booking blocks (recurring weekly rules + one-off dates, open/off)
/// via /api/booking/admin/blocks.
class AvailabilityEditorService {
  List<Map<String, dynamic>> blocks = [];
  List<Map<String, dynamic>> providers = [];
  List<Map<String, dynamic>> services = [];
  int? providerId;
  String error = '';
  bool loading = false;

  final List<void Function()> _listeners = [];

  void addListener(void Function() listener) => _listeners.add(listener);

  void _notify() {
    for (final l in List.of(_listeners)) {
      l();
    }
  }

  Future<void> refresh() async {
    loading = true;
    error = '';
    _notify();
    try {
      final api = locator.get<ApiClient>();
      providers = [
        for (final p in await api.getJsonList('/booking/admin/providers'))
          if (p is Map) p.cast<String, dynamic>(),
      ];
      providerId ??= providers.isEmpty ? null : (providers.first['id'] as num?)?.toInt();
      if (providerId == null) {
        blocks = [];
        services = [];
        return;
      }
      final pid = providerId!;
      blocks = [
        for (final b in await api.getJsonList('/booking/admin/blocks?provider_id=$pid'))
          if (b is Map) b.cast<String, dynamic>(),
      ];
      services = [
        for (final s in await api.getJsonList('/booking/admin/services?provider_id=$pid'))
          if (s is Map) s.cast<String, dynamic>(),
      ];
    } catch (e) {
      error = 'Failed to load availability';
      TrellisLogger.error('AvailabilityEditorService.refresh failed', e);
    } finally {
      loading = false;
      _notify();
    }
  }

  Future<bool> createBlock({
    required String kind, // 'open' | 'off'
    required String scheduleType, // 'weekly' | 'date'
    int? weekday, // 0=Sun..6=Sat for weekly
    String? date, // YYYY-MM-DD for one-off
    required int startMin,
    required int endMin,
    int? serviceId,
  }) async {
    try {
      await locator.get<ApiClient>().postJson('/booking/admin/blocks', body: {
        'provider_id': providerId,
        'kind': kind,
        'service_id': serviceId,
        'weekday': scheduleType == 'weekly' ? weekday : null,
        'date': scheduleType == 'date' ? date : null,
        'start_min': startMin,
        'end_min': endMin,
      });
      return true;
    } catch (e) {
      TrellisLogger.error('block create failed', e);
      return false;
    }
  }

  Future<bool> deleteBlock(int id) async {
    try {
      await locator.get<ApiClient>().delete('/booking/admin/blocks/$id');
      return true;
    } catch (e) {
      TrellisLogger.error('block delete failed', e);
      return false;
    }
  }

  Future<bool> toggleActive(Map<String, dynamic> block) async {
    try {
      await locator.get<ApiClient>().putJson('/booking/admin/blocks/${block['id']}',
          body: {'active': block['active'] == 1 || block['active'] == true ? 0 : 1});
      return true;
    } catch (e) {
      TrellisLogger.error('block toggle failed', e);
      return false;
    }
  }
}
