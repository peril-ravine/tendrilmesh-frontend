import 'package:trellis_shared/trellis_shared.dart';

import 'village_prefs.dart';

/// Aggregated read model for one widget load. The renderer fetches a
/// snapshot once per refresh and paints every visible section from it —
/// section renderers stay synchronous DOM builders, and a failed
/// endpoint only blanks its own section instead of silently killing
/// the whole widget.
class VillageSnapshot {
  VillageSnapshot({
    this.me,
    this.vouches,
    this.vitals,
    this.aid,
    this.trade,
    this.explored,
    this.host,
    this.petitions,
    this.tradePolicy,
    this.trust,
    this.commons,
    this.news,
    this.guilds,
    this.roads,
  });

  /// `/village/me` — membership, role rank, petition, join state.
  final Map<String, dynamic>? me;

  /// `/village/vouches` — pending vouches awaiting resolution.
  final Map<String, dynamic>? vouches;

  /// `/village/vitals` — settlement needs, stockpiles, npc census.
  final Map<String, dynamic>? vitals;

  /// `/village/aid` — shipments + aid requests log.
  final Map<String, dynamic>? aid;

  /// `/village/trade` — explorer-discovered trade offers.
  final Map<String, dynamic>? trade;

  /// `/village/explored` — cumulative discovered atlas cells.
  final Map<String, dynamic>? explored;

  /// `/village/host` — hosting flag (null for non-admins).
  final Map<String, dynamic>? host;

  /// `/village/petitions` — pending join petitions.
  final Map<String, dynamic>? petitions;

  /// `/village/trade-policy` — per-partner reserves/aid settings.
  final Map<String, dynamic>? tradePolicy;

  /// `/village/trust` — inter-village trust scores.
  final Map<String, dynamic>? trust;

  /// `/village/resources` — commons shelf listings.
  final List<Map<String, dynamic>>? commons;

  /// `/village/news` — village happenings feed.
  final Map<String, dynamic>? news;

  /// `/village/guilds` — guilds + pending invitations.
  final Map<String, dynamic>? guilds;

