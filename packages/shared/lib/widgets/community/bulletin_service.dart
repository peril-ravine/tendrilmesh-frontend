import '../../infrastructure/api_client.dart';

/// Client for `/api/social/bulletin/*` — the community bulletin board.
/// Works on bulletin-flagged nodes without the social graph; posts
/// live on `social_posts kind='bulletin'`.
class BulletinService {
  BulletinService(this._api);

  final ApiClient _api;

  String? lastError;

  /// Node board — `{posts, categories}`. Filters: category, q, expiring,
  /// status, mine (own posts in every status), before (cursor).
  Future<Map<String, dynamic>?> board({
    String? category,
    String? q,
    bool expiring = false,
    String? status,
    bool mine = false,
    int? before,
    int limit = 30,
  }) async {
    try {
      final params = <String>['limit=$limit'];
      if (category != null && category.isNotEmpty) {
        params.add('category=$category');
      }
      if (q != null && q.trim().isNotEmpty) {
        params.add('q=${Uri.encodeQueryComponent(q.trim())}');
      }
      if (expiring) params.add('expiring=1');
      if (status != null && status.isNotEmpty) params.add('status=$status');
      if (mine) params.add('mine=1');
      if (before != null) params.add('before=$before');
      return await _api
          .getJson('/social/bulletin?${params.join('&')}');
    } catch (_) {
      return null;
    }
  }

  /// Org board — `{posts, org}`. Private orgs are member-only server-side.
  Future<Map<String, dynamic>?> orgBoard(String slug,
      {String? category, int? before}) async {
    try {
      final params = <String>[];
      if (category != null && category.isNotEmpty) {
        params.add('category=$category');
      }
      if (before != null) params.add('before=$before');
      final q = params.isEmpty ? '' : '?${params.join('&')}';
      return await _api.getJson(
          '/social/bulletin/orgs/${Uri.encodeComponent(slug)}$q');
    } catch (_) {
      return null;
    }
  }

  /// Create a post. `org` is an org slug; `community_id` a village id.
  /// Returns `{post}` or null (see [lastError]).
  Future<Map<String, dynamic>?> create(Map<String, dynamic> body) async {
    try {
      return await _api.postJson('/social/bulletin', body: body);
    } catch (e) {
      lastError = e.toString();
      return null;
    }
  }

  /// Author edit — body/category/location/contact/timestamps/audience.
  Future<bool> update(int id, Map<String, dynamic> body) async {
    try {
      await _api.patchJson('/social/bulletin/$id', body: body);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> remove(int id) async {
    try {
      await _api.delete('/social/bulletin/$id');
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Claim a claimable listing — returns `{post}` or null.
  Future<Map<String, dynamic>?> claim(int id) async {
    try {
      return await _api.postJson('/social/bulletin/$id/claim', body: {});
    } catch (e) {
      lastError = e.toString();
      return null;
    }
  }

  /// Lifecycle transition — `{status, reason?}`. Server enforces who
  /// may move which states; returns error string or null on success.
  Future<String?> setStatus(int id, String status,
      {String? reason}) async {
    try {
      await _api.postJson('/social/bulletin/$id/status',
          body: {if (reason != null) 'reason': reason, 'status': status});
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<bool> report(int id, {String? reason}) async {
    try {
      await _api.postJson('/social/bulletin/$id/report',
          body: {if (reason != null) 'reason': reason});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// `{hidden: [...]}` — posts hidden via block/mute.
  Future<List<Map<String, dynamic>>> hidden() async {
    try {
      final res = await _api.getJson('/social/bulletin/hidden');
      return (res['hidden'] as List? ?? res['posts'] as List? ?? const [])
          .whereType<Map>()
          .map((p) => p.cast<String, dynamic>())
          .toList();
    } catch (_) {
      return const [];
    }
  }
}
