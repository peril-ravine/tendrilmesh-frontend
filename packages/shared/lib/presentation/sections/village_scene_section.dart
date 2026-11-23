library trellis_shared.presentation.sections.village_scene;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart';

import '../../application/services/realtime_service.dart';
import '../../application/services/service_locator.dart';
import '../../domain/entities/section.dart';
import '../../domain/village_scene/village_scene_generator.dart';
import '../../domain/village_scene/village_scene_model.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import '../../widgets/village/village_prefs.dart';
import '../../widgets/widget_lifecycle.dart';
import '../village/village_first_person.dart';
import '../village/village_interior.dart';
import 'client_portal_common.dart';
import '../village/village_tavern.dart';

/// The Village scene — a cartoon top-down village where visitors see each
/// other and visit the village's spaces (bulletin board, hall, commons,
/// guild hall).
///
/// Content options:
///   title   — heading above the scene
///   village — optional village slug override (defaults to the node's
///             home village, resolved server-side)
///
/// Backed by `/api/village/*` on the node kernel: info/members/me/join,
/// posts, events, resources, guild listings, vouches, and ephemeral
/// presence broadcast on `village-presence.<domain>` /
/// `village-updates.<domain>` Reverb channels with REST polling fallback.
Element renderVillageSceneSection(
    Section section, DesignTokens? designTokens) {
  return _VillageScene(section).mount();
}

class _VillageScene {
  _VillageScene(this.section);

  final Section section;

  static const _roleRank = {
    'stranger': 0,
    'sojourner': 1,
    'denizen': 2,
    'steward': 3,
    'elder': 4,
    'reeve': 5,
  };

  /// Enterable core buildings — ids match the first-person scene's
  /// `_enterable` set; positions come from the generated scene model
  /// (G.2) so this schematic sits where the 3D world places them.
  static const _enterableIds = {
    'bulletin_board',
    'hall',
    'commons',
    'guild_hall',
  };
  static const _sceneGen = VillageSceneGenerator();
  VillageSceneTile? _sceneTile;
  int _guildCount = 0;
  int _marketCount = 0;

  late final ApiClient _client;
  late final String _host;
  String? _villageSlug;
  String _view = 'topDown';
  VillageFirstPerson? _fp;
  Object? _interior;
  Map<String, dynamic> _fpContent = const {};

  late final HTMLDivElement _container;
  late final HTMLParagraphElement _subtitle;
  late final HTMLDivElement _scene;
  late final HTMLDivElement _panel;

  String? _myKey;
  Map<String, dynamic>? _me;
  double _posX = 0, _posZ = 0, _posRy = 0;
  final Map<String, Map<String, dynamic>> _avatars = {};
  String _activeSpace = 'bulletin_board';
  Timer? _heartbeat;
  Timer? _refreshTimer;
  StreamSubscription<Map<String, dynamic>>? _realtimeSub;

  // ------------------------------------------------------------------
  // Panel — persistent slots synced from cached fetches. renderPanel()
  // is a cheap synchronous paint; refreshPanelData() is the only path
  // that hits the network, so space clicks and realtime ticks no longer
  // refetch (or rebuild) the whole panel.
  // ------------------------------------------------------------------

  late final HTMLDivElement _slotMembership;
  late final HTMLDivElement _slotPetitions;
  late final HTMLDivElement _slotRoster;
  late final HTMLDivElement _slotBoard;
  late final HTMLDivElement _slotVitals;
  bool _panelBuilt = false;

  /// Cached panel payloads — null until the first refreshPanelData().
  List<Map<String, dynamic>>? _members;
  List<Map<String, dynamic>>? _petitions;
  Map<String, dynamic>? _vitals;
  List<Map<String, dynamic>>? _vouches;

  /// Board items per civic space + in-flight guard.
  final Map<String, List<Map<String, dynamic>>> _boardItems = {};
  final Set<String> _boardLoading = {};
  String? _boardSpaceId;
  HTMLDivElement? _boardList;
  final Map<String, Element> _boardRows = {};
  final Map<String, String> _boardSigs = {};

  /// Roster rows keyed by member user_id.
  final Map<String, Element> _memberRows = {};
  final Map<String, String> _memberSigs = {};
  HTMLDivElement? _vouchList;
  final Map<int, Element> _vouchRows = {};

  /// Petition rows keyed by petition id.
  final Map<int, Element> _petitionRows = {};
  final Map<int, String> _petitionSigs = {};

  /// Vital bars keyed by vital name — width/text update in place.
  final Map<String, HTMLDivElement> _vitalFills = {};
  final Map<String, HTMLSpanElement> _vitalVals = {};
  HTMLParagraphElement? _vitalNpcNote;