  /// `/village/roads` — permanent roads on the hub geo map.
  final Map<String, dynamic>? roads;
}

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

  /// Join the home village. Non-admins file a petition that an
  /// elder/reeve must approve — the response carries either `member`
  /// (admins, or already a member) or `petition` (pending join request).
  /// Returns null on transport/auth failure.
  Future<Map<String, dynamic>?> join({String? message}) async {
    try {
      final res = await _apiClient.postJson('/village/join',
          body: {if (message != null && message.isNotEmpty) 'message': message});
      return res;
    } catch (_) {
      return null;
    }
  }

  /// Join petitions: `{village, petitions: [...pending], mine: {...}|null}`.
  Future<Map<String, dynamic>> petitions() =>
      _apiClient.getJson('/village/petitions');

  /// Approve or deny a petition (`action` is `approve` or `deny`).
  /// Elders/reeves/admins only.
  Future<bool> resolvePetition(int id, String action) async {
    try {
      await _apiClient.post('/village/petitions/$id/$action');
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Stake village reputation vouching for [userId] — lifts a
  /// stranger to sojourner and opens a resolvable vouch. Denizens
  /// and above; [amount] defaults to the server stake.
  /// Returns the created vouch payload, or null on failure.
  Future<Map<String, dynamic>?> createVouch(int userId,
      {double? amount}) async {
    try {
      return await _apiClient.postJson('/village/vouches', body: {
        'user_id': userId,
        if (amount != null) 'amount': amount,
      });
    } catch (_) {
      return null;
    }
  }

  /// Satchel calls carry the guest id so anonymous visitors keep
  /// their own pack instead of sharing the 'anon' bucket.
  String _satchelQs() {
    final g = Uri.encodeQueryComponent(VillagePrefs.guestId());
    final base = _qs();
    return '${base}${base.isEmpty ? '?' : '&'}guest_id=$g';
  }

  /// GET /village/satchel — items the caller carries in-world
  /// (foraged goods, packed notes). Works for anonymous visitors via
  /// their guest identity.
  Future<Map<String, dynamic>> satchel() =>
      _apiClient.getJson('/village/satchel${_satchelQs()}');

  /// Pack a personal item into the satchel — kind defaults to 'note'
  /// server-side; [qty] stacks onto an existing kind+name row.
  Future<Map<String, dynamic>?> addSatchelItem(String name,
      {String kind = 'note', double qty = 1}) async {
    try {
      return await _apiClient.postJson('/village/satchel${_satchelQs()}',
          body: {
            'name': name,
            'kind': kind,
            'qty': qty,
          });
    } catch (_) {
      return null;
    }
  }

  /// Set down one carried stack.
  Future<bool> dropSatchelItem(int id) async {
    try {
      await _apiClient.post('/village/satchel/items/$id/drop${_satchelQs()}');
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

  /// Save avatar appearance/behaviour prefs server-side.
  Future<bool> savePrefs(Map<String, dynamic> prefs) async {
    try {
      await _apiClient.post('/village/prefs', body: prefs);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Set the caller's node login password (`POST /village/password`).
  /// Proxy shadow accounts have no password yet — `currentPassword` may
  /// be omitted for them; real accounts must supply it.
  Future<bool> setPassword(String password,
      {String? currentPassword}) async {
    try {
      await _apiClient.post('/village/password', body: {
        'password': password,
        if (currentPassword != null && currentPassword.isNotEmpty)
          'current_password': currentPassword,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Node-admin village configuration: `{name?, theme?}`.
  Future<bool> saveConfig({String? name, String? theme}) async {
    try {
      await _apiClient.post('/village/config',
          body: {
            if (name != null) 'name': name,
            if (theme != null) 'theme': theme,
          });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Village atlas: self + peer villages with geo grid positions.
  Future<Map<String, dynamic>> atlas() =>
      _apiClient.getJson('/village/atlas');

  /// Hub world map — terrain cells + bounds for the whole geo map.
  Future<Map<String, dynamic>> world() =>
      _apiClient.getJson('/village/world');

  /// Last-known avatar positions consolidated at the hub.
  Future<Map<String, dynamic>> positions() =>
      _apiClient.getJson('/village/positions');

  /// Village space posts (bulletin board, hall events, commons notes,
  /// guild listings) — the share/chat surface that moved into the HUD.
  Future<Map<String, dynamic>?> spaceGet(String space) async {
    final ep = switch (space) {
      'bulletin_board' => '/village/posts',
      'hall' => '/village/events',
      'commons' => '/village/resources',
      'guild_hall' => '/village/guild',
      _ => '',
    };
    if (ep.isEmpty) return null;
    try {
      return await _apiClient.getJson('$ep${_qs()}');
    } catch (_) {
      return null;
    }
  }

  Future<bool> spacePost(String space, Map<String, dynamic> data) async {
    final ep = switch (space) {
      'bulletin_board' => '/village/posts',
      'hall' => '/village/events',
      'commons' => '/village/resources',
      'guild_hall' => '/village/guild',
      _ => '',
    };
    if (ep.isEmpty) return false;
    final body = space == 'commons'
        ? {...data, 'kind': 'note'}
        : space == 'guild_hall'
            ? {...data, 'kind': 'showcase'}
            : data;
    try {
      await _apiClient.post('$ep${_qs()}', body: body);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Village commons — the sharing shelf (`village_resources`).
  /// Members see published + claimed listings; anonymous callers only
  /// see the open shelf. Returns null on transport failure.
  Future<List<Map<String, dynamic>>?> commonsList() async {
    try {
      final data = await _apiClient.getJson('/village/resources${_qs()}');
      final raw = data['resources'];
      if (raw is List) {
        return raw
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList();
      }
      return const [];
    } catch (_) {
      return null;
    }
  }

  /// Share an item on the commons — real-world goods/services or game
  /// resources. [kind] is free-form (goods, service, skill, file…).
  /// [scope] 'global' posts to the world commons, otherwise village.
  Future<bool> commonsShare({
    required String title,
    String kind = 'goods',
    String? description,
    String? url,
    String scope = 'village',
  }) async {
    try {
      await _apiClient.postJson('/village/resources${_qs()}', body: {
        'title': title,
        'kind': kind,
        if (description != null && description.isNotEmpty)
          'description': description,
        if (url != null && url.isNotEmpty) 'url': url,
        'scope': scope,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Commons lifecycle: claim | release | remove.
  Future<bool> commonsAction(int id, String action) async {
    try {
      await _apiClient.postJson(
          '/village/resources/$id/$action${_qs()}',
          body: const {});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Village vitals — settlement needs (food/water/shelter/morale).
  /// [buildings] is the list of unlocked civic ids (member-count derived).
  Future<Map<String, dynamic>?> vitals(
      {List<String> buildings = const []}) async {
    final b = buildings.join(',');
    final q = '${_qs()}${b.isEmpty ? '' : (_qs().isEmpty ? '?' : '&')}buildings=$b';
    try {
      return await _apiClient.getJson('/village/vitals$q');
    } catch (_) {
      return null;
    }
  }

  /// Run a village action: feast | festival | granary | cottage. Actions are communal effort on a cooldown.
  Future<bool> vitalsAction(String action,
      {List<String> buildings = const []}) async {
    try {
      await _apiClient.post('/village/vitals${_qs()}',
          body: {'action': action, 'buildings': buildings});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Toggle village-management autopilot — the village runs its own
  /// actions on the neediest vital each tick.
  Future<bool> vitalsAutopilot(bool on) async {
    try {
      await _apiClient.post('/village/vitals${_qs()}',
          body: {'autopilot': on});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Report explored atlas cells to the village's cumulative map.
  /// Returns newly discovered villages + trade offers created.
  Future<Map<String, dynamic>?> exploredReport(List<String> cells) async {
    try {
      return await _apiClient.postJson('/village/explored${_qs()}',
          body: {'cells': cells});
    } catch (_) {
      return null;
    }
  }

  /// The village's cumulative explored-cell count.
  Future<Map<String, dynamic>?> exploredGet() async {
    try {
      return await _apiClient.getJson('/village/explored${_qs()}');
    } catch (_) {
      return null;
    }
  }

  /// Trade offers from explorer discoveries.
  Future<Map<String, dynamic>?> tradeGet() async {
    try {
      return await _apiClient.getJson('/village/trade${_qs()}');
    } catch (_) {
      return null;
    }
  }

  /// Mayor/elder decision on a trade offer — accept builds a road and
  /// can dispatch a goods caravan when [goods] is provided.
  Future<bool> tradeResolve(int id, String decision,
      {Map<String, num>? goods}) async {
    try {
      await _apiClient.postJson('/village/trade/$id/$decision${_qs()}',
          body: goods == null || goods.isEmpty
              ? const {}
              : {'goods': goods});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Per-partner trade policies (member-readable).
  Future<Map<String, dynamic>?> tradePolicyGet() async {
    try {
      return await _apiClient.getJson('/village/trade-policy${_qs()}');
    } catch (_) {
      return null;
    }
  }

  /// Upsert policy for one partner (elder+ server-side).
  Future<bool> tradePolicySave(String partner, Map<String, dynamic> policy) async {
    try {
      await _apiClient.postJson('/village/trade-policy${_qs()}',
          body: {'partner': partner, ...policy});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Inter-village trust scores per partner (member-readable).
  Future<Map<String, dynamic>?> trustGet() async {
    try {
      return await _apiClient.getJson('/village/trust${_qs()}');
    } catch (_) {
      return null;
    }
  }

  /// Village aid shipments — sent/received log (member-readable).
  Future<Map<String, dynamic>?> aidGet() async {
    try {
      return await _apiClient.getJson('/village/aid${_qs()}');
    } catch (_) {
      return null;
    }
  }

  /// Ship aid to a trade partner (elder+ server-side; reserves apply).
  Future<bool> aidSend(String partner, String resource, num amount) async {
    try {
      await _apiClient.postJson('/village/aid${_qs()}',
          body: {'partner': partner, 'resource': resource, 'amount': amount});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Village hosting state — `{village, hosted}` (admin-only).
  Future<Map<String, dynamic>?> hostState() async {
    try {
      return await _apiClient.getJson('/village/host${_qs()}');
    } catch (_) {
      return null;
    }
  }

  /// Toggle village hosting — creates/dissolves the settlement
  /// (admin-only). Enabling makes the caller mayor.
  Future<bool> hostVillage(bool hosted) async {
    try {
      await _apiClient.post('/village/host${_qs()}',
          body: {'hosted': hosted});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Reset this village's layout progress — clears the server-side
  /// explored map and construction tracking so buildings rebuild from
  /// scratch (admin-only). Membership and the world geomap stay.
  Future<bool> layoutReset() async {
    try {
      await _apiClient.post('/village/layout-reset${_qs()}',
          body: {'confirm': 'reset-layout'});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Global world reset — wipes all village/world state: geomap,
  /// roads, resources, vitals, memberships, petitions, posts, guilds.
  /// Everyone becomes a stranger and hosted villages must be re-hosted
  /// (admin-only, confirm-gated server-side).
  Future<bool> worldReset() async {
    try {
      await _apiClient.post('/village/world-reset${_qs()}',
          body: {'confirm': 'reset-world'});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Invite a stranger into the village by account email (elder+).
  Future<bool> invite(String email) async {
    try {
      await _apiClient.post('/village/invite${_qs()}',
          body: {'email': email});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Toggle the auto-trade autopilot — the vitals tick accepts
  /// pending trade offers and dispatches caravans.
  Future<bool> vitalsAutoTrade(bool on) async {
    try {
      await _apiClient.post('/village/vitals${_qs()}',
          body: {'auto_trade': on});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Toggle the auto mutual-aid autopilot — the vitals tick ships
  /// surplus to partners below their aid threshold.
  Future<bool> vitalsAutoAid(bool on) async {
    try {
      await _apiClient.post('/village/vitals${_qs()}',
          body: {'auto_aid': on});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Guild entities for an explicit village/community slug.
  Future<Map<String, dynamic>?> guildsFor(String slug) async {
    try {
      return await _apiClient.getJson(
          '/village/guilds?village=${Uri.encodeQueryComponent(slug)}');
    } catch (_) {
      return null;
    }
  }

  /// Guild entities: active guilds with members + my pending invites.
  Future<Map<String, dynamic>?> guildsGet() async {
    try {
      return await _apiClient.getJson('/village/guilds${_qs()}');
    } catch (_) {
      return null;
    }
  }

  /// Found a guild — proposes to [inviteeId]; activates on their accept.
  Future<bool> guildPropose(String name, int inviteeId) async {
    try {
      await _apiClient.postJson('/village/guilds${_qs()}',
          body: {'name': name, 'invitee_id': inviteeId});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Guild actions: accept/decline an invite, invite a member, leave.
  /// [village] overrides the configured slug (community-space calls).
  Future<bool> guildAction(int id, String action,
      {int? userId, String? village}) async {
    try {
      final q = village != null
          ? '?village=${Uri.encodeQueryComponent(village)}'
          : _qs();
      await _apiClient.postJson('/village/guilds/$id/$action$q',
          body: userId != null ? {'user_id': userId} : const {});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Post a guild classified in an explicit village/community slug.
  Future<bool> guildListingPost(String slug, int guildId, String title,
      String description) async {
    try {
      await _apiClient.postJson(
          '/village/guild?village=${Uri.encodeQueryComponent(slug)}',
          body: {
            'guild': guildId,
            'title': title,
            'description': description,
          });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Found a guild in an explicit village/community slug.
  Future<bool> guildProposeFor(String slug, String name, int inviteeId) async {
    try {
      await _apiClient.postJson(
          '/village/guilds?village=${Uri.encodeQueryComponent(slug)}',
          body: {'name': name, 'invitee_id': inviteeId});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Guild fund balances + quests + caller's role (member-readable).
  Future<Map<String, dynamic>?> guildFundGet(int guildId) async {
    try {
      final q = '${_qs()}${_qs().isEmpty ? '?' : '&'}guild=$guildId';
      return await _apiClient.getJson('/village/guild-fund$q');
    } catch (_) {
      return null;
    }
  }

  /// Contribute vitals resources to the guild fund (guild members).
  Future<bool> guildFundGive(int guildId, String resource, num amount) async {
    try {
      await _apiClient.postJson('/village/guild-fund${_qs()}',
          body: {'guild': guildId, 'resource': resource, 'amount': amount});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Post a collective quest (founders/officers only).
  Future<bool> guildQuestPost(int guildId, String resource, num target,
      String label) async {
    try {
      await _apiClient.postJson('/village/guild-quest${_qs()}',
          body: {
            'guild': guildId,
            'resource': resource,
            'target': target,
            'label': label,
          });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Set a guild's rules/regulations (founders/officers only).
  Future<bool> guildSetRules(int id, String rules) async {
    try {
      await _apiClient.postJson('/village/guilds/$id/rules${_qs()}',
          body: {'rules': rules});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Post to the guild discussion thread (joined members).
  Future<bool> guildPostMessage(int id, String body) async {
    try {
      await _apiClient.postJson('/village/guilds/$id/posts${_qs()}',
          body: {'body': body});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Delete a guild post — authors and officers only.
  Future<bool> guildDeletePost(int id, int postId) async {
    try {
      await _apiClient.delete(
          '/village/guilds/$id/posts/$postId${_qs()}');
      return true;
    } catch (_) {
      return false;
    }
  }

  /// File a classified ad under a guild (joined members).
  Future<bool> guildClassified(int guildId, String title,
      String? description) async {
    try {
      await _apiClient.postJson('/village/guild${_qs()}',
          body: {
            'title': title,
            'description': description,
            'guild': guildId,
          });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// The Market — node business + villager listings. Public read;
  /// villagers post via [marketPost] and authors/leadership/admins
  /// remove via [marketDelete] (`can_delete` flags eligible rows).
  Future<Map<String, dynamic>?> marketList() async {
    try {
      return await _apiClient.getJson('/village/market${_qs()}');
    } catch (_) {
      return null;
    }
  }

  /// Advertise a service or product on The Market (village members).
  Future<bool> marketPost({
    required String title,
    String? business,
    String? description,
    String? price,
    String? url,
    String? category,
  }) async {
    try {
      await _apiClient.postJson('/village/market${_qs()}', body: {
        'title': title,
        if (business != null && business.isNotEmpty) 'business': business,
        if (description != null && description.isNotEmpty)
          'description': description,
        if (price != null && price.isNotEmpty) 'price': price,
        if (url != null && url.isNotEmpty) 'url': url,
        if (category != null && category.isNotEmpty) 'category': category,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Remove a Market listing (author, elder+, or admin).
  Future<bool> marketDelete(int id) async {
    try {
      await _apiClient.delete('/village/market/$id${_qs()}');
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Community-scoped Market variants — [slug] is a village or topic
  /// community slug. Scoped listings never appear in the global feed.
  Future<Map<String, dynamic>?> marketListScoped(String slug) async {
    try {
      return await _apiClient.getJson(
          '/village/market?community=${Uri.encodeQueryComponent(slug)}');
    } catch (_) {
      return null;
    }
  }

  /// Post a listing into a community market (community members).
  Future<bool> marketPostScoped(String slug, {
    required String title,
    String? business,
    String? description,
    String? price,
    String? url,
    String? category,
  }) async {
    try {
      await _apiClient.postJson(
          '/village/market?community=${Uri.encodeQueryComponent(slug)}',
          body: {
            'title': title,
            if (business != null && business.isNotEmpty) 'business': business,
            if (description != null && description.isNotEmpty)
              'description': description,
            if (price != null && price.isNotEmpty) 'price': price,
            if (url != null && url.isNotEmpty) 'url': url,
            if (category != null && category.isNotEmpty) 'category': category,
          });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Remove a community-market listing (author, leadership, admin).
  Future<bool> marketDeleteScoped(String slug, int id) async {
    try {
      await _apiClient.delete(
          '/village/market/$id?village=${Uri.encodeQueryComponent(slug)}');
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Inquire on a community-market listing. Returns the API error
  /// message on failure so the UI can show why.
  Future<String?> marketInquireScoped(
      String slug, int id, String message) async {
    try {
      await _apiClient.postJson(
          '/village/market/$id/inquire'
          '?village=${Uri.encodeQueryComponent(slug)}',
          body: {'message': message});
      return null;
    } catch (e) {
      return '$e';
    }
  }

  /// Send a purchase/booking inquiry on a Market listing (village
  /// members; not the author). Returns the API error message on
  /// failure so the UI can show why (duplicate, own listing, limit).
  Future<String?> marketInquire(int id, String message) async {
    try {
      await _apiClient.postJson('/village/market/$id/inquire${_qs()}',
          body: {'message': message});
      return null;
    } catch (e) {
      return '$e';
    }
  }

  /// Village happenings feed — joins, petitions, trade, construction,
  /// roads and vitals events, newest first. Members only.
  Future<Map<String, dynamic>?> newsGet() async {
    try {
      return await _apiClient.getJson('/village/news${_qs()}');
    } catch (_) {
      return null;
    }
  }

  /// Permanent roads on the hub geo map.
  Future<Map<String, dynamic>?> roads() async {
    try {
      return await _apiClient.getJson('/village/roads');
    } catch (_) {
      return null;
    }
  }

  /// Village slug for multi-village nodes — set from info() so space
  /// endpoints hit the right board.
  String? villageSlug;

  /// Fetch every endpoint the visible sections need, in parallel.
  /// [needed] is the set of section keys being rendered this load —
  /// endpoints are only called when a visible section consumes them.
  /// Every call is failure-isolated: a dead endpoint yields null and
  /// only its own section comes up empty.
  Future<VillageSnapshot> snapshot(Set<String> needed,
      {List<String> buildings = const []}) async {
    Future<Map<String, dynamic>?> safe(
        Future<Map<String, dynamic>?> f) async {
      try {
        return await f;
      } catch (_) {
        return null;
      }
    }

    Future<Map<String, dynamic>?> commonsSafe() async {
      try {
        final items = await commonsList();
        return items == null ? null : {'resources': items};
      } catch (_) {
        return null;
      }
    }

    final want = <String, Future<Map<String, dynamic>?>>{};
    if (needed.contains('standing') ||
        needed.contains('config') ||
        needed.contains('control') ||
        needed.contains('guilds')) {
      want['me'] = safe(me());
    }
    if (needed.contains('standing')) {
      want['petitions'] = safe(petitions());
    }
    if (needed.contains('vouches')) {
      want['vouches'] = safe(vouches());
    }
    if (needed.contains('stats') ||
        needed.contains('status') ||
        needed.contains('control')) {
      want['vitals'] = safe(vitals(buildings: buildings));
    }
    if (needed.contains('status') || needed.contains('control')) {
      want['aid'] = safe(aidGet());
    }
    if (needed.contains('trade')) {
      want['trade'] = safe(tradeGet());
    }
    if (needed.contains('control')) {
      want['explored'] = safe(exploredGet());
      want['host'] = safe(hostState());
      want['petitions'] = safe(petitions());
      want['tradePolicy'] = safe(tradePolicyGet());
      want['trust'] = safe(trustGet());
      want['roads'] = safe(roads());
    }
    if (needed.contains('commons')) {
      want['commons'] = commonsSafe();
    }
    if (needed.contains('news')) {
      want['news'] = safe(newsGet());
    }
    if (needed.contains('guilds')) {
      want['guilds'] = safe(guildsGet());
    }

    final keys = want.keys.toList();
    final values = await Future.wait(want.values);
    final m = <String, Map<String, dynamic>?>{
      for (var i = 0; i < keys.length; i++) keys[i]: values[i],
    };

    List<Map<String, dynamic>>? commonsItems;
    final rawCommons = m['commons']?['resources'];
    if (rawCommons is List) {
      commonsItems = rawCommons
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
    }

    return VillageSnapshot(
      me: m['me'],
      vouches: m['vouches'],
      vitals: m['vitals'],
      aid: m['aid'],
      trade: m['trade'],
      explored: m['explored'],
      host: m['host'],
      petitions: m['petitions'],
      tradePolicy: m['tradePolicy'],
      trust: m['trust'],
      commons: commonsItems,
      news: m['news'],
      guilds: m['guilds'],
      roads: m['roads'],
    );
  }

  String _qs() {
    final s = villageSlug;
    return (s == null || s.isEmpty) ? '' : '?village=${Uri.encodeQueryComponent(s)}';
  }

  /// Report this avatar's last-known atlas position to the hub.
  Future<bool> reportPosition(Map<String, dynamic> body) async {
    try {
      await _apiClient.post('/village/positions', body: body);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Village presence feed (local + federated peer avatars).
  Future<Map<String, dynamic>> presence() =>
      _apiClient.getJson('/village/presence');

  /// World-gap reports — admin-only on the node; returns null otherwise.
  Future<Map<String, dynamic>?> gaps() async {
    try {
      return await _apiClient.getJson('/village/gaps');
    } catch (_) {
      return null;
    }
  }

  /// Post an avatar position to presence (used by dashboard wander mode).
  Future<bool> reportPresence(Map<String, dynamic> body) async {
    try {
      await _apiClient.post('/village/presence', body: body);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Forward world-gap reports collected by the renderer.
  Future<bool> reportGaps(List<String> reports) async {
    if (reports.isEmpty) return true;
    try {
      await _apiClient.post('/village/gaps', body: {'reports': reports});
      return true;
    } catch (_) {
      return false;
    }
  }
}
