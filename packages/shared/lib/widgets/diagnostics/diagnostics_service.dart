import 'package:trellis_shared/trellis_shared.dart';

/// Diagnostics Service — runs the node's live health-check battery via
/// `GET /admin/diagnostics` (admin only) for the diagnostics widget.
class DiagnosticsService {
  late final ApiClient _apiClient;

  DiagnosticsService() {
    _apiClient = locator.get<ApiClient>();
  }

  /// Returns the decoded diagnostics payload: `{ran_at, node, checks, summary}`.
  Future<Map<String, dynamic>?> run() async {
    return _apiClient.getJson('/admin/diagnostics');
  }
}