  Element mount() {
    final content = section.content is Map
        ? (section.content as Map).cast<String, dynamic>()
        : <String, dynamic>{};
    _villageSlug = content['village']?.toString();
    _view = content['view']?.toString() ?? 'topDown';

    final client = nodeApiClient();
    if (client == null) {
      return document.createElement('div');
    }
    _client = client;
    final domainMeta =
        document.querySelector('meta[name="domain"]') as HTMLMetaElement?;
    _host = domainMeta?.content ?? window.location.hostname;

    final isFpView = _view == 'firstPerson';
    final fullscreen = content['fullscreen'] == true;
    _container = document.createElement('div') as HTMLDivElement
      ..className = 'village-scene trellis-widget-content'
          '${fullscreen ? ' village-fp-page' : ''}'
          '${isFpView && !fullscreen ? ' village-fp-inline' : ''}';

    // First-person is the whole experience — its HUD carries join,
    // journal, satchel and vitals, so the section title/subtitle and
    // side panel are chrome, not content. Other views keep them. The
    // elements are still built (detached) so refreshInfo/renderPanel
    // bookkeeping stays uniform.
    final isFp = isFpView;
    final header = document.createElement('div') as HTMLDivElement
      ..className = 'village-header';
    final title = document.createElement('h2') as HTMLHeadingElement
      ..className = 'village-title'
      ..textContent = content['title'] as String? ?? 'The Village';
    _subtitle = document.createElement('p') as HTMLParagraphElement
      ..className = 'village-subtitle'
      ..textContent = 'Loading…';
    header.append(title);
    header.append(_subtitle);
    if (!isFp) _container.appendChild(header);

    final body = document.createElement('div') as HTMLDivElement
      ..className = 'village-body';
    _container.appendChild(body);

    _scene = document.createElement('div') as HTMLDivElement
      ..className = 'village-ground';
    _scene.tabIndex = 0;
    body.appendChild(_scene);

    _panel = document.createElement('div') as HTMLDivElement
      ..className = 'village-panel';
    if (!isFp) body.appendChild(_panel);

    // Optional ?at=x,z spawn override (journal "go there" deep links).
    double? spawnX, spawnZ;
    final at = Uri.base.queryParameters['at'];
    if (at != null) {
      final parts = at.split(',');
      if (parts.length == 2) {
        spawnX = double.tryParse(parts[0]);
        spawnZ = double.tryParse(parts[1]);
      }
    }

    if (_view == 'tavern') {
      _scene.classList.add('village-fp-host');
      final tavern = VillageTavern(
        api: _SceneApi(this),
        villageSlug: _villageSlug,
        theme: VillageTheme.byName(content['theme']?.toString()),
        showAuthControls: true,
      );
      tavern.mount(_scene);
      onWidgetRemoved(_container, () => tavern.dispose());
      unawaited(refreshInfo());
    } else if (_view == 'firstPerson') {
      _scene.classList.add('village-fp-host');
      // The first-person renderer is heavy — show a lightweight landing
      // and mount it only when the visitor explicitly enters.
      _scene.textContent = '';
      final landing = document.createElement('div') as HTMLDivElement
        ..style.cssText =
            'display:flex;flex-direction:column;align-items:center;justify-content:center;gap:0.9rem;height:100%;min-height:220px;color:inherit;';
      landing.append(document.createElement('p') as HTMLParagraphElement
        ..textContent = 'The village is waiting.');
      final enterBtn = document.createElement('button') as HTMLButtonElement
        ..textContent = 'Enter the village'
        ..style.cssText =
            'padding:0.6rem 1.4rem;border-radius:8px;border:0;cursor:pointer;'
            'background:var(--accent,#5f7f45);color:#fff;font-size:0.95rem;';
      enterBtn.onClick.listen((_) {
        _scene.textContent = '';
        _mountFirstPerson(content, spawnX, spawnZ);
      });
      landing.append(enterBtn);
      _scene.appendChild(landing);
      // Header + panel still need village info/membership; presence is
      // owned by the first-person renderer itself.
      unawaited(refreshInfo());
    } else {
      _scene.addEventListener(
          'keydown', ((KeyboardEvent e) => _onKey(e)).toJS);
      _connectRealtime();
      _startTimers();
      paintBuildings();
      paintAvatars();
      unawaited(refreshInfo().then((_) => refreshPresence()));
      unawaited(sendPresence());
    }
    renderPanel();

    return _container;
  }

  void _mountFirstPerson(Map<String, dynamic> content,
      [double? spawnX, double? spawnZ]) {
    _fpContent = content;
    _fp = VillageFirstPerson(
      api: _SceneApi(this),
      villageSlug: _villageSlug,
      theme: VillageTheme.byName(content['theme']?.toString()),
      spawnX: spawnX,
      spawnZ: spawnZ,
      startSpace: content['startSpace']?.toString(),
      showAuthControls: true,
      onOpenSpace: (space, interior) {
        if (interior != null) {
          _enterInterior(space, interior);
          return;
        }
        _activeSpace = space;
        paintBuildings();
        renderPanel();
      },
    );
    _fp!.mount(_scene);
    onWidgetRemoved(_container, () => _fp?.dispose());
  }

  /// Swap the outdoor view for a building interior — the village tavern
  /// reuses the gateway tavern scene; other civic buildings and
  /// domiciles get the generic furnished room.
  void _enterInterior(String space, Map<String, dynamic> spec) {
    final fp = _fp;
    if (fp == null) {
      _activeSpace = space;
      paintBuildings();
      renderPanel();
      return;
    }
    fp.dispose();
    _scene.innerHTML = ''.toJS;
    // The panel mirrors the space you're standing in — its board
    // stays visible while you're inside.
    _activeSpace = space;
    final kind = spec['kind']?.toString() ?? 'generic';
    final theme = fp.theme;
    if (kind == 'tavern') {
      final tavern = VillageTavern(
        api: _SceneApi(this),
        villageSlug: _villageSlug,
        theme: theme,
        onLeave: _exitInterior,
        showAuthControls: true,
        title: spec['title']?.toString() ?? 'The Gilded Tankard',
        lot: spec['lot']?.toString(),
      );
      _interior = tavern;
      tavern.mount(_scene);
    } else {
      final room = VillageInterior(
        title: spec['title']?.toString() ?? 'Building',
        kind: kind,
        theme: theme,
        workerName: spec['worker']?.toString(),
        api: _SceneApi(this),
        villageSlug: _villageSlug,
        spaceId: space,
        lot: spec['lot']?.toString(),
        onLeave: _exitInterior,
      );
      _interior = room;
      room.mount(_scene);
    }
    renderPanel();
  }

