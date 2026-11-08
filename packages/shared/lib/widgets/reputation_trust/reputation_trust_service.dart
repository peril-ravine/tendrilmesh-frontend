import 'package:trellis_shared/trellis_shared.dart';

/// Reputation & Trust Service (Phase 3.3 / 3.5).
///
/// Wraps the reputation scoring + P2P trust-relationship API. baseUrl includes
/// `/api`, so paths are `/reputation/...` and `/trust/...`. Establishing trust
/// requires reputation >= 10.0 for both peers (enforced server-side → 403).
class ReputationTrustService {
  late final ApiClient _apiClient;
  late final AuthService _authService;

  ReputationTrustService() {
    _apiClient = locator.get<ApiClient>();
    _authService = locator.get<AuthService>();
  }

  void initialize() {
    TrellisLogger.info('Initializing Reputation & Trust Service...');
  }

  /// The authenticated user's id, or null if unknown.
  int? get currentUserId {
    final raw = _authService.currentUser?['id'];
    if (raw is int) return raw;
    if (raw is String) return int.tryParse(raw);
    if (raw is num) return raw.toInt();
    return null;
  }

  // --- Reputation ---

  /// Current reputation score + access tier + activity stats for a user.
  Future<Map<String, dynamic>> getReputation(int userId) =>
      _apiClient.getJson('/reputation/$userId');

  /// Paginated reputation history (own history, or any if admin).
  Future<List<Map<String, dynamic>>> getHistory(int userId,
      {int perPage = 20}) async {
    final data =
        await _apiClient.getJson('/reputation/$userId/history?per_page=$perPage');
    final rows = data['data'];
    if (rows is List) {
      return rows
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
    }
    return <Map<String, dynamic>>[];
  }

  /// Generate a fresh signed reputation token for the current user.
  Future<Map<String, dynamic>> generateToken() =>
      _apiClient.getJson('/reputation/token');

  // --- Trust ---

  /// The current user's trust relationships (active by default).
  Future<List<Map<String, dynamic>>> getRelationships(
      {String status = 'active'}) async {
    final data =
        await _apiClient.getJson('/trust/relationships?status=$status');
    final rows = data['data'];
    if (rows is List) {
      return rows
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
    }
    return <Map<String, dynamic>>[];
  }

  /// Establish a mutual trust relationship. Requires the peer's reputation
  /// token (which the peer generates via [generateToken]).
  Future<Map<String, dynamic>> establishTrust(
          int peerId, String peerReputationToken) =>
      _apiClient.postJson('/trust/establish', body: {
        'peer_id': peerId,
        'peer_reputation_token': peerReputationToken,
      });

  /// Verify a trust proof by its signature fields.
  Future<Map<String, dynamic>> verifyProof(Map<String, dynamic> proof) =>
      _apiClient.postJson('/trust/verify', body: proof);

  /// Revoke a trust relationship by id.
  Future<void> revokeTrust(int relationshipId) async {
    await _apiClient.delete('/trust/$relationshipId');
  }

  // --- Mesh (node-level) trust ---

  /// Node monitor payload: self + gossip-discovered peers, each with
  /// trust_level/trust_source once automatic or bootstrap trust exists.
  /// On trellis-control the same endpoint returns Node records with
  /// reported `trusted_peers` and `control_trust` reciprocation state.
  Future<Map<String, dynamic>> getMeshNodes() =>
      _apiClient.getJson('/admin/nodes');

  /// Toggle a mesh trust relationship (admin only). Tries the node-local
  /// peer endpoint first, then falls back to control's node endpoint.
  Future<bool> setMeshTrust(Map<String, dynamic> node, bool trusted) async {
    final id = '${node['peer_id'] ?? node['id'] ?? ''}';
    if (id.isEmpty) return false;
    try {
      await _apiClient.putJson('/admin/peers/$id/trust',
          body: {'trusted': trusted});
      return true;
    } catch (_) {
      try {
        await _apiClient.putJson('/admin/nodes/$id/trust',
            body: {'trusted': trusted});
        return true;
      } catch (e) {
        TrellisLogger.error('setMeshTrust failed', e);
        return false;
      }
    }
  }
}
