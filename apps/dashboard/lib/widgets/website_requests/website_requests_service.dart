import 'package:trellis_shared/trellis_shared.dart';

/// Website Requests Service (Phase 2 — wizard lead review).
///
/// Wraps the admin website-request review API. Requests come in from the public
/// "Build a Website" wizard (`POST /wizard/submit`); an admin reviews them here
/// and approves (which provisions a `Website` editable in the Site Configurator)
/// or rejects. baseUrl includes `/api`, so paths are `/admin/website-requests`.
class WebsiteRequestsService {
  late final ApiClient _apiClient;

  WebsiteRequestsService() {
    _apiClient = locator.get<ApiClient>();
  }

  void initialize() {
    TrellisLogger.info('Initializing Website Requests Service...');
  }

  /// Website requests filtered by status (`pending`/`provisioned`/`rejected`/
  /// `all`). Unwraps the Laravel paginator `data`.
  Future<List<Map<String, dynamic>>> getRequests({
    String status = 'pending',
    int perPage = 20,
  }) async {
    final data = await _apiClient.getJson(
        '/admin/website-requests?status=$status&per_page=$perPage');
    final rows = data['data'];
    if (rows is List) {
      return rows
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
    }
    return <Map<String, dynamic>>[];
  }

  /// Approve a request, provisioning a website at [domain]. Returns the created
  /// website payload.
  Future<Map<String, dynamic>> approve(int id, String domain,
      {String? notes}) {
    return _apiClient.putJson('/admin/website-requests/$id/approve', body: {
      'domain': domain,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
  }

  /// Reject a request with an optional note.
  Future<void> reject(int id, {String? notes}) async {
    await _apiClient.put('/admin/website-requests/$id/reject', body: {
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
  }
}