  void _exitInterior() {
    final interior = _interior;
    if (interior is VillageTavern) {
      interior.dispose();
    } else if (interior is VillageInterior) {
      interior.dispose();
    }
    _interior = null;
    _scene.innerHTML = ''.toJS;
    _mountFirstPerson(_fpContent);
    renderPanel();
  }

  // ------------------------------------------------------------------
  // API
  // ------------------------------------------------------------------

  String qs([Map<String, String> extra = const {}]) {
    final params = <String, String>{...extra};
    if (_villageSlug != null && _villageSlug!.isNotEmpty) {
      params['village'] = _villageSlug!;
    }
    return params.isEmpty
        ? ''
        : '?${params.entries.map((e) => '${e.key}=${Uri.encodeQueryComponent(e.value)}').join('&')}';
  }

  Future<Map<String, dynamic>?> getJson(String path) async {
    try {
      final data = await _client.getJson(path);
      return data;
    } catch (e) {
      TrellisLogger.debug('Village GET $path failed: $e');
      return null;
    }
  }

  Future<bool> postJson(String path, Map<String, dynamic> body) async {
    try {
      await _client.post(path, body: body);
      return true;
    } catch (e) {
      TrellisLogger.debug('Village POST $path failed: $e');
      return false;
    }
  }

  Future<void> refreshInfo() async {
    final info = await getJson('/village/info${qs()}');
    if (info == null || !_container.isConnected) return;
    final v = info['village'] as Map? ?? {};
    _memberCount = (info['member_count'] as num?)?.toInt() ?? 0;
    _guildCount = (info['guild_count'] as num?)?.toInt() ?? 0;
    _marketCount = (info['market'] as num?)?.toInt() ?? 0;
    _sceneTile = _sceneGen.generate(
      VillageSceneTileSpec(
        gx: 0,
        gy: 0,
        name: v['name']?.toString() ?? 'The Village',
        self: true,
        members: _memberCount,
        guilds: _guildCount,
        market: _marketCount,
        theme: info['theme']?.toString() ?? 'meadow',
        slug: _villageSlug,
      ),
      home: const VillageSceneHomeState(cottageCount: 6),
    );
    _subtitle.textContent =
        '${v['name'] ?? 'The Village'} · ${info['member_count'] ?? 0} villagers';
    // Server-configured theme (node admin setting) overrides site content.
    final themeName = info['theme']?.toString();
    if (_fp != null && themeName != null) {
      _fp!.theme = VillageTheme.byName(themeName);
    }
    await refreshMe();
    if (_container.isConnected) unawaited(refreshPanelData());
  }

  Future<void> refreshMe() async {
    _me = await getJson('/village/me${qs()}');
    if (_me == null) _me = {};
    // Presence keys are 'u<user_id>' for authenticated members.
    final uid = _me?['member']?['user_id'];
    _myKey = uid != null ? 'u$uid' : null;
  }

  Future<void> refreshPresence() async {
    final data = await getJson('/village/presence${qs()}');
    if (data == null || !_container.isConnected) return;
    final list = data['presence'] as List? ?? const [];
    _avatars.clear();
    for (final p in list) {
      if (p is Map) {
        final m = p.cast<String, dynamic>();
        _avatars[m['key']?.toString() ?? ''] = m;
      }
    }
    paintAvatars();
  }

  Future<void> sendPresence() async {
    await postJson('/village/presence${qs()}', {
      'x': _posX,
      'y': 0,
      'z': _posZ,
      'ry': _posRy,
      'name': VillagePrefs.avatarName(_fp?.theme.id ?? 'meadow'),
    });
  }

  // ------------------------------------------------------------------
  // Scene painting
  // ------------------------------------------------------------------

  void _removeAll(String selector) {
    final nodes = _scene.querySelectorAll(selector);
    for (var i = nodes.length - 1; i >= 0; i--) {
      (nodes.item(i) as Element?)?.remove();
    }
  }

  void paintBuildings() {
    _removeAll('.village-building');
    final tile = _sceneTile;
    if (tile == null) return;
    for (final e in tile.entities) {
      if (e.kind != 'core' || !_enterableIds.contains(e.id)) continue;
      final el = document.createElement('button') as HTMLButtonElement
        ..className = 'village-building${e.id == _activeSpace ? ' active' : ''}'
        ..type = 'button'
        ..style.left = '${50 + e.x * 4}%'
        ..style.top = '${50 + e.z * 4}%';
      final label = document.createElement('span') as HTMLSpanElement
        ..className = 'village-building-label'
        ..textContent = e.label;
      el.appendChild(label);
      el.onClick.listen((_) {
        _activeSpace = e.id;
        paintBuildings();
        renderPanel();
      });
      _scene.appendChild(el);
    }
  }

  void paintAvatars() {
    _removeAll('.village-avatar');
    _avatars.forEach((key, p) {
      final el = document.createElement('div') as HTMLDivElement
        ..className = 'village-avatar${key == _myKey ? ' me' : ''}'
        ..style.left =
            '${50 + ((p['x'] as num?)?.toDouble() ?? 0) * 4}%'
        ..style.top =
            '${50 + ((p['z'] as num?)?.toDouble() ?? 0) * 4}%';
      final dot = document.createElement('span') as HTMLSpanElement
        ..className = 'village-avatar-dot';
      final name = document.createElement('span') as HTMLSpanElement
        ..className = 'village-avatar-name'
        ..textContent = p['origin'] != null
            ? '${p['name'] ?? '?'} · ${p['origin']}'
            : (p['name'] ?? '?').toString();
      el.append(dot);
      el.append(name);
      _scene.appendChild(el);
    });
  }

  // ------------------------------------------------------------------
  // Panel
  // ------------------------------------------------------------------

  int _myRank() =>
      _roleRank[_me?['member']?['role']?.toString() ?? ''] ?? -1;

