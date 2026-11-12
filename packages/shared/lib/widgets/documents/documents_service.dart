import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Backs the dashboard "Documents" widget: practitioner uploads and
/// manages client documents via /api/booking/admin/documents.
class DocumentsService {
  List<Map<String, dynamic>> documents = [];
  List<Map<String, dynamic>> providers = [];
  List<Map<String, dynamic>> clients = [];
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
        documents = [];
        clients = [];
        return;
      }
      final pid = providerId!;
      clients = [
        for (final c in (await api.getJson('/booking/admin/clients?provider_id=$pid'))['clients'] as List? ?? const [])
          if (c is Map) c.cast<String, dynamic>(),
      ];
      final query = clientFilterId != null ? '&client_user_id=$clientFilterId' : '';
      documents = [
        for (final d in (await api.getJson('/booking/admin/documents?provider_id=$pid$query'))['documents'] as List? ?? const [])
          if (d is Map) d.cast<String, dynamic>(),
      ];
    } catch (e) {
      error = 'Failed to load documents';
      TrellisLogger.error('DocumentsService.refresh failed', e);
    } finally {
      loading = false;
      _notify();
    }
  }

  void setClientFilter(int? clientId) {
    clientFilterId = clientId;
    refresh();
  }

  Future<bool> upload({
    required File file,
    required String title,
    int? clientUserId,
    required bool sharedWithClient,
  }) async {
    try {
      final api = locator.get<ApiClient>();
      await api.uploadFile('/booking/admin/documents', file, 'file', fields: {
        'provider_id': '${providerId ?? 0}',
        'title': title,
        if (clientUserId != null) 'client_user_id': '$clientUserId',
        if (sharedWithClient) 'shared_with_client': '1',
      });
      return true;
    } catch (e) {
      TrellisLogger.error('document upload failed', e);
      return false;
    }
  }

  Future<bool> setShared(int id, bool shared) async {
    try {
      await locator.get<ApiClient>().putJson('/booking/admin/documents/$id',
          body: {'shared_with_client': shared});
      return true;
    } catch (e) {
      TrellisLogger.error('document share update failed', e);
      return false;
    }
  }

  Future<bool> delete(int id) async {
    try {
      await locator.get<ApiClient>().delete('/booking/admin/documents/$id');
      return true;
    } catch (e) {
      TrellisLogger.error('document delete failed', e);
      return false;
    }
  }

  /// Authenticated download → browser save dialog.
  Future<void> download(Map<String, dynamic> doc) async {
    final api = locator.get<ApiClient>();
    final token = api.token;
    if (token == null) return;
    final resp = await window.fetch(
      '${api.baseUrl}/booking/documents/${doc['id']}/download'.toJS,
      RequestInit(
        method: 'GET',
        headers: {'Authorization': 'Bearer $token'}.jsify() as JSObject,
      ),
    ).toDart;
    if (!resp.ok) throw Exception('download failed');
    final blob = await resp.blob().toDart;
    final url = URL.createObjectURL(blob);
    final a = document.createElement('a') as HTMLAnchorElement
      ..href = url
      ..download = doc['filename'] as String? ?? 'document';
    document.body?.appendChild(a);
    a.click();
    a.remove();
    URL.revokeObjectURL(url);
  }
}
