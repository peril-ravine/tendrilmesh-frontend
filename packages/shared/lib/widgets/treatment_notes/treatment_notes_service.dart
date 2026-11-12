import 'package:trellis_shared/trellis_shared.dart';

/// Backs the dashboard "Treatment Notes" widget: practitioner-authored
/// session notes via /api/booking/admin/notes. Notes default to
/// practitioner-only visibility; 'client_summary' shares with the client.
class TreatmentNotesService {
  List<Map<String, dynamic>> notes = [];
  List<Map<String, dynamic>> providers = [];
  List<Map<String, dynamic>> clients = [];
  List<Map<String, dynamic>> appointments = [];
  int? providerId;
  int? clientFilterId;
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
        notes = [];
        clients = [];
        appointments = [];
        return;
      }
      final pid = providerId!;
      clients = [
        for (final c in (await api.getJson('/booking/admin/clients?provider_id=$pid'))['clients'] as List? ?? const [])
          if (c is Map) c.cast<String, dynamic>(),
      ];
      appointments = [
        for (final a in (await api.getJson('/booking/admin/calendar?provider_id=$pid&limit=200'))['appointments'] as List? ?? const [])
          if (a is Map) a.cast<String, dynamic>(),
      ];
      final query = clientFilterId != null ? '&client_user_id=$clientFilterId' : '';
      notes = [
        for (final n in (await api.getJson('/booking/admin/notes?provider_id=$pid$query'))['notes'] as List? ?? const [])
          if (n is Map) n.cast<String, dynamic>(),
      ];
    } catch (e) {
      error = 'Failed to load treatment notes';
      TrellisLogger.error('TreatmentNotesService.refresh failed', e);
    } finally {
      loading = false;
      _notify();
    }
  }

  void setClientFilter(int? clientId) {
    clientFilterId = clientId;
    refresh();
  }

  Future<bool> createNote({
    required int clientUserId,
    int? appointmentId,
    required String body,
    required String visibility,
  }) async {
    try {
      await locator.get<ApiClient>().postJson('/booking/admin/notes', body: {
        'provider_id': providerId,
        'client_user_id': clientUserId,
        'appointment_id': appointmentId,
        'body': body,
        'visibility': visibility,
      });
      return true;
    } catch (e) {
      TrellisLogger.error('treatment note create failed', e);
      return false;
    }
  }

  Future<bool> updateNote(int id,
      {String? body, String? visibility, int? appointmentId}) async {
    try {
      await locator.get<ApiClient>().putJson('/booking/admin/notes/$id', body: {
        if (body != null) 'body': body,
        if (visibility != null) 'visibility': visibility,
        if (appointmentId != null) 'appointment_id': appointmentId,
      });
      return true;
    } catch (e) {
      TrellisLogger.error('treatment note update failed', e);
      return false;
    }
  }

  Future<bool> deleteNote(int id) async {
    try {
      await locator.get<ApiClient>().delete('/booking/admin/notes/$id');
      return true;
    } catch (e) {
      TrellisLogger.error('treatment note delete failed', e);
      return false;
    }
  }
}