  /// Cheap synchronous paint — slots persist across calls so only
  /// changed rows/elements are touched. Network fetches live in
  /// [refreshPanelData]; call that when data may be stale.
  void renderPanel() {
    // FP views render no panel — the HUD owns join/journal/satchel.
    if (_view == 'firstPerson') return;
    if (_view == 'tavern') {
      _panel.textContent = '';
      _renderTavernPanel();
      return;
    }
    _ensurePanelSlots();
    _syncMembership();
    _syncPetitions();
    _syncRoster();
    _ensureBoard();
    _syncVitals();
  }

  /// Build the five persistent slot containers once, in display order.
  void _ensurePanelSlots() {
    if (_panelBuilt) return;
    _panelBuilt = true;
    _slotMembership = document.createElement('div') as HTMLDivElement;
    _slotPetitions = document.createElement('div') as HTMLDivElement;
    _slotRoster = document.createElement('div') as HTMLDivElement;
    _slotBoard = document.createElement('div') as HTMLDivElement;
    _slotVitals = document.createElement('div') as HTMLDivElement;
    for (final s in [
      _slotMembership,
      _slotPetitions,
      _slotRoster,
      _slotBoard,
      _slotVitals,
    ]) {
      _panel.appendChild(s);
    }
  }

  /// Fetch every panel dataset once, then repaint. This is the ONLY
  /// panel path that hits the network — previously every renderPanel()
  /// (including space clicks) refetched members/vouches/petitions/
  /// vitals/board.
  Future<void> refreshPanelData() async {
    // Only the top-down view has the slot panel; tavern/fp render
    // their own surfaces.
    if (_view != 'topDown') {
      renderPanel();
      return;
    }
    final elderPlus = _myRank() >= _roleRank['elder']!;
    final buildings = <String>[
      'tavern',
      if (_memberCount >= 2) 'smithy',
      if (_memberCount >= 3) 'mill',
      if (_memberCount >= 4) 'school',
      if (_memberCount >= 5) 'market',
      if (_memberCount >= 6) 'shop',
      if (_memberCount >= 8) 'watchtower',
      if (_memberCount >= 10) 'chapel',
    ];
    final results = await Future.wait([
      getJson('/village/members${qs()}'),
      getJson('/village/vouches${qs()}'),
      if (elderPlus) getJson('/village/petitions${qs()}'),
      getJson('/village/vitals${qs({'buildings': buildings.join(',')})}'),
    ]);
    if (!_container.isConnected) return;
    _members = _listOf(results[0], 'members');
    _vouches = _listOf(results[1], 'vouches');
    _petitions = elderPlus ? _listOf(results[2], 'petitions') : const [];
    final vit = results[3] is Map
        ? (results[3] as Map).cast<String, dynamic>()['vitals']
        : null;
    _vitals = vit is Map ? vit.cast<String, dynamic>() : null;
    renderPanel();
  }

  List<Map<String, dynamic>> _listOf(Object? res, String key) =>
      res is Map
          ? ((res[key] as List? ?? const [])
              .whereType<Map>()
              .map((e) => e.cast<String, dynamic>())
              .toList())
          : const [];

  int _memberCount = 0;

  /// Fetch one civic space's board items into the cache.
  void _loadBoard(String spaceId) {
    if (_boardItems.containsKey(spaceId) ||
        !_boardLoading.add(spaceId)) {
      return;
    }
    final ep = _boardSpaces[spaceId]!.$2;
    final key = _boardSpaces[spaceId]!.$3;
    getJson('$ep${qs()}').then((data) {
      _boardLoading.remove(spaceId);
      if (!_container.isConnected) return;
      _boardItems[spaceId] = data == null
          ? const []
          : ((data[key] as List? ?? const [])
              .whereType<Map>()
              .map((e) => e.cast<String, dynamic>())
              .toList());
      if (_boardSpaceId == spaceId) _syncBoardList();
    });
  }

  // ------------------------------------------------------------------
  // Slot syncs — each touches DOM only when its data changed.
  // ------------------------------------------------------------------

  String? _membershipSig;

  void _syncMembership() {
    final slot = _slotMembership;
    final member = _me?['member'] as Map?;
    final sig = member == null
        ? 'visitor:${_me?['petition']?['status']}'
        : 'member:${member['role']}:${member['reputation']}';
    if (sig == _membershipSig) return;
    _membershipSig = sig;
    slot.textContent = '';
    final bar = document.createElement('div') as HTMLDivElement
      ..className = 'village-membership';
    if (member == null) {
      final petition = _me?['petition'] as Map?;
      final status = petition?['status']?.toString();
      bar.appendChild(document.createElement('span') as HTMLSpanElement
        ..className = 'village-hint'
        ..textContent = status == 'pending'
            ? 'Petition pending — the elders will decide.'
            : status == 'denied'
                ? 'Not a villager (last petition denied).'
                : 'Visitors may petition from the village widget on the dashboard.');
    } else {
      bar.appendChild(document.createElement('span') as HTMLSpanElement
        ..className = 'village-role'
        ..textContent =
            '${member['role']} · ${(member['reputation'] as num?)?.toStringAsFixed(0) ?? '0'} rep');
    }
    slot.appendChild(bar);
  }

