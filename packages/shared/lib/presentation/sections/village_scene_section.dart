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

  Element mount() {
    final content = section.content is Map
        ? (section.content as Map).cast<String, dynamic>()
        : <String, dynamic>{};
    _villageSlug = content['village']?.toString();
    _view = content['view']?.toString() ?? 'topDown';

    final apiMeta =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiMeta == null) {
      return document.createElement('div');
    }
    _client = ApiClient(baseUrl: apiMeta.content)..initializeFromStorage();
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
    if (_container.isConnected) renderPanel();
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

  void renderPanel() {
    // FP views render no panel — the HUD owns join/journal/satchel.
    if (_view == 'firstPerson') return;
    _panel.textContent = '';
    if (_view == 'tavern') {
      _renderTavernPanel();
      return;
    }
    // Petition/join, village chat and space sharing live in the HUD
    // village widget — the public page only shows standing + roster.
    _renderMembershipBar();
    _renderPetitionQueue();
    final roster = document.createElement('div') as HTMLDivElement;
    _panel.appendChild(roster);
    _renderMembers(roster);
    _renderSpaceBoard(_panel);
    _renderVitals();
  }

  int _memberCount = 0;

  /// Elder/reeve queue: pending join petitions awaiting a decision —
  /// same surface as the dashboard widget's petition queue.
  void _renderPetitionQueue() {
    if (_myRank() < _roleRank['elder']!) return;
    getJson('/village/petitions${qs()}').then((data) {
      if (!_container.isConnected) return;
      final list = (data?['petitions'] as List? ?? const [])
          .whereType<Map>()
          .where((p) => p['status']?.toString() == 'pending')
          .toList();
      if (list.isEmpty) return;
      final box = document.createElement('div') as HTMLDivElement
        ..className = 'village-board';
      box.appendChild(document.createElement('h4') as HTMLHeadingElement
        ..className = 'village-subhead'
        ..textContent = 'Petition queue');
      for (final p in list) {
        final m = p.cast<String, dynamic>();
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
                '/village/petitions/${m['id']}/$decision${qs()}', {});
            if (ok) {
              renderPanel();
            } else {
              btn.disabled = false;
            }
          });
          row.appendChild(btn);
        }
        box.appendChild(row);
      }
      _panel.appendChild(box);
    });
  }

  /// Vitals bars — the settlement's needs ticking server-side. Civic
  /// unlocks mirror the dashboard widget's member-count thresholds.
  void _renderVitals() {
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
    getJson('/village/vitals${qs({'buildings': buildings.join(',')})}').then((data) {
      if (!_container.isConnected) return;
      final v = (data?['vitals'] as Map?)?.cast<String, dynamic>() ?? {};
      if (v.isEmpty) return;
      final box = document.createElement('div') as HTMLDivElement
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
        final val = ((v[key] as num?)?.toDouble() ?? 0).clamp(0, 100);
        final row = document.createElement('div') as HTMLDivElement
          ..className = 'village-vital';
        row.appendChild(document.createElement('span') as HTMLSpanElement
          ..className = 'village-vital-label'
          ..textContent = label);
        final bar = document.createElement('div') as HTMLDivElement
          ..className = 'village-vital-bar';
        final fill = document.createElement('div') as HTMLDivElement
          ..className = 'village-vital-fill${val < 30 ? ' low' : ''}'
          ..style.width = '${val.round()}%';
        bar.appendChild(fill);
        row.appendChild(bar);
        row.appendChild(document.createElement('span') as HTMLSpanElement
          ..className = 'village-vital-val'
          ..textContent = '${val.round()}');
        box.appendChild(row);
      }
      final npcs = (v['npcs'] as num?)?.toInt();
      if (npcs != null) {
        box.appendChild(document.createElement('p') as HTMLParagraphElement
          ..className = 'village-hint'
          ..textContent = '$npcs villagers make their living here.');
      }
      _panel.appendChild(box);
    });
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

  void _renderMembershipBar() {
    final bar = document.createElement('div') as HTMLDivElement
      ..className = 'village-membership';
    final member = _me?['member'] as Map?;
    if (member == null) {
      // Joining is a HUD action now — show standing only.
      final petition = _me?['petition'] as Map?;
      bar.appendChild(document.createElement('span') as HTMLSpanElement
        ..className = 'village-hint'
        ..textContent = petition?['status'] == 'pending'
            ? 'Petition pending — the elders will decide.'
            : petition?['status'] == 'denied'
                ? 'Not a villager (last petition denied).'
                : 'Visitors may petition from the village widget on the dashboard.');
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

  /// Space content for the active civic building — walking to the
  /// board/hall/commons/guild hall and pressing E (or clicking the
  /// building in top-down) surfaces its notices in the panel.
  void _renderSpaceBoard(HTMLDivElement parent) {
    final space = _boardSpaces[_activeSpace];
    if (space == null) return;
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
    parent.appendChild(box);

    void load() {
      getJson('$ep${qs()}').then((data) {
        if (!list.isConnected) return;
        list.textContent = '';
        final items = (data?[key] as List? ?? const [])
            .whereType<Map>()
            .toList();
        if (items.isEmpty) {
          list.appendChild(document.createElement('p') as HTMLParagraphElement
            ..className = 'village-empty'
            ..textContent = 'Nothing here yet — be the first to share.');
        }
        for (final item in items) {
          list.appendChild(_boardCard(item.cast<String, dynamic>()));
        }
      });
    }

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
        load();
      }
      submit.disabled = false;
    });

    load();
  }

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

  void _renderMembers(HTMLDivElement body) {
    final loading = document.createElement('p') as HTMLParagraphElement
      ..className = 'village-hint'
      ..textContent = 'Loading villagers…';
    body.appendChild(loading);
    getJson('/village/members${qs()}').then((data) {
      if (!_container.isConnected) return;
      body.textContent = '';
      final list = document.createElement('div') as HTMLDivElement
        ..className = 'village-list';
      body.appendChild(list);
      final members = data?['members'] as List? ?? const [];
      if (members.isEmpty) {
        list.appendChild(document.createElement('p') as HTMLParagraphElement
          ..className = 'village-empty'
          ..textContent = 'No villagers yet.');
        return;
      }
      for (final m in members) {
        if (m is! Map) continue;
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
        list.appendChild(card);
      }
      _renderMyVouches(list);
    });
  }

  void _renderMyVouches(HTMLDivElement list) {
    getJson('/village/vouches${qs()}').then((data) {
      if (!_container.isConnected) return;
      final vouches = (data?['vouches'] as List? ?? const [])
          .whereType<Map>()
          .toList();
      final pending = vouches
          .where((v) => v['status']?.toString() == 'pending')
          .toList();
      if (pending.isEmpty) return;
      list.appendChild(document.createElement('h4') as HTMLHeadingElement
        ..className = 'village-subhead'
        ..textContent = 'Your vouches');
      for (final v in pending) {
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
            await postJson('/village/vouches/${v['id']}/resolve', {
              'status': resolution,
            });
            renderPanel();
          });
          row.appendChild(btn);
        }
        list.appendChild(row);
      }
    });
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
