library trellis_shared.presentation.sections.village_scene;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart';

import '../../application/services/realtime_service.dart';
import '../../application/services/service_locator.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import '../../widgets/village/village_prefs.dart';
import '../../widgets/widget_lifecycle.dart';
import '../village/village_first_person.dart';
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

  // Buildings: fixed world positions (x east, z south).
  static const _buildings = <String, Map<String, Object>>{
    'bulletin_board': {'label': 'Bulletin Board', 'x': -6.0, 'z': -6.0},
    'hall': {'label': 'The Hall', 'x': 0.0, 'z': -7.0},
    'commons': {'label': 'The Commons', 'x': -8.0, 'z': 2.0},
    'guild_hall': {'label': 'Guild Hall', 'x': 8.0, 'z': 2.0},
  };

  late final ApiClient _client;
  late final String _host;
  String? _villageSlug;
  String _view = 'topDown';
  VillageFirstPerson? _fp;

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

    _container = document.createElement('div') as HTMLDivElement
      ..className = 'village-scene trellis-widget-content';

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
    _container.appendChild(header);

    final body = document.createElement('div') as HTMLDivElement
      ..className = 'village-body';
    _container.appendChild(body);

    _scene = document.createElement('div') as HTMLDivElement
      ..className = 'village-ground';
    _scene.tabIndex = 0;
    body.appendChild(_scene);

    _panel = document.createElement('div') as HTMLDivElement
      ..className = 'village-panel';
    body.appendChild(_panel);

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
      );
      tavern.mount(_scene);
      onWidgetRemoved(_container, () => tavern.dispose());
      unawaited(refreshInfo());
    } else if (_view == 'firstPerson') {
      _scene.classList.add('village-fp-host');
      _fp = VillageFirstPerson(
        api: _SceneApi(this),
        villageSlug: _villageSlug,
        theme: VillageTheme.byName(content['theme']?.toString()),
        spawnX: spawnX,
        spawnZ: spawnZ,
        onOpenSpace: (space) {
          _activeSpace = space;
          paintBuildings();
          renderPanel();
        },
      );
      _fp!.mount(_scene);
      onWidgetRemoved(_container, () => _fp?.dispose());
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
    _buildings.forEach((key, b) {
      final el = document.createElement('button') as HTMLButtonElement
        ..className = 'village-building${key == _activeSpace ? ' active' : ''}'
        ..type = 'button'
        ..style.left = '${50 + (b['x'] as double) * 4}%'
        ..style.top = '${50 + (b['z'] as double) * 4}%';
      final label = document.createElement('span') as HTMLSpanElement
        ..className = 'village-building-label'
        ..textContent = b['label'] as String;
      el.appendChild(label);
      el.onClick.listen((_) {
        _activeSpace = key;
        paintBuildings();
        renderPanel();
      });
      _scene.appendChild(el);
    });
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
    _panel.textContent = '';
    if (_view == 'tavern') {
      _renderTavernPanel();
      return;
    }
    _renderMembershipBar();
    _renderSpaceTabs();
    _renderSpaceBody();
  }

  /// Tavern view panel — village identity + petition/visit actions are
  /// handled inside the 3D scene overlay; here we show membership state.
  void _renderTavernPanel() {
    final bar = document.createElement('div') as HTMLDivElement
      ..className = 'village-membership';
    final member = _me?['member'] as Map?;
    if (member == null) {
      final petition = _me?['petition'] as Map?;
      bar.appendChild(document.createElement('span') as HTMLSpanElement
        ..className = 'village-hint'
        ..textContent = petition?['status'] == 'pending'
            ? 'Petition pending — the elders will decide.'
            : petition?['status'] == 'denied'
                ? 'Not a villager (last petition denied).'
                : 'Sign in and petition the tavern keeper to join this village.');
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
      final petition = _me?['petition'] as Map?;
      if (petition?['status'] == 'pending') {
        bar.appendChild(document.createElement('span') as HTMLSpanElement
          ..className = 'village-hint'
          ..textContent = 'Petition pending — the elders will decide.');
      } else {
        final join = document.createElement('button') as HTMLButtonElement
          ..className = 'village-btn'
          ..type = 'button'
          ..textContent = 'Petition to Join';
        join.onClick.listen((_) async {
          join.disabled = true;
          final body = <String, dynamic>{};
          if (_villageSlug != null && _villageSlug!.isNotEmpty) {
            body['village'] = _villageSlug;
          }
          if (await postJson('/village/join', body)) {
            await refreshMe();
            if (_container.isConnected) renderPanel();
          }
          join.disabled = false;
        });
        bar.appendChild(join);
      }
      if (_client.token == null) {
        bar.appendChild(document.createElement('span') as HTMLSpanElement
          ..className = 'village-hint'
          ..textContent = 'Sign in to join and participate.');
      }
    } else {
      bar.appendChild(document.createElement('span') as HTMLSpanElement
        ..className = 'village-role'
        ..textContent =
            '${member['role']} · ${(member['reputation'] as num?)?.toStringAsFixed(0) ?? '0'} rep');
    }
    _panel.appendChild(bar);
  }

  void _renderSpaceTabs() {
    final tabs = document.createElement('div') as HTMLDivElement
      ..className = 'village-tabs';
    for (final entry in _buildings.entries) {
      tabs.appendChild(_tabButton(entry.key, entry.value['label'] as String));
    }
    tabs.appendChild(_tabButton('members', 'Villagers'));
    _panel.appendChild(tabs);
  }

  HTMLButtonElement _tabButton(String key, String label) {
    final tab = document.createElement('button') as HTMLButtonElement
      ..className = 'village-tab${key == _activeSpace ? ' active' : ''}'
      ..type = 'button'
      ..textContent = label;
    tab.onClick.listen((_) {
      _activeSpace = key;
      paintBuildings();
      renderPanel();
    });
    return tab;
  }

  void _renderSpaceBody() {
    final body = document.createElement('div') as HTMLDivElement
      ..className = 'village-space';
    _panel.appendChild(body);

    if (_activeSpace == 'members') {
      _renderMembers(body);
      return;
    }

    final form = document.createElement('form') as HTMLFormElement
      ..className = 'village-compose';
    final titleInput = document.createElement('input') as HTMLInputElement
      ..className = 'village-input'
      ..placeholder = 'Title'
      ..required = true;
    final bodyInput = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'village-input'
      ..placeholder = 'Share with the village…'
      ..rows = 3;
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
    body.appendChild(form);

    final list = document.createElement('div') as HTMLDivElement
      ..className = 'village-list';
    body.appendChild(list);
    list.textContent = 'Loading…';

    form.onSubmit.listen((event) async {
      event.preventDefault();
      submit.disabled = true;
      status.textContent = '';
      final ok = await _postForSpace(_activeSpace, {
        'title': titleInput.value,
        'body': bodyInput.value,
      });
      status.textContent = ok ? '' : _spaceError(_activeSpace);
      if (ok) {
        form.reset();
        _loadSpaceList(list);
      }
      submit.disabled = false;
    });

    _loadSpaceList(list);
  }

  String _spaceError(String space) => switch (space) {
        'guild_hall' => 'Guild Hall requires denizen or higher.',
        'hall' => 'The Hall requires steward or higher.',
        _ => 'Requires sojourner or higher — or you may need to sign in.',
      };

  Future<bool> _postForSpace(String space, Map<String, dynamic> data) {
    return switch (space) {
      'bulletin_board' => postJson('/village/posts${qs()}', data),
      'hall' => postJson('/village/events${qs()}', data),
      'commons' => postJson('/village/resources${qs()}', {
          ...data,
          'kind': 'note',
        }),
      'guild_hall' => postJson('/village/guild${qs()}', {
          ...data,
          'kind': 'showcase',
        }),
      _ => Future.value(false),
    };
  }

  Future<void> _loadSpaceList(HTMLDivElement list) async {
    final endpoint = switch (_activeSpace) {
      'bulletin_board' => '/village/posts${qs()}',
      'hall' => '/village/events${qs()}',
      'commons' => '/village/resources${qs()}',
      'guild_hall' => '/village/guild${qs()}',
      _ => '',
    };
    if (endpoint.isEmpty) return;
    final data = await getJson(endpoint);
    if (!_container.isConnected) return;
    list.textContent = '';
    final items = switch (_activeSpace) {
      'bulletin_board' => data?['posts'] as List? ?? const [],
      'hall' => data?['events'] as List? ?? const [],
      'commons' => data?['resources'] as List? ?? const [],
      'guild_hall' => data?['listings'] as List? ?? const [],
      _ => const [],
    };
    if (items.isEmpty) {
      list.appendChild(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-empty'
        ..textContent = 'Nothing here yet — be the first to share.');
      return;
    }
    for (final item in items) {
      if (item is! Map) continue;
      final card = document.createElement('div') as HTMLDivElement
        ..className = 'village-card';
      card.appendChild(document.createElement('strong') as HTMLElement
        ..textContent = (item['title'] ?? '').toString());
      final created = (item['created_at'] ?? '').toString();
      final metaParts = <String>[
        if ((item['author_name'] ?? item['name']) != null)
          (item['author_name'] ?? item['name']).toString(),
        if (created.length >= 10) created.substring(0, 10),
      ];
      if (metaParts.isNotEmpty) {
        card.appendChild(document.createElement('span') as HTMLSpanElement
          ..className = 'village-card-meta'
          ..textContent = metaParts.join(' · '));
      }
      final bodyText =
          (item['body'] ?? item['description'] ?? '').toString();
      if (bodyText.isNotEmpty) {
        card.appendChild(document.createElement('p') as HTMLParagraphElement
          ..className = 'village-card-body'
          ..textContent = bodyText);
      }
      list.appendChild(card);
    }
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
      if (!_container.isConnected) return;
      unawaited(sendPresence());
      unawaited(refreshPresence());
    });
    _refreshTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (!_container.isConnected) return;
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
  Future<void> post(String path, {Map<String, dynamic>? body}) async {
    await _scene.postJson(path, body ?? const {});
  }
}
