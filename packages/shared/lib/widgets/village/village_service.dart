import 'package:trellis_shared/trellis_shared.dart';

/// Village widget service — wraps the node kernel's `/api/village/*`
/// endpoints for the dashboard village overview card.
///
/// baseUrl includes `/api`, so paths are `/village/...`. Read endpoints are
/// public; join/vouch/resolve require an authenticated session.
class VillageService {
  late final ApiClient _apiClient;

  VillageService() {
    _apiClient = locator.get<ApiClient>();
  }

  /// Village info + role histogram: `{village, member_count, roles, spaces}`.
  Future<Map<String, dynamic>> info() => _apiClient.getJson('/village/info');

  /// Current user's membership: `{village, member, role_rank}` (401 when
  /// anonymous — callers should treat failure as "not a member").
  Future<Map<String, dynamic>> me() => _apiClient.getJson('/village/me');

  /// Member list: `{village, members: [...]}`.
  Future<Map<String, dynamic>> members() =>
      _apiClient.getJson('/village/members');

  /// Vouches for the village: `{village, vouches: [...]}`.
  Future<Map<String, dynamic>> vouches() =>
      _apiClient.getJson('/village/vouches');

  /// Join the home village as a stranger.
  Future<bool> join() async {
    try {
      await _apiClient.post('/village/join', body: const {});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Resolve a pending vouch the caller vouched for.
  /// [status] is `fulfilled` or `betrayed`.
  Future<bool> resolveVouch(int id, String status) async {
    try {
      await _apiClient.post('/village/vouches/$id/resolve',
          body: {'status': status});
      return true;
    } catch (_) {
      return false;
    }
  }
}
