import 'package:trellis_shared/trellis_shared.dart';

/// Node Monitor Service (Phase 3.1 / 3.5 — P2P network administration).
///
/// Wraps the admin node-monitoring API. baseUrl includes `/api`, so paths are
/// `/admin/nodes/...`. All endpoints require an admin session (403 otherwise).
class NodeMonitorService {
  late final ApiClient _apiClient;

  NodeMonitorService() {
    _apiClient = locator.get<ApiClient>();
  }

  void initialize() {
    TrellisLogger.info('Initializing Node Monitor Service...');
  }

  /// Known nodes with status/reputation/tier/region + self info.
  /// Returns `{nodes: [...], total, self: {host, uptime_seconds}}`.
  Future<Map<String, dynamic>> getNodes() =>
      _apiClient.getJson('/admin/nodes');

  /// Network-wide metrics summary (node counts, reputation distribution,
  /// trust relationship totals).
  Future<Map<String, dynamic>> getSummary() =>
      _apiClient.getJson('/admin/nodes/metrics/summary');

  /// Topology graph: `{nodes: [...], edges: [...]}` where edges are active
  /// trust relationships.
  Future<Map<String, dynamic>> getTopology() =>
      _apiClient.getJson('/admin/nodes/topology');

  /// Reputation histogram bucketed by 10s: `{histogram: {"0-10": n, ...}}`.
  Future<Map<String, dynamic>> getReputationHistogram() =>
      _apiClient.getJson('/admin/nodes/reputation-histogram');

  /// Detailed metrics for one node.
  Future<Map<String, dynamic>> getNodeMetrics(String id) =>
      _apiClient.getJson('/admin/nodes/$id/metrics');
}