  /// Elder/reeve queue: pending join petitions awaiting a decision —
  /// rows diff by petition id so decisions don't rebuild siblings.
  void _syncPetitions() {
    final slot = _slotPetitions;
    final petitions = _petitions;
    if (_myRank() < _roleRank['elder']! || petitions == null) {
      slot.textContent = '';
      _petitionRows.clear();
      _petitionSigs.clear();
      return;
    }
    final pending = petitions
        .where((p) => p['status']?.toString() == 'pending')
        .toList();
    if (pending.isEmpty) {
      slot.textContent = '';
      _petitionRows.clear();
      _petitionSigs.clear();
      return;
    }

    var box = slot.firstChild as HTMLDivElement?;
    if (box == null || !box.classList.contains('village-board')) {
      slot.textContent = '';
      box = document.createElement('div') as HTMLDivElement
        ..className = 'village-board';
      box.appendChild(document.createElement('h4') as HTMLHeadingElement
        ..className = 'village-subhead'
        ..textContent = 'Petition queue');
      slot.appendChild(box);
    }

    final live = <int>{};
    final ordered = <int>[];
    for (final p in pending) {
      final id = p['id'] is int ? p['id'] as int : int.tryParse('${p['id']}');
      if (id == null) continue;
      live.add(id);
      ordered.add(id);
      final sig = '${p['user_name']}|${p['message']}';
      var row = _petitionRows[id];
      if (row == null || _petitionSigs[id] != sig) {
        row?.remove();
        row = _petitionCard(p, id);
        _petitionRows[id] = row;
        _petitionSigs[id] = sig;
      }
      // Keep petition rows after the h4 subhead, in order.
      final ref = box.children.length > ordered.length
          ? box.children.item(ordered.length)
          : null;
      if (ref != row) box.insertBefore(row, ref);
    }
    for (final id in _petitionRows.keys.toList()) {
      if (!live.contains(id)) {
        _petitionRows.remove(id)?.remove();
        _petitionSigs.remove(id);
      }
    }
  }

  HTMLDivElement _petitionCard(Map<String, dynamic> m, int id) {
    final row = document.createElement('div') as HTMLDivElement
      ..className = 'village-card village-petition';
    final who = m['user_name']?.toString() ?? 'a visitor';
    final msg = m['message']?.toString() ?? '';
    row.appendChild(document.createElement('span') as HTMLSpanElement
      ..className = 'village-hint'
      ..textContent = msg.isEmpty ? who : '$who — "$msg"');
    for (final (decision, label) in [
      ('approve', 'Approve'),
      ('deny', 'Deny'),
    ]) {
      final btn = document.createElement('button') as HTMLButtonElement
        ..className = 'village-btn'
        ..type = 'button'
        ..textContent = label;
      btn.onClick.listen((_) async {
        btn.disabled = true;
        final ok = await postJson(
            '/village/petitions/$id/$decision${qs()}', {});
        if (ok) {
          unawaited(refreshPanelData());
        } else {
          btn.disabled = false;
        }
      });
      row.appendChild(btn);
    }
    return row;
  }

  /// Vitals bars — fills update in place; the box builds once.
  void _syncVitals() {
    final slot = _slotVitals;
    final v = _vitals;
    if (v == null || v.isEmpty) {
      slot.textContent = '';
      _vitalFills.clear();
      _vitalVals.clear();
      _vitalNpcNote = null;
      return;
    }
    var box = slot.firstChild as HTMLDivElement?;
    if (box == null || !box.classList.contains('village-board')) {
      slot.textContent = '';
      box = document.createElement('div') as HTMLDivElement
        ..className = 'village-board';
      box.appendChild(document.createElement('h4') as HTMLHeadingElement
        ..className = 'village-subhead'
        ..textContent = 'Village vitals');
      for (final (key, label) in [
        ('food', 'Food'),
        ('water', 'Water'),
        ('shelter', 'Shelter'),
        ('morale', 'Morale'),
      ]) {
        final row = document.createElement('div') as HTMLDivElement
          ..className = 'village-vital';
        row.appendChild(document.createElement('span') as HTMLSpanElement
          ..className = 'village-vital-label'
          ..textContent = label);
        final bar = document.createElement('div') as HTMLDivElement
          ..className = 'village-vital-bar';
        final fill = document.createElement('div') as HTMLDivElement
          ..className = 'village-vital-fill';
        bar.appendChild(fill);
        row.appendChild(bar);
        final val = document.createElement('span') as HTMLSpanElement
          ..className = 'village-vital-val';
        row.appendChild(val);
        box.appendChild(row);
        _vitalFills[key] = fill;
        _vitalVals[key] = val;
      }
      _vitalNpcNote = document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint';
      box.appendChild(_vitalNpcNote!);
      slot.appendChild(box);
    }
    for (final key in ['food', 'water', 'shelter', 'morale']) {
      final val = ((v[key] as num?)?.toDouble() ?? 0).clamp(0, 100);
      final pct = '${val.round()}%';
      final fill = _vitalFills[key];
      if (fill != null) {
        if (fill.style.width != pct) fill.style.width = pct;
        fill.classList.toggle('low', val < 30);
      }
      final valEl = _vitalVals[key];
      if (valEl != null && valEl.textContent != '${val.round()}') {
        valEl.textContent = '${val.round()}';
      }
    }
    final npcs = (v['npcs'] as num?)?.toInt();
    final note = _vitalNpcNote;
    if (note != null) {
      final text = npcs != null ? '$npcs villagers make their living here.' : '';
      if (note.textContent != text) note.textContent = text;
    }
  }

