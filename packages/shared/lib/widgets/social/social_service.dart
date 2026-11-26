import '../../infrastructure/api_client.dart';

/// Client for `/api/social/*` — profiles, friend graph, the
/// 3-degree feed, directory search, and topic communities.
/// Construct with the section's ApiClient (same pattern as the
/// village sections — meta-tag base URL + storage auth).
class SocialService {
  SocialService(this._api);

  final ApiClient _api;

  /// `{user, onboarded, friend_count, villages}` — 401 when anonymous.
  Future<Map<String, dynamic>> me() => _api.getJson('/social/me');

  /// Complete onboarding: optional bio + friend picks.
  Future<Map<String, dynamic>?> onboarding(
      {String? bio, List<int> followIds = const []}) async {
    try {
      return await _api.postJson('/social/onboarding', body: {
        if (bio != null && bio.isNotEmpty) 'bio': bio,
        'follow_ids': followIds,
      });
    } catch (_) {
      return null;
    }
  }

  /// Update own bio.
  Future<bool> updateBio(String bio) async {
    try {
      await _api.postJson('/social/profile', body: {'bio': bio});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Directory search — `{users: [...]}` with follow_status each.
  Future<List<Map<String, dynamic>>> directory(String q) async {
    try {
      final res = await _api.getJson('/social/directory?q=${Uri.encodeQueryComponent(q)}');
      return (res['users'] as List? ?? const [])
          .whereType<Map>()
          .map((u) => u.cast<String, dynamic>())
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Friend suggestions — village co-members not yet connected.
  Future<List<Map<String, dynamic>>> suggestions() async {
    try {
      final res = await _api.getJson('/social/suggestions');
      return (res['suggestions'] as List? ?? const [])
          .whereType<Map>()
          .map((u) => u.cast<String, dynamic>())
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// `{follows, counts}` — dir is `following` or `followers`.
  Future<Map<String, dynamic>?> follows(String dir,
      {String? status}) async {
    try {
      final q = 'dir=$dir${status != null ? '&status=$status' : ''}';
      return await _api.getJson('/social/follows?$q');
    } catch (_) {
      return null;
    }
  }

  /// Send a friend request; mutual pending auto-accepts server-side.
  /// Returns the resulting status string (`friends`/`requested`) or null.
  Future<String?> follow(int userId) async {
    try {
      final res = await _api.postJson('/social/follow/$userId', body: {});
      return res['status']?.toString();
    } catch (_) {
      return null;
    }
  }

  /// Accept an incoming friend request.
  Future<bool> acceptFollow(int userId) async {
    try {
      await _api.postJson('/social/follow/$userId/accept', body: {});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Remove the connection (unfriend / cancel request) both ways.
  Future<bool> unfollow(int userId) async {
    try {
      await _api.delete('/social/follow/$userId');
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Public profile — `{user, villages, friend_count, posts,
  /// follow_status, is_self}`.
  Future<Map<String, dynamic>?> profile(int userId) async {
    try {
      return await _api.getJson('/social/profile/$userId');
    } catch (_) {
      return null;
    }
  }

  /// 3-degree feed — `{posts, counts}`; posts carry `degree`.
  /// 3-degree feed. [kind] filters the board (`bulletin` for the
  /// announcement board); default shows all global kinds.
  Future<Map<String, dynamic>?> feed(
      {int limit = 50, String? kind, int? before}) async {
    try {
      final q = StringBuffer('?limit=$limit');
      if (kind != null) q.write('&kind=${Uri.encodeQueryComponent(kind)}');
      if (before != null) q.write('&before=$before');
      return await _api.getJson('/social/feed$q');
    } catch (_) {
      return null;
    }
  }

  /// Community detail — `{community, members, my_role}`; public.
  Future<Map<String, dynamic>?> community(String slug) async {
    try {
      return await _api.getJson('/social/communities/$slug');
    } catch (_) {
      return null;
    }
  }

  /// Community feed — `{posts, community}`; members only.
  /// [kind] filters the board: `post` (default), `help,give`, `circle`.
  Future<Map<String, dynamic>?> communityFeed(String slug,
      {String? kind, int? before}) async {
    try {
      final q = StringBuffer('?');
      if (kind != null) q.write('kind=${Uri.encodeQueryComponent(kind)}&');
      if (before != null) q.write('before=$before&');
      return await _api.getJson('/social/communities/$slug/feed$q');
    } catch (_) {
      return null;
    }
  }

  /// Create a status or community post. [kind] is `post` (default),
  /// `help`, `give`, or `circle` — non-post kinds require
  /// [communityId]. Returns the post or null.
  Future<Map<String, dynamic>?> createPost(String body,
      {int? communityId, String kind = 'post'}) async {
    try {
      final res = await _api.postJson('/social/posts', body: {
        'body': body,
        'kind': kind,
        if (communityId != null) 'community_id': communityId,
      });
      final post = res['post'];
      return post is Map ? post.cast<String, dynamic>() : null;
    } catch (_) {
      return null;
    }
  }

  /// Edit own post body — authors only.
  Future<bool> updatePost(int postId, String body) async {
    try {
      await _api.patch('/social/posts/$postId', body: {'body': body});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Delete a post — author, community mayor, or node admin.
  Future<bool> deletePost(int postId) async {
    try {
      await _api.delete('/social/posts/$postId');
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Report a post for moderator review.
  Future<bool> reportPost(int postId, [String? reason]) async {
    try {
      await _api.postJson('/social/posts/$postId/report',
          body: {if (reason != null && reason.isNotEmpty) 'reason': reason});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Block/unblock a user — hides their posts and directory rows.
  Future<bool> blockUser(int userId) async {
    try {
      await _api.postJson('/social/block/$userId', body: {});
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> unblockUser(int userId) async {
    try {
      await _api.delete('/social/block/$userId');
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Users I have blocked — `[{id, name, ...}]`.
  Future<List<Map<String, dynamic>>> blockedUsers() async {
    try {
      final res = await _api.getJson('/social/block');
      return (res['blocked'] as List? ?? const [])
          .whereType<Map>()
          .map((u) => u.cast<String, dynamic>())
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Circle facilitator action — resolve/reopen a circle post.
  /// Returns the updated post or null (non-facilitators get 403).
  Future<Map<String, dynamic>?> resolvePost(String slug, int postId) async {
    try {
      final res = await _api.postJson(
          '/social/communities/$slug/posts/$postId/resolve',
          body: {});
      final post = res['post'];
      return post is Map ? post.cast<String, dynamic>() : null;
    } catch (_) {
      return null;
    }
  }

  /// `{communities: [...]}` — topic communities with member_count.
  Future<List<Map<String, dynamic>>> communities() async {
    try {
      final res = await _api.getJson('/social/communities');
      return (res['communities'] as List? ?? const [])
          .whereType<Map>()
          .map((c) => c.cast<String, dynamic>())
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Create a topic community — `{community}` on success.
  Future<Map<String, dynamic>?> createCommunity(
      String name, String description) async {
    try {
      return await _api.postJson('/social/communities', body: {
        'name': name,
        'description': description,
      });
    } catch (_) {
      return null;
    }
  }

  /// Join/leave a community — returns `{member, role}`.
  Future<Map<String, dynamic>?> communityMembership(
      String slug, String action) async {
    try {
      return await _api.postJson('/social/communities/$slug/$action',
          body: {});
    } catch (_) {
      return null;
    }
  }

  // ------------------------------------------------------------------
  // User chat — direct/group conversations (MessagingApi surface)
  // ------------------------------------------------------------------

  /// `{data: [conversation…]}` — my conversations, newest activity first.
  Future<List<Map<String, dynamic>>> conversations() async {
    try {
      final res = await _api.getJson('/conversations');
      return (res['data'] as List? ?? const [])
          .whereType<Map>()
          .map((c) => c.cast<String, dynamic>())
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Full conversation with messages — null when not a participant.
  Future<Map<String, dynamic>?> conversation(int id) async {
    try {
      return await _api.getJson('/conversations/$id');
    } catch (_) {
      return null;
    }
  }

  /// Start (or fetch) a direct conversation with [userId].
  Future<Map<String, dynamic>?> startConversation(int userId) async {
    try {
      final res = await _api.postJson('/conversations', body: {
        'type': 'direct',
        'participant_ids': [userId],
      });
      final conv = res['conversation'];
      return conv is Map ? conv.cast<String, dynamic>() : null;
    } catch (_) {
      return null;
    }
  }

  /// Start a group conversation — `{type:'group', subject, participant_ids}`.
  Future<Map<String, dynamic>?> createGroup(
      String subject, List<int> participantIds) async {
    try {
      final res = await _api.postJson('/conversations', body: {
        'type': 'group',
        'subject': subject,
        'participant_ids': participantIds,
      });
      final conv = res['conversation'];
      return conv is Map ? conv.cast<String, dynamic>() : null;
    } catch (_) {
      return null;
    }
  }

  /// Send a chat message. Returns the created message or null.
  Future<Map<String, dynamic>?> sendMessage(
      int conversationId, String body) async {
    try {
      final res = await _api.postJson(
          '/conversations/$conversationId/messages',
          body: {'body': body});
      final msg = res['message'];
      return msg is Map ? msg.cast<String, dynamic>() : null;
    } catch (_) {
      return null;
    }
  }

  /// Toggle an emoji reaction on a message. Returns true when added.
  Future<bool> reactMessage(
      int conversationId, int messageId, String emoji) async {
    try {
      final res = await _api.postJson(
          '/conversations/$conversationId/messages/$messageId/react',
          body: {'emoji': emoji});
      return res['reacted'] == true;
    } catch (_) {
      return false;
    }
  }

  /// Mark a conversation read for me.
  Future<bool> markConversationRead(int id) async {
    try {
      await _api.postJson('/conversations/$id/read', body: {});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Notifications — `{data: [...], unread}`; items carry `type`
  /// (`message.new`, `market.inquiry`, …) and a decoded `data` map.
  Future<Map<String, dynamic>?> notifications({bool unread = false}) async {
    try {
      return await _api.getJson(
          '/notifications${unread ? '?unread=1' : ''}');
    } catch (_) {
      return null;
    }
  }

  Future<bool> markNotificationRead(int id) async {
    try {
      await _api.postJson('/notifications/$id/read', body: {});
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> markAllNotificationsRead() async {
    try {
      await _api.postJson('/notifications/read-all', body: {});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Accepted friends for the new-chat picker — merges both edge
  /// directions (either side may have initiated the request).
  /// Items carry `other` = the friend's public user map.
  Future<List<Map<String, dynamic>>> friends() async {
    Future<List<Map<String, dynamic>>> dir(String d) async {
      try {
        final res = await _api.getJson(
            '/social/follows?dir=$d&status=accepted');
        return (res['follows'] as List? ?? const [])
            .whereType<Map>()
            .map((f) => f.cast<String, dynamic>())
            .toList();
      } catch (_) {
        return const [];
      }
    }

    final out = <int, Map<String, dynamic>>{};
    for (final f in [...await dir('following'), ...await dir('followers')]) {
      final other = f['other'];
      if (other is Map) {
        final u = other.cast<String, dynamic>();
        final id = (u['id'] as num?)?.toInt();
        if (id != null) out[id] = u;
      }
    }
    return out.values.toList();
  }
}
