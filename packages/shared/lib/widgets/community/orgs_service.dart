import '../../infrastructure/api_client.dart';

/// Client for `/api/orgs/*` — the platform organization primitive
/// (guilds, unions, clubs, co-ops…). Directory, membership, and the
/// Digital Commons link. Construct with [nodeApiClient].
class OrgsService {
  OrgsService(this._api);

  final ApiClient _api;

  /// `{orgs: [...]}` — public directory; `kind` filters.
  Future<List<Map<String, dynamic>>> directory({String? kind}) async {
    try {
      final q = kind != null && kind.isNotEmpty ? '?kind=$kind' : '';
      final res = await _api.getJson('/orgs$q');
      return (res['orgs'] as List? ?? const [])
          .whereType<Map>()
          .map((o) => o.cast<String, dynamic>())
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// `{orgs: [...]}` — orgs the caller belongs to (any status).
  Future<List<Map<String, dynamic>>> mine() async {
    try {
      final res = await _api.getJson('/orgs/mine');
      return (res['orgs'] as List? ?? const [])
          .whereType<Map>()
          .map((o) => o.cast<String, dynamic>())
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Org detail — `{org}` with my_role/my_status/can_officer/member_count.
  /// Null when the org is private and the caller isn't a member.
  Future<Map<String, dynamic>?> show(String slug) async {
    try {
      final res = await _api.getJson('/orgs/${Uri.encodeComponent(slug)}');
      final org = res['org'];
      return org is Map ? org.cast<String, dynamic>() : null;
    } catch (_) {
      return null;
    }
  }

  /// `{members: [...], count}` — roster visibility is server-gated.
  Future<List<Map<String, dynamic>>> members(String slug) async {
    try {
      final res =
          await _api.getJson('/orgs/${Uri.encodeComponent(slug)}/members');
      return (res['members'] as List? ?? const [])
          .whereType<Map>()
          .map((m) => m.cast<String, dynamic>())
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Create an org — caller becomes founder. Returns the org or null.
  Future<Map<String, dynamic>?> create(Map<String, dynamic> body) async {
    try {
      final res = await _api.postJson('/orgs', body: body);
      final org = res['org'];
      return org is Map ? org.cast<String, dynamic>() : null;
    } catch (_) {
      return null;
    }
  }

  /// Join — `{status}`: 'active' (open), 'pending' (approval), or an
  /// error string surfaced via [lastError].
  String? lastError;

  Future<String?> join(String slug) async {
    try {
      final res = await _api.postJson(
          '/orgs/${Uri.encodeComponent(slug)}/join',
          body: {});
      return res['status']?.toString() ?? 'active';
    } catch (e) {
      lastError = e.toString();
      return null;
    }
  }

  Future<bool> leave(String slug) async {
    try {
      await _api.postJson('/orgs/${Uri.encodeComponent(slug)}/leave',
          body: {});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Officer action on a member: approve | role | remove.
  Future<bool> memberAction(
      String slug, int userId, String action, Map<String, dynamic> body) async {
    try {
      await _api.postJson(
          '/orgs/${Uri.encodeComponent(slug)}/members/$userId/$action',
          body: body);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Self-service role_label/title update.
  Future<bool> updateMe(String slug, Map<String, dynamic> body) async {
    try {
      await _api.postJson('/orgs/${Uri.encodeComponent(slug)}/me',
          body: body);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Officer: provision the org's Digital Commons group.
  /// Returns `{group, resources}` or null.
  Future<Map<String, dynamic>?> commons(String slug) async {
    try {
      return await _api.getJson(
          '/orgs/${Uri.encodeComponent(slug)}/commons');
    } catch (_) {
      return null;
    }
  }

  Future<bool> provisionCommons(String slug) async {
    try {
      await _api.postJson('/orgs/${Uri.encodeComponent(slug)}/commons',
          body: {});
      return true;
    } catch (_) {
      return false;
    }
  }
}