  /// Tavern view panel — village identity + petition/visit actions are
  /// handled inside the 3D scene overlay; here we show membership state.
  void _renderTavernPanel() {
    final bar = document.createElement('div') as HTMLDivElement
      ..className = 'village-membership';
    final member = _me?['member'] as Map?;
    if (member == null) {
      final petition = _me?['petition'] as Map?;
      final status = petition?['status']?.toString();
      final actionable = petition == null || status == 'denied';
      bar.appendChild(document.createElement('span') as HTMLSpanElement
        ..className = 'village-hint'
        ..textContent = status == 'pending'
            ? 'Petition pending — the elders will decide.'
            : actionable
                ? (_client.token != null
                    ? 'Signed in — petition the tavern keeper to join.'
                    : 'Create an account or sign in to petition the tavern keeper.')
                : 'Not a villager (last petition denied).');
      if (actionable) {
        final actions = document.createElement('div') as HTMLDivElement
          ..className = 'village-tabs';
        if (_client.token != null) {
          final btn = document.createElement('button') as HTMLButtonElement
            ..className = 'village-btn'
            ..type = 'button'
            ..textContent = 'Petition to join';
          btn.onClick.listen((_) async {
            btn.disabled = true;
            final ok = await postJson(
                '/village/join${qs()}', {'message': 'Petitioned at the tavern.'});
            if (ok) {
              await refreshMe();
              if (_container.isConnected) renderPanel();
            } else {
              btn.disabled = false;
            }
          });
          actions.appendChild(btn);
        } else {
          // ?next= carries the post-auth landing through the shared
          // login modal — new villagers land in their domicile.
          final link = document.createElement('a') as HTMLAnchorElement
            ..className = 'village-btn'
            ..href = '/?next=/domicile'
            ..textContent = 'Create account';
          actions.appendChild(link);
          final signin = document.createElement('a') as HTMLAnchorElement
            ..className = 'village-btn'
            ..href = '/?next=/domicile'
            ..textContent = 'Sign in';
          actions.appendChild(signin);
        }
        bar.appendChild(actions);
      }
    } else {
      bar.appendChild(document.createElement('span') as HTMLSpanElement
        ..className = 'village-role'
        ..textContent =
            '${member['role']} · ${(member['reputation'] as num?)?.toStringAsFixed(0) ?? '0'} rep');
    }
    _panel.appendChild(bar);
  }

  /// Civic spaces that carry a shared board — same endpoints the
  /// dashboard widget's Village board uses.
  static const _boardSpaces = {
    'bulletin_board': ('Board', '/village/posts', 'posts'),
    'hall': ('Hall', '/village/events', 'events'),
    'commons': ('Commons', '/village/resources', 'resources'),
    'guild_hall': ('Guild Hall', '/village/guild', 'listings'),
  };

  /// Space content for the active civic building — the board slot is
  /// rebuilt only when the active space changes (a layout change); the
  /// compose form persists across data refreshes so drafts survive.
  void _ensureBoard() {
    final space = _boardSpaces[_activeSpace];
    if (space == null) {
      if (_boardSpaceId != null) {
        _slotBoard.textContent = '';
        _boardSpaceId = null;
        _boardList = null;
        _boardRows.clear();
        _boardSigs.clear();
      }
      return;
    }
    if (_boardSpaceId == _activeSpace) {
      _syncBoardList();
      return;
    }
    // Space changed — rebuild the slot (head + compose form + list).
    _boardSpaceId = _activeSpace;
    _boardRows.clear();
    _boardSigs.clear();
    _slotBoard.textContent = '';
    final (label, ep, key) = space;
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'village-board';
    box.appendChild(document.createElement('h4') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..textContent = '$label notices'
      ..style.marginTop = '12px');
    final list = document.createElement('div') as HTMLDivElement
      ..className = 'village-list'
      ..textContent = 'Loading…';
    _boardList = list;
    box.appendChild(list);

    // Compose — same role gates as the dashboard board; the server
    // enforces, we surface its refusal.
    final form = document.createElement('form') as HTMLFormElement
      ..className = 'village-compose';
    final titleInput = document.createElement('input') as HTMLInputElement
      ..className = 'village-input'
      ..placeholder = 'Title'
      ..required = true;
    final bodyInput = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'village-input'
      ..placeholder = 'Share with the village…'
      ..rows = 2;
    final submit = document.createElement('button') as HTMLButtonElement
      ..className = 'village-btn'
      ..type = 'submit'
      ..textContent = 'Post';
    final status = document.createElement('p') as HTMLParagraphElement
      ..className = 'village-status';
    form.append(titleInput);
    form.append(bodyInput);
    form.append(submit);
    form.append(status);
    box.appendChild(form);
    _slotBoard.appendChild(box);

    form.onSubmit.listen((event) async {
      event.preventDefault();
      submit.disabled = true;
      status.textContent = '';
      final ok = await postJson('$ep${qs()}', {
        'title': titleInput.value,
        'body': bodyInput.value,
        if (_activeSpace == 'commons') 'kind': 'note',
        if (_activeSpace == 'guild_hall') 'kind': 'showcase',
      });
      status.textContent = ok
          ? ''
          : switch (_activeSpace) {
              'guild_hall' => 'Guild Hall requires denizen or higher.',
              'hall' => 'The Hall requires steward or higher.',
              _ => 'Requires sojourner or higher — or sign in.',
            };
      if (ok) {
        form.reset();
        _boardItems.remove(_activeSpace);
        _loadBoard(_activeSpace);
      }
      submit.disabled = false;
    });

    _loadBoard(_activeSpace);
  }

