import 'package:trellis_shared/trellis_shared.dart';

/// Backs the dashboard "Booking Manager" widget: lists a provider's
/// appointments and lets the practitioner update status via
/// /api/booking/admin/*.
class BookingManagerService {
  List<Map<String, dynamic>> appointments = [];
  List<Map<String, dynamic>> providers = [];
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
        appointments = [];
        return;
      }
      final data = await api.getJson(
          '/booking/admin/calendar?provider_id=$providerId&limit=200');
      appointments = [
        for (final a in (data['appointments'] as List? ?? const []))
          if (a is Map) a.cast<String, dynamic>(),
      ]..sort((a, b) =>
          (a['starts_at'] as String? ?? '')
              .compareTo(b['starts_at'] as String? ?? ''));
    } catch (e) {
      error = 'Failed to load appointments';
      TrellisLogger.error('BookingManagerService.refresh failed', e);
    } finally {
      loading = false;
      _notify();
    }
  }

  Future<bool> setStatus(int appointmentId, String status) async {
    try {
      await locator.get<ApiClient>().patchJson(
          '/booking/admin/appointments/$appointmentId',
          body: {'status': status});
      return true;
    } catch (e) {
      TrellisLogger.error('booking status update failed', e);
      return false;
    }
  }
}
