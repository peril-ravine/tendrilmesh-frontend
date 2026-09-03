import 'package:trellis_shared/trellis_shared.dart';

/// Website Traffic Analytics Service (Phase 1.5 admin analytics API).
///
/// Summary/pages/referrers all accept a `?days=` window. baseUrl includes
/// `/api`, so paths are `/admin/analytics/...`.
class WebsiteTrafficAnalyticsService {
  late final ApiClient _apiClient;

  WebsiteTrafficAnalyticsService() {
    _apiClient = locator.get<ApiClient>();
  }

  void initialize() {
    TrellisLogger.info('Initializing Website Traffic Analytics Service...');
  }

  /// Summary: pageviews, unique_sessions, top_pages (last [days] days).
  Future<Map<String, dynamic>> getSummary({int days = 7}) async {
    return _apiClient.getJson('/admin/analytics/summary?days=$days');
  }

  /// Per-page breakdown (last [days] days).
  Future<List<Map<String, dynamic>>> getPages({int days = 30}) async {
    final data = await _apiClient.getJson('/admin/analytics/pages?days=$days');
    final raw = data['pages'];
    return raw is List
        ? raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
        : <Map<String, dynamic>>[];
  }

  /// Traffic sources / referrers (last [days] days).
  Future<List<Map<String, dynamic>>> getReferrers({int days = 30}) async {
    final data =
        await _apiClient.getJson('/admin/analytics/referrers?days=$days');
    final raw = data['referrers'];
    return raw is List
        ? raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
        : <Map<String, dynamic>>[];
  }
}