  /// Diff cached board items into the list — new posts insert, edits
  /// rebuild only that card.
  void _syncBoardList() {
    final list = _boardList;
    final spaceId = _boardSpaceId;
    if (list == null || spaceId == null) return;
    final items = _boardItems[spaceId];
    if (items == null) return; // still loading — 'Loading…' stays
    // First sync for this space: drop the 'Loading…' text node.
    final first = list.firstChild;
    if (first != null && first.nodeType == 3) {
      first.parentNode?.removeChild(first);
    }
    final live = <String>{};
    final ordered = <String>[];
    for (final m in items) {
      final key = _boardKey(m);
      live.add(key);
      ordered.add(key);
      final sig = _boardSig(m);
      var row = _boardRows[key];
      if (row == null || _boardSigs[key] != sig) {
        row?.remove();
        row = _boardCard(m);
        _boardRows[key] = row;
        _boardSigs[key] = sig;
      }
      // Rows sit after the 'Loading…'/empty note position — insert at
      // index = number of rows placed so far.
      final ref = list.children.length > ordered.length - 1
          ? list.children.item(ordered.length - 1)
          : null;
      if (ref != row) list.insertBefore(row, ref);
    }
    for (final k in _boardRows.keys.toList()) {
      if (!live.contains(k)) {
        _boardRows.remove(k)?.remove();
        _boardSigs.remove(k);
      }
    }
    // Empty note.
    var empty = list.querySelector('.village-empty');
    if (items.isEmpty) {
      if (empty == null) {
        empty = document.createElement('p') as HTMLParagraphElement
          ..className = 'village-empty'
          ..textContent = 'Nothing here yet — be the first to share.';
        list.appendChild(empty);
      }
    } else {
      empty?.remove();
    }
  }

  String _boardKey(Map<String, dynamic> m) =>
      '${m['id'] ?? '${m['title']}|${m['created_at']}'}';

  String _boardSig(Map<String, dynamic> m) =>
      '${m['title']}|${m['author_name'] ?? m['name']}|'
      '${m['body'] ?? m['description']}|${m['created_at']}';

  HTMLDivElement _boardCard(Map<String, dynamic> m) {
    final cardEl = document.createElement('div') as HTMLDivElement
      ..className = 'village-card';
    cardEl.appendChild(document.createElement('strong') as HTMLElement
      ..textContent = (m['title'] ?? '').toString());
    final created = (m['created_at'] ?? '').toString();
    final meta = <String>[
      if ((m['author_name'] ?? m['name']) != null)
        (m['author_name'] ?? m['name']).toString(),
      if (created.length >= 10) created.substring(0, 10),
    ];
    if (meta.isNotEmpty) {
      cardEl.appendChild(document.createElement('span') as HTMLSpanElement
        ..className = 'village-card-meta'
        ..textContent = meta.join(' · '));
    }
    final bodyText = (m['body'] ?? m['description'] ?? '').toString();
    if (bodyText.isNotEmpty) {
      cardEl.appendChild(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-card-body'
        ..textContent = bodyText);
    }
    return cardEl;
  }

  /// Roster + pending vouches — member cards diff by user_id, vouch
  /// rows by vouch id; both render from the refreshPanelData() cache.
  void _syncRoster() {
    final slot = _slotRoster;
    final members = _members;
    if (members == null) {
      // First fetch in flight — show a hint until data lands.
      if (slot.firstChild == null) {
        slot.appendChild(document.createElement('p') as HTMLParagraphElement
          ..className = 'village-hint'
          ..textContent = 'Loading villagers…');
      }
      return;
    }

    // Member list container — built once, persists.
    var list = slot.querySelector('.village-list') as HTMLDivElement?;
    if (list == null) {
      slot.textContent = '';
      list = document.createElement('div') as HTMLDivElement
        ..className = 'village-list';
      slot.appendChild(list);
      _vouchList = document.createElement('div') as HTMLDivElement;
      slot.appendChild(_vouchList!);
      _memberRows.clear();
      _memberSigs.clear();
      _vouchRows.clear();
    }

    final live = <String>{};
    final ordered = <String>[];
    if (members.isEmpty) {
      var empty = list.querySelector('.village-empty');
      if (empty == null) {
        empty = document.createElement('p') as HTMLParagraphElement
          ..className = 'village-empty'
          ..textContent = 'No villagers yet.';
        list.appendChild(empty);
      }
    } else {
      list.querySelector('.village-empty')?.remove();
      for (final m in members) {
        final key = '${m['user_id'] ?? m['name'] ?? ordered.length}';
        live.add(key);
        ordered.add(key);
        final sig =
            '${m['name']}|${m['role']}|${m['reputation']}|${m['user_id']}';
        var card = _memberRows[key];
        if (card == null || _memberSigs[key] != sig) {
          card?.remove();
          card = _memberCard(m, key);
          _memberRows[key] = card;
          _memberSigs[key] = sig;
        }
        final ref = list.children.length > ordered.length - 1
            ? list.children.item(ordered.length - 1)
            : null;
        if (ref != card) list.insertBefore(card, ref);
      }
    }
    for (final k in _memberRows.keys.toList()) {
      if (!live.contains(k)) {
        _memberRows.remove(k)?.remove();
        _memberSigs.remove(k);
      }
    }

    _syncVouches();
  }

  HTMLDivElement _memberCard(Map<String, dynamic> m, String key) {
    final card = document.createElement('div') as HTMLDivElement
      ..className = 'village-card village-member';
    card.appendChild(document.createElement('strong') as HTMLElement
      ..textContent = (m['name'] ?? 'Villager').toString());
    card.appendChild(document.createElement('span') as HTMLSpanElement
      ..className = 'village-card-meta'
      ..textContent =
          '${m['role']} · ${(m['reputation'] as num?)?.toStringAsFixed(0) ?? '0'} rep');

    // Vouch button for denizens+
    final uid = m['user_id'];
    final myUid = _me?['member']?['user_id'];
    if (_myRank() >= _roleRank['denizen']! &&
        uid != null &&
        '$myUid' != '$uid') {
      final vouch = document.createElement('button') as HTMLButtonElement
        ..className = 'village-btn village-vouch'
        ..type = 'button'
        ..textContent = 'Vouch';
      vouch.onClick.listen((_) async {
        vouch.disabled = true;
        final ok = await postJson('/village/vouch', {'user_id': uid});
        vouch.textContent = ok ? 'Vouched' : 'Failed';
        vouch.disabled = !ok;
      });
      card.appendChild(vouch);
    }
    return card;
  }

  /// Pending vouches the current member can resolve — diffed by id.
  void _syncVouches() {
    final vlist = _vouchList;
    if (vlist == null) return;
    final vouches = _vouches ?? const [];
    final pending = vouches
        .where((v) => v['status']?.toString() == 'pending')
        .toList();
    if (pending.isEmpty) {
      vlist.textContent = '';
      _vouchRows.clear();
      return;
    }

    var head = vlist.querySelector('.village-subhead');
    if (head == null) {
      vlist.textContent = '';
      _vouchRows.clear();
      head = document.createElement('h4') as HTMLHeadingElement
        ..className = 'village-subhead'
        ..textContent = 'Your vouches';
      vlist.appendChild(head);
    }

    final live = <int>{};
    final ordered = <int>[];
    for (final v in pending) {
      final id = v['id'] is int ? v['id'] as int : int.tryParse('${v['id']}');
      if (id == null) continue;
      live.add(id);
      ordered.add(id);
      var row = _vouchRows[id];
      if (row == null) {
        row = _vouchRow(v, id);
        _vouchRows[id] = row;
      }
      final ref = vlist.children.length > ordered.length
          ? vlist.children.item(ordered.length)
          : null;
      if (ref != row) vlist.insertBefore(row, ref);
    }
    for (final id in _vouchRows.keys.toList()) {
      if (!live.contains(id)) {
        _vouchRows.remove(id)?.remove();
      }
    }
  }

  HTMLDivElement _vouchRow(Map<String, dynamic> v, int id) {
    final row = document.createElement('div') as HTMLDivElement
      ..className = 'village-card village-vouch-row';
    row.appendChild(document.createElement('span') as HTMLSpanElement
      ..textContent = 'Stake ${v['amount']} — pending resolution');
    for (final resolution in ['fulfilled', 'betrayed']) {
      final btn = document.createElement('button') as HTMLButtonElement
        ..className = 'village-btn'
        ..type = 'button'
        ..textContent = resolution;
      btn.onClick.listen((_) async {
        btn.disabled = true;
        await postJson('/village/vouches/$id/resolve', {
          'status': resolution,
        });
        unawaited(refreshPanelData());
      });
      row.appendChild(btn);
    }
    return row;
  }

  // ------------------------------------------------------------------
  // Movement: WASD / arrows walk the avatar around the village
  // ------------------------------------------------------------------

  void _onKey(KeyboardEvent e) {
    if (e.type != 'keydown') return;
    const speed = 0.6;
    var dx = 0.0, dz = 0.0;
    final key = e.key;
    if (key == 'w' || key == 'W' || key == 'ArrowUp') {
      dz -= speed;
    } else if (key == 's' || key == 'S' || key == 'ArrowDown') {
      dz += speed;
    } else if (key == 'a' || key == 'A' || key == 'ArrowLeft') {
      dx -= speed;
      _posRy = -1.57;
    } else if (key == 'd' || key == 'D' || key == 'ArrowRight') {
      dx += speed;
      _posRy = 1.57;
    } else {
      return;
    }
    e.preventDefault();
    _posX = (_posX + dx).clamp(-9.0, 9.0);
    _posZ = (_posZ + dz).clamp(-9.0, 9.0);
    // Optimistic local paint; server echo arrives via presence refresh.
    _avatars[_myKey ?? 'me'] = {
      'key': _myKey ?? 'me',
      'name': 'You',
      'x': _posX,
      'z': _posZ,
      'ry': _posRy,
    };
    paintAvatars();
  }

  // ------------------------------------------------------------------
  // Realtime + polling fallback
  // ------------------------------------------------------------------

  void _connectRealtime() {
    try {
      final realtime = locator.get<RealtimeService>();
      if (!realtime.isLive) return;
      realtime.subscribe('village-presence.$_host');
      realtime.subscribe('village-updates.$_host');
      _realtimeSub = realtime.events.listen((event) {
        final name = (event['event'] ?? event['type'])?.toString() ?? '';
        if (!_container.isConnected) return;
        if (name == 'village-presence') {
          unawaited(refreshPresence());
        } else if (name == 'village-updated') {
          unawaited(refreshPresence());
          unawaited(refreshInfo());
        }
      });
    } catch (_) {
      // No realtime service (isolated tests) — polling below covers it.
    }
  }

  void _startTimers() {
    // Presence heartbeat + refresh; cheap REST fallback when sockets are down.
    _heartbeat = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!_container.isConnected || document.hidden) return;
      unawaited(sendPresence());
      unawaited(refreshPresence());
    });
    _refreshTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (!_container.isConnected || document.hidden) return;
      unawaited(refreshInfo());
    });

    onWidgetRemoved(_container, () {
      _heartbeat?.cancel();
      _refreshTimer?.cancel();
      unawaited(_realtimeSub?.cancel() ?? Future.value());
      _fp?.dispose();
    });
  }
}

/// Adapts [_VillageScene]'s API helpers to the [VillageFpApi] surface used
/// by the first-person renderer.
class _SceneApi implements VillageFpApi {
  _SceneApi(this._scene);

  final _VillageScene _scene;

  @override
  Future<Map<String, dynamic>> getJson(String path) async {
    return await _scene.getJson(path) ?? <String, dynamic>{};
  }

  @override
  Future<Map<String, dynamic>?> post(String path,
      {Map<String, dynamic>? body}) async {
    try {
      return await _scene._client.postJson(path, body: body ?? const {});
    } catch (_) {
      return null;
    }
  }

  @override
  bool get isAuthenticated => _scene._client.token != null;

  @override
  void Function()? get logout =>
      () => portalSignOut(_scene._client);
}
