import 'dart:async';
import 'dart:math' as math;

import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

import 'dart:convert';
import 'dart:js_interop';

import '../../presentation/opa/ui_kit.dart';
import '../../presentation/village/village_first_person.dart';
import '../../presentation/village/village_interior.dart';
import '../../presentation/village/village_known_map.dart';
import '../../presentation/village/village_tavern.dart';
import 'village_avatar_agent.dart';
import 'village_prefs.dart';

/// Tolerant map cast for API payloads — the node serializes empty PHP
/// assoc arrays as `[]`, so partner/policy/vitals maps arrive as a
/// List when empty. Treats anything non-Map as absent.
Map<String, dynamic>? _asMap(Object? v) {
  if (v is Map) return v.cast<String, dynamic>();
  return null;
}

/// Village dashboard widget — membership standing, village stats, and the
/// caller's pending vouches with resolve actions.
///
/// Mounts into the `village` dashboard category via `availableWidgets`
/// (`village_control` / `village_widget` keys, or any
/// app passing `config.view`). Polls `/api/village/*` through
/// [VillageService]; [autoRefreshWidget] keeps it fresh with the shared
/// WidgetPoller.
HTMLDivElement initializeVillageRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '720px';
  final String h = config['height'] != null ? '${config['height']}px' : '480px';

  final service = VillageService();
  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  // Dashboard view — 'overview' renders every section (the original
  // all-in-one widget); the trio views carve it into dedicated apps:
  //   avatar  — avatar prefs + stats + known-lands map
  //   control — village settings + control + stats + trade offers
  //   widget  — entry card to /village (the first-person scene was
  //             too heavy for dashboards and has been removed)
  final view = config['view']?.toString() ?? 'overview';
  const viewSections = {
    'avatar': {'avatar', 'stats'},
    'control': {'config', 'control', 'stats', 'status', 'trade', 'commons'},
  };
  // 'scene' is excluded unconditionally — no dashboard view mounts the
  // first-person renderer anymore.
  bool show(String s) => s != 'scene' &&
      (view == 'overview' || (viewSections[view]?.contains(s) ?? false));

  // Avatar prefs + dashboard wander-mode presence poster + journal.
  var prefs = VillagePrefs.load();
  final agent = VillageAvatarAgent(service: service);
  HTMLCanvasElement? knownMapCanvas;

  // Walkthrough view — live top-down tile render of wherever the
  // wandering avatar currently is.
  HTMLCanvasElement? walkCanvas;
  HTMLDivElement? walkLabel;
  Timer? walkTimer;
  List<Map<String, dynamic>> walkPositions = const [];
  bool walkPosFetching = false;
  DateTime walkPosLastFetch = DateTime.fromMillisecondsSinceEpoch(0);

  // Journal: narrative of what the wandering avatar did, persisted per
  // village slug in localStorage.
  String? journalSlug;
  final List<Map<String, dynamic>> journal = [];
  final Map<String, int> _meetCooldown = {};
  final Set<String> _seenOrigins = {};
  final Set<String> _seenGaps = {};
  String? _currentZone;
  String? _currentTile;
  String? _atlasSelfName;
  List<Map<String, dynamic>> _atlasVillages = const [];
  int _memberCount = 0;
  int _marketCount = 0;
  int? _myRoleRank;
  int? _myUserId;
  int _exploredReported = 0;
  int _lastExploredReport = 0;
  Timer? journalTimer;
  Timer? _mapTimer;
  StreamSubscription<Map<String, dynamic>>? _liveSub;
  Timer? _liveDebounce;
  bool _liveConnected = false;
  Future<void> Function()? _reloadCallback;
  HTMLDivElement? _knownLabel;
  String _lastKnownLabel = '';
  final Map<String, String> _drafts = {};
  HTMLDivElement? _journalBox;
  HTMLDivElement? _journalHost;

  // Persistent per-section containers + one-time chrome — reloads
  // update sections in place instead of wiping the whole pane.
  final Map<String, HTMLDivElement> _sectionBoxes = {};
  bool _chromeBuilt = false;

  // Latest aggregated data fetch — section renderers are synchronous
  // DOM builders that read from this; the service layer owns fetching.
  VillageSnapshot _snap = VillageSnapshot();

  // First-person scene (widget view) — mounted once, theme-refreshed
  // on later loads so polls never reset the camera.
  HTMLDivElement? _sceneHost;
  VillageFirstPerson? _fpScene;
  VillageTheme _fpTheme = VillageTheme.meadow;
  Object? _fpInterior;

  // Interior leave-callback indirection — Dart local functions aren't
  // hoisted, so _fpOpenSpace/_fpExitSpace would be a forward-reference
  // cycle without it. Assigned before the first mount below.
  late void Function() _fpExitSpaceRef;

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card village-overview $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';

  final header = document.createElement('div') as HTMLDivElement
    ..className = 'trellis-widget-header';
  header.append(document.createElement('span') as HTMLSpanElement
    ..innerText = 'THE VILLAGE');
  final refresh = document.createElement('button') as HTMLButtonElement
    ..className = 'diagnostics-refresh'
    ..type = 'button'
    ..textContent = 'Refresh';
  header.append(refresh);
  card.append(header);

  final pane = document.createElement('div') as HTMLDivElement
    ..className = 'trellis-widget-content';
  pane.style.flex = '1';
  pane.style.overflowY = 'auto';
  pane.style.padding = '16px';
  if (view == 'widget') {
    // The scene fills the card — no scrolling pane.
    pane.style.display = 'flex';
    pane.style.flexDirection = 'column';
    pane.style.overflow = 'hidden';
  }
  card.append(pane);

  /// Persistent per-section container — created on first use, kept
  /// across reloads so sections update in place.
  HTMLDivElement _sectionBox(String key) =>
      _sectionBoxes.putIfAbsent(key, () {
        final b = document.createElement('div') as HTMLDivElement
          ..className = 'village-section'
          ..dataset['section'] = key;
        pane.append(b);
        return b;
      });

  String _journalKey() =>
      'trellis.village.journal.${journalSlug ?? 'default'}';

  void _journalLoad() {
    journal.clear();
    try {
      final raw = window.localStorage.getItem(_journalKey());
      if (raw != null) {
        final list = jsonDecode(raw);
        if (list is List) {
          for (final e in list.whereType<Map>()) {
            journal.add(e.cast<String, dynamic>());
          }
        }
      }
    } catch (_) {}
  }

  void _journalAdd(String text, {double? x, double? z}) {
    journal.add({
      'ts': DateTime.now().millisecondsSinceEpoch,
      'text': text,
      'x': x,
      'z': z,
    });
    if (journal.length > 60) journal.removeRange(0, journal.length - 60);
    try {
      window.localStorage.setItem(_journalKey(), jsonEncode(journal));
    } catch (_) {}
  }

  /// Non-member standing: petition status or the join button. Joining
  /// files a petition — an elder/reeve approves before membership.
  void renderPetitionState(
      HTMLDivElement pane, Map<String, dynamic> me, Future<void> Function() reload) {
    final petition = _asMap(me['petition']);
    final status = petition?['status']?.toString();
    final row = document.createElement('div') as HTMLDivElement
      ..className = 'village-standing';

    if (status == 'pending') {
      row.append(document.createElement('span') as HTMLSpanElement
        ..className = 'village-hint'
        ..textContent = 'Petition pending — the elders will decide.');
      pane.append(row);
      return;
    }

    row.append(document.createElement('span') as HTMLSpanElement
      ..className = 'village-hint'
      ..textContent = status == 'denied'
          ? 'You are not a villager yet (last petition was denied).'
          : 'You are not a villager yet.');
    final join = document.createElement('button') as HTMLButtonElement
      ..className = 'village-btn'
      ..type = 'button'
      ..textContent = 'Petition to Join';
    join.onClick.listen((_) async {
      join.disabled = true;
      final res = await service.join();
      if (res == null) {
        join.disabled = false;
        return;
      }
      if (res['member'] != null) {
        _journalAdd('My petition was granted — I am a villager now.');
        await reload();
      } else {
        _journalAdd('I petitioned to join the village.');
        await reload();
      }
    });
    row.append(join);
    pane.append(row);
  }

  /// Elder/reeve queue: pending join petitions with approve/deny.
  /// Reads the snapshot's petitions payload — synchronous.
  void renderPetitionQueue(HTMLDivElement pane, Future<void> Function() reload) {
    final res = _snap.petitions;
    final list = (res?['petitions'] as List? ?? const [])
        .whereType<Map>()
        .toList();
    if (list.isEmpty) return;
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'village-avatar-settings';
    box.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..textContent = 'Petition queue');
    for (final p in list) {
      final row = document.createElement('div') as HTMLDivElement
        ..className = 'village-petition';
      final who = p['user_name']?.toString() ?? 'a visitor';
      final msg = p['message']?.toString() ?? '';
      row.append(document.createElement('span') as HTMLSpanElement
        ..className = 'village-hint'
        ..textContent = msg.isEmpty ? who : '$who — "$msg"');
      for (final action in ['approve', 'deny']) {
        final btn = document.createElement('button') as HTMLButtonElement
          ..className = 'village-btn'
          ..type = 'button'
          ..textContent = action == 'approve' ? 'Approve' : 'Deny';
        btn.onClick.listen((_) async {
          btn.disabled = true;
          final ok = await service.resolvePetition(
              (p['id'] as num).toInt(), action);
          if (ok) {
            _journalAdd(action == 'approve'
                ? 'I approved $who\'s petition to join.'
                : 'I denied $who\'s petition to join.');
            await reload();
          } else {
            btn.disabled = false;
          }
        });
        row.append(btn);
      }
      box.append(row);
    }
    pane.append(box);
  }

  void renderStanding(HTMLDivElement pane, Future<void> Function() reload) {
    final res = _snap.me;
    if (res == null) return;
    final member = _asMap(res['member']);
    if (member == null) {
      renderPetitionState(pane, res, reload);
      return;
    }
    // Elder/reeve queue: pending join petitions awaiting a decision.
    if (((res['role_rank'] as num?)?.toInt() ?? 0) >= 4) {
      renderPetitionQueue(pane, reload);
    }
    final standing = document.createElement('div') as HTMLDivElement
      ..className = 'village-standing';
    standing.append(document.createElement('span') as HTMLSpanElement
      ..className = 'village-role'
      ..textContent =
          '${member['role']} · ${(member['reputation'] as num?)?.toStringAsFixed(0) ?? '0'} village rep');
    pane.append(standing);
  }

  /// Collapsible "Vouch for a villager" form. Members load lazily on
  /// first open so the picker always shows fresh standing.
  void _renderVouchForm(
      HTMLDivElement pane, Future<void> Function() reload) {
    final details = document.createElement('details') as HTMLDetailsElement
      ..className = 'village-avatar-settings';
    details.append(document.createElement('summary') as HTMLElement
      ..className = 'village-subhead'
      ..textContent = 'Vouch for a villager');
    final body = document.createElement('div') as HTMLDivElement;
    details.append(body);
    body.append(document.createElement('p') as HTMLParagraphElement
      ..className = 'village-hint'
      ..textContent =
          'Stake your village reputation on someone you trust — a vouch lifts a stranger to sojourner.');

    final select = document.createElement('select') as HTMLSelectElement;
    select.className = 'village-input';
    select.append(document.createElement('option') as HTMLOptionElement
      ..value = ''
      ..textContent = 'Loading villagers…');
    final amount = document.createElement('input') as HTMLInputElement
      ..type = 'number'
      ..min = '1'
      ..step = '0.5'
      ..value = '5'
      ..className = 'village-input';
    amount.placeholder = 'Stake (rep)';
    final submit = document.createElement('button') as HTMLButtonElement
      ..className = 'village-btn'
      ..type = 'button'
      ..textContent = 'Send vouch';
    final status = document.createElement('span') as HTMLSpanElement
      ..className = 'village-hint';

    var loaded = false;
    void populate() {
      unawaited(() async {
        final res = await service.members();
        if (!body.isConnected) return;
        final mine = _asMap(_asMap(_snap.me)?['member']);
        final myId = (mine?['user_id'] as num?)?.toInt();
        select.textContent = '';
        select.append(document.createElement('option') as HTMLOptionElement
          ..value = ''
          ..textContent = 'Choose a villager…');
        for (final m in (res['members'] as List? ?? const [])
            .whereType<Map>()) {
          final uid = (m['user_id'] as num?)?.toInt();
          if (uid == null || uid == myId) continue;
          final opt = document.createElement('option') as HTMLOptionElement
            ..value = '$uid'
            ..textContent =
                '${m['name'] ?? 'Villager'} — ${m['role'] ?? ''} · ${m['reputation'] ?? 0} rep';
          select.append(opt);
        }
        loaded = true;
      }());
    }

    details.addEventListener('toggle', ((Event e) {
      if (details.open && !loaded) populate();
    }).toJS);

    submit.onClick.listen((_) async {
      final uid = int.tryParse(select.value);
      if (uid == null) {
        status.textContent = 'Pick a villager first.';
        return;
      }
      submit.disabled = true;
      status.textContent = '';
      final stake = double.tryParse(amount.value);
      final vouch = await service.createVouch(uid,
          amount: stake != null && stake > 0 ? stake : null);
      submit.disabled = false;
      if (vouch != null) {
        status.textContent = 'Vouch sent — awaiting resolution.';
        select.value = '';
        await reload();
      } else {
        status.textContent = 'Vouch failed — check your reputation and try again.';
      }
    });

    body.append(select);
    body.append(amount);
    body.append(submit);
    body.append(status);
    pane.append(details);
  }


  void renderVouches(HTMLDivElement pane, Future<void> Function() reload) {
    final res = _snap.vouches;
    final vouches = (res?['vouches'] as List? ?? const [])
        .whereType<Map>()
        .where((v) => v['status']?.toString() == 'pending')
        .toList();

    if (vouches.isNotEmpty) {
      pane.append(document.createElement('h4') as HTMLHeadingElement
        ..className = 'village-subhead'
        ..textContent = 'Pending vouches');
      // Resolution is the voucher's call — stewards and above (or
      // node admins) may also settle a vouch on the village's behalf.
      final me = _asMap(_snap.me);
      final myId = (_asMap(me?['member'])?['user_id'] as num?)?.toInt();
      final canResolve = (_myRoleRank ?? 0) >= 3;
      for (final v in vouches) {
        final voucher = v['voucher_name']?.toString() ?? 'A villager';
        final vouched = v['vouched_name']?.toString() ?? 'a villager';
        final row = document.createElement('div') as HTMLDivElement
          ..className = 'village-card village-vouch-row';
        row.append(document.createElement('span') as HTMLSpanElement
          ..textContent =
              '$voucher vouched for $vouched — stake ${v['amount']}');
        final voucherId = (v['voucher_user_id'] as num?)?.toInt();
        if (voucherId == myId || canResolve) {
          for (final resolution in ['fulfilled', 'failed', 'betrayed']) {
            final btn = document.createElement('button') as HTMLButtonElement
              ..className = 'village-btn'
              ..type = 'button'
              ..textContent = switch (resolution) {
                'fulfilled' => 'Fulfilled',
                'failed' => 'Failed',
                _ => 'Betrayed',
              };
            btn.onClick.listen((_) async {
              btn.disabled = true;
              if (await service.resolveVouch(
                  int.tryParse('${v['id']}') ?? 0, resolution)) {
                await reload();
              } else {
                btn.disabled = false;
              }
            });
            row.append(btn);
          }
        }
        pane.append(row);
      }
    }

    // Vouch creation — denizens and above can stake reputation on a
    // fellow villager; strangers become sojourners on the strength
    // of the vouch.
    if ((_myRoleRank ?? 0) >= 2) {
      _renderVouchForm(pane, reload);
    }
  }

  void startWander() => agent.sync();

  // ------------------------------------------------------------------
  // Walkthrough — the dashboard avatar rendered live: a top-down view
  // of whichever atlas tile the wanderer is currently standing on,
  // with the avatar (and reported villagers) as moving dots.
  // ------------------------------------------------------------------

  /// Tile-local buildings — mirrors village_map_section's layout.
  const _walkBuildings =
      <(double, double, double, double, int, String)>[
    (-6, -10, 3.2, 2.4, 0xE8C86A, 'Board'),
    (0, -11, 5.0, 3.6, 0xC87A4A, 'Hall'),
    (-10, 1, 3.0, 3.0, 0x7AB86A, 'Commons'),
    (10, 1, 3.4, 3.0, 0x9A7AC8, 'Guild'),
  ];
  const _walkTrees = <(double, double)>[
    (-14, -6), (-13, 7), (-4, -14), (5, -14),
    (14, -8), (15, 9), (-15, 11), (8, 13),
  ];
  const _walkWell = (0.0, -2.0);

  /// Theme ground color — mirrors the atlas tile palettes.
  String _walkGround(String theme) => switch (theme) {
        'fairy' => '#3d2f52',
        'frost' => '#4a5f7d',
        'dusk' => '#332a44',
        'atlantis' => '#3a3468',
        _ => '#2c4028',
      };

  const _walkTreeDots = ['#3f7d3a', '#4a8a42', '#35703a', '#559a48'];

  String agentName() =>
      prefs['name']?.toString() ??
      VillagePrefs.avatarName(agent.theme);

  void _drawWalkthrough() {
    final canvas = walkCanvas;
    if (canvas == null || !canvas.isConnected) return;
    final ctx = canvas.getContext('2d');
    if (ctx is! CanvasRenderingContext2D) return;

    // Refresh reported villager positions at most every few seconds.
    final now = DateTime.now();
    if (!walkPosFetching &&
        now.difference(walkPosLastFetch) >= const Duration(seconds: 5)) {
      walkPosFetching = true;
      walkPosLastFetch = now;
      unawaited(service.positions().then((res) {
        walkPosFetching = false;
        final list = res['positions'] as List? ?? const [];
        walkPositions = list
            .whereType<Map>()
            .map((p) => p.cast<String, dynamic>())
            .toList();
      }).catchError((_) {
        walkPosFetching = false;
      }));
    }

    final w = canvas.width.toDouble(), h = canvas.height.toDouble();
    final gx = ((agent.absX + 22) / VillageAvatarAgent.tilePitch).floor();
    final gz = ((agent.absZ + 22) / VillageAvatarAgent.tilePitch).floor();
    // Tile-local coords: tile spans [gx*44-22, gx*44+22).
    final cx = agent.absX - gx * VillageAvatarAgent.tilePitch;
    final cz = agent.absZ - gz * VillageAvatarAgent.tilePitch;

    final village = agent.villages
        .where((v) =>
            (_asMap(v['geo'])?['x'] as num?)?.toInt() == gx &&
            (_asMap(v['geo'])?['y'] as num?)?.toInt() == gz)
        .firstOrNull;
    final theme = village?['theme']?.toString() ?? 'meadow';
    final vName = village?['name']?.toString();

    // Ground.
    ctx.fillStyle = (village == null ? '#26331f' : _walkGround(theme)).toJS;
    ctx.fillRect(0, 0, w, h);

    final s = math.min(w, h) / 44.0;
    double sx(double x) => w / 2 + x * s;
    double sz(double z) => h / 2 + z * s;

    if (village == null) {
      // Wilds — sparse deterministic scrub.
      final rnd = math.Random(gx * 73856093 ^ gz * 19349663);
      ctx.fillStyle = 'rgba(90,120,70,0.5)'.toJS;
      for (var i = 0; i < 24; i++) {
        final dx = (rnd.nextDouble() - 0.5) * 42;
        final dz = (rnd.nextDouble() - 0.5) * 42;
        ctx.beginPath();
        ctx.arc(sx(dx), sz(dz), 1.2 + rnd.nextDouble() * 1.6, 0,
            math.pi * 2);
        ctx.fill();
      }
    } else {
      // Dirt cross-paths through the plaza.
      ctx.fillStyle = 'rgba(138,111,77,0.35)'.toJS;
      ctx.fillRect(sx(-22), sz(-1.2), w, 2.4 * s);
      ctx.fillRect(sx(-1.2), sz(-22), 2.4 * s, h);

      // Trees.
      for (final t in _walkTrees) {
        ctx.fillStyle =
            _walkTreeDots[(t.$1.abs() + t.$2.abs()).floor() %
                    _walkTreeDots.length]
                .toJS;
        ctx.beginPath();
        ctx.arc(sx(t.$1), sz(t.$2), 2.6 * s / 7.27, 0, math.pi * 2);
        ctx.fill();
      }

      // Buildings — Hall needs 2+ members, Guild Hall needs a guild.
      final mc = (village['member_count'] as num?)?.toInt() ?? 0;
      final gc = (village['guild_count'] as num?)?.toInt() ?? 0;
      for (final b in _walkBuildings) {
        if (b.$6 == 'Hall' && mc < 2) continue;
        if (b.$6 == 'Guild' && gc <= 0) continue;
        final bx = sx(b.$1 - b.$3 / 2), bz = sz(b.$2 - b.$4 / 2);
        final bw = b.$3 * s, bh = b.$4 * s;
        final rgb = b.$5;
        ctx.fillStyle =
            'rgb(${(rgb >> 16) & 0xff},${(rgb >> 8) & 0xff},${rgb & 0xff})'
                .toJS;
        ctx.fillRect(bx, bz, bw, bh);
        ctx.strokeStyle = 'rgba(0,0,0,0.4)'.toJS;
        ctx.lineWidth = 1;
        ctx.strokeRect(bx, bz, bw, bh);
        if (bw > 16) {
          ctx.fillStyle = 'rgba(255,255,255,0.9)'.toJS;
          ctx.font = '10px sans-serif';
          ctx.textAlign = 'center';
          ctx.fillText(b.$6, bx + bw / 2, bz + bh / 2 + 3);
        }
      }

      // Well.
      ctx.fillStyle = '#8A8A96'.toJS;
      ctx.beginPath();
      ctx.arc(sx(_walkWell.$1), sz(_walkWell.$2), 3.2, 0, math.pi * 2);
      ctx.fill();
      ctx.strokeStyle = '#6B4A2A'.toJS;
      ctx.stroke();
    }

    // Reported villagers on this tile.
    for (final p in walkPositions) {
      final px = (p['x'] as num?)?.toDouble();
      final pz = (p['z'] as num?)?.toDouble();
      if (px == null || pz == null) continue;
      final pgx = ((px + 22) / VillageAvatarAgent.tilePitch).floor();
      final pgz = ((pz + 22) / VillageAvatarAgent.tilePitch).floor();
      if (pgx != gx || pgz != gz) continue;
      final name = p['name']?.toString() ?? '?';
      if (name == agentName()) continue;
      final hue = (name.codeUnits.fold(0, (a, c) => a + c) * 47) % 360;
      ctx.fillStyle = 'hsl($hue,45%,60%)'.toJS;
      ctx.beginPath();
      ctx.arc(sx(px - gx * VillageAvatarAgent.tilePitch),
          sz(pz - gz * VillageAvatarAgent.tilePitch), 3, 0, math.pi * 2);
      ctx.fill();
      ctx.strokeStyle = 'rgba(0,0,0,0.5)'.toJS;
      ctx.stroke();
    }

    // The wanderer — coat-colored with a bright ring.
    final coat = _asMap(prefs['appearance'])?['coat']?.toString() ??
        VillagePrefs.coatColors.first;
    ctx.fillStyle = coat.toJS;
    ctx.beginPath();
    ctx.arc(sx(cx), sz(cz), 5, 0, math.pi * 2);
    ctx.fill();
    ctx.strokeStyle = 'rgba(255,255,255,0.9)'.toJS;
    ctx.lineWidth = 1.5;
    ctx.stroke();

    walkLabel?.textContent = village == null
        ? 'Uncharted wilds at $gx,$gz — the avatar ranges the whole map.'
        : '${vName ?? 'Village'} · ${theme} · at ${cx.toStringAsFixed(0)},${cz.toStringAsFixed(0)}';
  }


  void renderWalkthrough(HTMLDivElement pane) {
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'village-board';
    box.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..textContent = 'Village walkthrough');
    walkCanvas = document.createElement('canvas') as HTMLCanvasElement
      ..className = 'village-walkthrough'
      ..width = 480
      ..height = 480
      ..style.width = '100%'
      ..style.height = 'auto'
      ..style.display = 'block'
      ..style.borderRadius = '6px';
    walkLabel = document.createElement('div') as HTMLDivElement
      ..className = 'village-known';
    box.append(walkCanvas!);
    box.append(walkLabel!);
    pane.append(box);
    _drawWalkthrough();
    walkTimer ??= Timer.periodic(const Duration(milliseconds: 700), (_) {
      if (!document.hidden) _drawWalkthrough();
    });
  }

  // ------------------------------------------------------------------
  // First-person scene — the widget view embeds the same renderer as
  // /village's firstPerson mode: WASD walk, drag-look, E to enter
  // civic buildings and domiciles, live presence, atlas surroundings.
  // ------------------------------------------------------------------

  /// E-key enter: civic buildings and domiciles swap the outdoor view
  /// for a furnished interior, same as the /village page. The bulletin
  /// board (null spec) stays outdoors — its board lives in other widgets.
  void _fpOpenSpace(String space, Map<String, dynamic>? spec) {
    final fp = _fpScene;
    final host = _sceneHost;
    if (fp == null || host == null || !host.isConnected || spec == null) {
      return;
    }
    fp.dispose();
    _fpScene = null;
    host.innerHTML = ''.toJS;
    final api = _WidgetFpApi();
    if (spec['kind']?.toString() == 'tavern') {
      final tavern = VillageTavern(
        api: api,
        villageSlug: service.villageSlug,
        theme: _fpTheme,
        onLeave: _fpExitSpaceRef,
        title: spec['title']?.toString() ?? 'The Gilded Tankard',
        lot: spec['lot']?.toString(),
      );
      _fpInterior = tavern;
      tavern.mount(host);
    } else {
      final room = VillageInterior(
        title: spec['title']?.toString() ?? 'Building',
        kind: spec['kind']?.toString() ?? 'generic',
        theme: _fpTheme,
        workerName: spec['worker']?.toString(),
        api: api,
        villageSlug: service.villageSlug,
        spaceId: space,
        lot: spec['lot']?.toString(),
        onLeave: _fpExitSpaceRef,
      );
      _fpInterior = room;
      room.mount(host);
    }
  }

  void _fpExitSpace() {
    final interior = _fpInterior;
    if (interior is VillageTavern) {
      interior.dispose();
    } else if (interior is VillageInterior) {
      interior.dispose();
    }
    _fpInterior = null;
    final host = _sceneHost;
    if (host == null || !host.isConnected) return;
    host.innerHTML = ''.toJS;
    _fpScene = VillageFirstPerson(
      api: _WidgetFpApi(),
      villageSlug: service.villageSlug,
      theme: _fpTheme,
      onOpenSpace: _fpOpenSpace,
    );
    _fpScene!.mount(host);
  }

  void _disposeScene() {
    _fpScene?.dispose();
    _fpScene = null;
    final interior = _fpInterior;
    if (interior is VillageTavern) {
      interior.dispose();
    } else if (interior is VillageInterior) {
      interior.dispose();
    }
    _fpInterior = null;
    _sceneHost = null;
  }

  /// Mount the scene once; later loads only refresh the theme so the
  /// 30s poll never resets the camera or position.
  void _loadSceneView(Map<String, dynamic> info) {
    final theme = VillageTheme.byName(info['theme']?.toString());
    _fpTheme = theme;
    final host = _sceneHost;
    if (host != null && host.isConnected) {
      _fpScene?.theme = theme;
      return;
    }
    _disposeScene();
    final el = document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-scene'
      ..style.flex = '1'
      ..style.minHeight = '0'
      ..style.display = 'flex'
      ..style.flexDirection = 'column';
    pane.append(el);
    _sceneHost = el;
    _fpScene = VillageFirstPerson(
      api: _WidgetFpApi(),
      villageSlug: service.villageSlug,
      theme: theme,
      onOpenSpace: _fpOpenSpace,
    );
    _fpScene!.mount(el);
  }


  // ------------------------------------------------------------------
  // Avatar journal — narrative of the wandering avatar's exploits
  // ------------------------------------------------------------------

  /// Named places the avatar can "visit" (world coords, matching the
  /// first-person scene's buildings).
  const _zones = <(String, double, double, double)>[
    ('the Bulletin Board', -6, -10, 3.6),
    ('the Hall', 0, -11, 4.2),
    ('the Commons', -10, 1, 3.8),
    ('the Guild Hall', 10, 1, 3.8),
    ('the village well', 0, -2, 1.6),
  ];

  void renderJournal(HTMLDivElement pane) {
    // Find or create the journal container appended after settings.
    var box = _journalBox;
    if (box == null || !box.isConnected) {
      box = document.createElement('div') as HTMLDivElement
        ..className = 'village-avatar-settings village-journal';
      box.append(document.createElement('h4') as HTMLHeadingElement
        ..className = 'village-subhead'
        ..textContent = 'Avatar journal');
      _journalBox = box;
      _journalHost = pane;
      pane.append(box);
    }
    final oldScroll = (box.querySelector('.village-journal-list')
            as HTMLDivElement?)
        ?.scrollTop;
    box.textContent = '';
    box.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..textContent = 'Avatar journal');

    if (!agent.running) {
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent =
            'Enable wander or sleepwalk mode and your avatar will keep a journal of its adventures.');
      return;
    }

    // Current location + go-to link.
    final loc = document.createElement('p') as HTMLParagraphElement
      ..className = 'village-hint';
    final zoneName = _currentZone ?? 'the open plaza';
    loc.append(document.createTextNode('Now near $zoneName — '));
    final go = document.createElement('a') as HTMLAnchorElement
      ..className = 'village-journal-go'
      ..href = '/village?at=${agent.absX.toStringAsFixed(1)},${agent.absZ.toStringAsFixed(1)}'
      ..textContent = 'go there →';
    loc.append(go);
    box.append(loc);

    if (journal.isEmpty) {
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent = 'No adventures yet — watch this space.');
      return;
    }
    final list = document.createElement('div') as HTMLDivElement
      ..className = 'village-journal-list';
    for (final e in journal.reversed.take(10)) {
      final row = document.createElement('div') as HTMLDivElement
        ..className = 'village-journal-entry';
      final ts = DateTime.fromMillisecondsSinceEpoch(
              (e['ts'] as num?)?.toInt() ?? 0)
          .toLocal();
      final hh = ts.hour.toString().padLeft(2, '0');
      final mm = ts.minute.toString().padLeft(2, '0');
      row.append(document.createElement('span') as HTMLSpanElement
        ..className = 'village-journal-time'
        ..textContent = '$hh:$mm');
      final text = document.createElement('span') as HTMLSpanElement
        ..textContent = (e['text'] ?? '').toString();
      row.append(text);
      final ex = (e['x'] as num?)?.toDouble();
      final ez = (e['z'] as num?)?.toDouble();
      if (ex != null && ez != null) {
        final link = document.createElement('a') as HTMLAnchorElement
          ..className = 'village-journal-go'
          ..href =
              '/village?at=${ex.toStringAsFixed(1)},${ez.toStringAsFixed(1)}'
          ..textContent = 'go';
        row.append(link);
      }
      list.append(row);
    }
    if (oldScroll != null) list.scrollTop = oldScroll;
    box.append(list);
  }

  void _drawKnownMap(HTMLCanvasElement canvas) {
    final ctx = canvas.getContext('2d');
    if (ctx is! CanvasRenderingContext2D) return;
    final w = canvas.width.toDouble(), h = canvas.height.toDouble();
    ctx.clearRect(0, 0, w, h);

    // Collect cells: explored ∪ villages, padded by one.
    final cells = <(int, int, String)>{}; // gx, gz, kind ('e'|'v')
    // Display labels from the explored map ('v:x,y'/'w:x,y' → label).
    final labels = <(int, int), String>{};
    final raw = VillagePrefs.load()['explored'];
    if (raw is Map) {
      for (final e in raw.entries) {
        final s = '${e.key}';
        final xy = s.split(':').last.split(',');
        if (xy.length != 2) continue;
        final gx = int.tryParse(xy[0]), gz = int.tryParse(xy[1]);
        if (gx == null || gz == null) continue;
        cells.add((gx, gz, 'e'));
        final label = '${e.value}';
        if (label.isNotEmpty) labels[(gx, gz)] = label;
      }
    }
    // Village display names keyed by geo cell.
    final villageNames = <(int, int), String>{};
    for (final v in _atlasVillages) {
      final geo = _asMap(v['geo']) ?? {};
      final gx = (geo['x'] as num?)?.toInt();
      final gz = (geo['y'] as num?)?.toInt();
      if (gx == null || gz == null) continue;
      cells.add((gx, gz, 'v'));
      villageNames[(gx, gz)] = v['name']?.toString() ?? 'Village';
    }
    if (cells.isEmpty) {
      ctx.fillStyle = 'rgba(240,230,200,0.4)'.toJS;
      ctx.font = '11px sans-serif';
      ctx.textAlign = 'center';
      ctx.fillText('No lands explored yet', w / 2, h / 2);
      return;
    }
    var minX = cells.map((c) => c.$1).reduce(math.min) - 1;
    var maxX = cells.map((c) => c.$1).reduce(math.max) + 1;
    var minY = cells.map((c) => c.$2).reduce(math.min) - 1;
    var maxY = cells.map((c) => c.$2).reduce(math.max) + 1;
    // Cap the viewport — huge explored maps zoom out to fit.
    final spanX = maxX - minX + 1, spanY = maxY - minY + 1;
    if (spanX > 15 || spanY > 15) {
      final cx = cells.map((c) => c.$1).reduce((a, b) => a + b) / cells.length;
      final cy = cells.map((c) => c.$2).reduce((a, b) => a + b) / cells.length;
      minX = (cx - 7).floor(); maxX = (cx + 7).ceil();
      minY = (cy - 5).floor(); maxY = (cy + 5).ceil();
    }

    const hexR = 12.0;
    // Axial → pixel centred on the cell bounds.
    final midX = (minX + maxX) / 2, midZ = (minY + maxY) / 2;
    double px(int gx, int gz) =>
        w / 2 + math.sqrt(3) * hexR * ((gx - midX) + (gz - midZ) / 2);
    double pz(int gx, int gz) =>
        h / 2 + 1.5 * hexR * (gz - midZ);

    void hexPath(double cx, double cy, double r) {
      ctx.beginPath();
      for (var i = 0; i < 6; i++) {
        final a = math.pi / 6 + i * math.pi / 3;
        final vx = cx + r * math.cos(a), vy = cy + r * math.sin(a);
        if (i == 0) {
          ctx.moveTo(vx, vy);
        } else {
          ctx.lineTo(vx, vy);
        }
      }
      ctx.closePath();
    }

    // All cells in the viewport get a faint boundary; explored cells
    // fill accent, villages get a marker.
    final explored = <(int, int)>{
      for (final c in cells)
        if (c.$3 == 'e') (c.$1, c.$2),
    };
    final villages = <(int, int)>{
      for (final c in cells)
        if (c.$3 == 'v') (c.$1, c.$2),
    };
    // Avatar's current cell.
    final agx = ((agent.absX + 22) / VillageAvatarAgent.tilePitch).floor();
    final agz = ((agent.absZ + 22) / VillageAvatarAgent.tilePitch).floor();

    for (var gx = minX; gx <= maxX; gx++) {
      for (var gz = minY; gz <= maxY; gz++) {
        final cx = px(gx, gz), cy = pz(gx, gz);
        final isExplored = explored.contains((gx, gz));
        final isVillage = villages.contains((gx, gz));
        hexPath(cx, cy, hexR * 0.92);
        if (isExplored) {
          ctx.fillStyle = (isVillage ? '#3d5d46' : '#2c4a5d').toJS;
          ctx.fill();
        } else {
          ctx.fillStyle = 'rgba(255,255,255,0.03)'.toJS;
          ctx.fill();
        }
        ctx.strokeStyle = (isExplored
            ? 'rgba(126,200,255,0.5)'
            : 'rgba(255,255,255,0.08)').toJS;
        ctx.lineWidth = 0.8;
        ctx.stroke();
        if (isVillage) {
          ctx.fillStyle = '#ffd166'.toJS;
          ctx.beginPath();
          ctx.arc(cx, cy, 2.6, 0, math.pi * 2);
          ctx.fill();
          ctx.strokeStyle = 'rgba(0,0,0,0.45)'.toJS;
          ctx.lineWidth = 0.7;
          ctx.stroke();
        }
        if (gx == agx && gz == agz && agent.running) {
          // Live avatar marker: pulsing gold ring + filled core.
          final pulse =
              1 + 0.18 * math.sin(DateTime.now().millisecondsSinceEpoch / 280);
          ctx.strokeStyle = '#ffd166'.toJS;
          ctx.lineWidth = 1.8;
          hexPath(cx, cy, hexR * 0.98 * pulse);
          ctx.stroke();
          ctx.fillStyle = '#ffd166'.toJS;
          ctx.beginPath();
          ctx.arc(cx, cy, 2.2, 0, math.pi * 2);
          ctx.fill();
          ctx.strokeStyle = 'rgba(255,255,255,0.9)'.toJS;
          ctx.lineWidth = 1;
          ctx.stroke();
        }
      }
    }

    // Labels: village names under their markers, explored-place names
    // for wild cells — only when the map is zoomed enough to read.
    final zoomed = cells.length <= 90;
    if (zoomed) {
      ctx.textAlign = 'center';
      for (final e in villageNames.entries) {
        final c = px(e.key.$1, e.key.$2);
        final d = pz(e.key.$1, e.key.$2);
        var name = e.value;
        if (name.length > 12) name = '${name.substring(0, 11)}…';
        ctx.font = '7.5px sans-serif';
        ctx.fillStyle = 'rgba(20,26,20,0.85)'.toJS;
        ctx.fillText(name, c + 0.6, d + hexR * 0.78 + 0.6);
        ctx.fillStyle = '#ffe9b8'.toJS;
        ctx.fillText(name, c, d + hexR * 0.78);
      }
      ctx.font = '7px sans-serif';
      for (final e in labels.entries) {
        if (villageNames.containsKey(e.key)) continue;
        final c = px(e.key.$1, e.key.$2);
        final d = pz(e.key.$1, e.key.$2);
        var name = e.value;
        if (name.length > 14) name = '${name.substring(0, 13)}…';
        ctx.fillStyle = 'rgba(10,16,24,0.8)'.toJS;
        ctx.fillText(name, c + 0.5, d + hexR * 0.72 + 0.5);
        ctx.fillStyle = 'rgba(170,215,240,0.9)'.toJS;
        ctx.fillText(name, c, d + hexR * 0.72);
      }
    }
    ctx.fillStyle = 'rgba(240,230,200,0.55)'.toJS;
    ctx.font = '9px sans-serif';
    ctx.textAlign = 'left';
    ctx.fillText(
        'N ↑ · gold = villages · ring = you · ${cells.length} cells charted',
        6,
        h - 6);
  }


  void renderAvatarSettings(HTMLDivElement pane) {
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'village-avatar-settings';
    box.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..textContent = 'Your avatar');

    final appearance = _asMap(prefs['appearance']) ?? {};
    final behaviour = _asMap(prefs['behaviour']) ?? {};

    // Avatar name — blank means auto-generate from the village theme.
    final nameRow = document.createElement('div') as HTMLDivElement
      ..className = 'village-body-row';
    nameRow.append(document.createElement('span') as HTMLSpanElement
      ..className = 'village-hint'
      ..textContent = 'Name:');
    final nameInput = document.createElement('input') as HTMLInputElement
      ..className = 'village-input'
      ..type = 'text'
      ..maxLength = 24
      ..placeholder = 'auto'
      ..setAttribute('data-draft', 'avatar-name')
      ..value = prefs['name']?.toString() ?? '';
    nameInput.onChange.listen((_) async {
      prefs = VillagePrefs.withName(prefs, nameInput.value);
      await service.savePrefs(prefs);
      startWander();
    });
    nameRow.append(nameInput);
    final dice = document.createElement('button') as HTMLButtonElement
      ..className = 'village-btn'
      ..type = 'button'
      ..textContent = '⚄';
    dice.title = 'Random name';
    dice.onClick.listen((_) async {
      prefs = VillagePrefs.withName(prefs, '');
      prefs = VillagePrefs.withName(
          prefs, VillagePrefs.avatarName(agent.theme));
      nameInput.value = prefs['name']?.toString() ?? '';
      await service.savePrefs(prefs);
      startWander();
    });
    nameRow.append(dice);
    box.append(nameRow);

    // Coat colour swatches.
    final coatRow = document.createElement('div') as HTMLDivElement
      ..className = 'village-coats';
    for (final color in VillagePrefs.coatColors) {
      final swatch = document.createElement('button') as HTMLButtonElement
        ..className =
            'village-swatch${appearance['coat'] == color ? ' active' : ''}'
        ..type = 'button'
        ..style.backgroundColor = color;
      swatch.title = color;
      swatch.onClick.listen((_) async {
        prefs = VillagePrefs.withAppearance(
            prefs, color, appearance['body']?.toString() ?? 'average');
        await service.savePrefs(prefs);
        final idx = VillagePrefs.coatColors.indexOf(color);
        for (var i = 0; i < coatRow.children.length; i++) {
          coatRow.children.item(i)?.classList.toggle('active', i == idx);
        }
      });
      coatRow.append(swatch);
    }
    box.append(coatRow);

    // Body type select.
    final bodyRow = document.createElement('div') as HTMLDivElement
      ..className = 'village-body-row';
    bodyRow.append(document.createElement('span') as HTMLSpanElement
      ..className = 'village-hint'
      ..textContent = 'Build:');
    final select = document.createElement('select') as HTMLSelectElement
      ..className = 'village-input';
    for (final b in VillagePrefs.bodyTypes) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = b
        ..textContent = b;
      if (appearance['body'] == b) opt.selected = true;
      select.append(opt);
    }
    select.onChange.listen((_) async {
      prefs = VillagePrefs.withAppearance(
          prefs, appearance['coat']?.toString() ?? VillagePrefs.coatColors.first,
          select.value);
      await service.savePrefs(prefs);
      startWander();
    });
    bodyRow.append(select);
    box.append(bodyRow);

    // Behaviour toggles.
    for (final toggle in [
      ('wander', 'Wander while on dashboard'),
      ('sleepwalk', 'Sleepwalk mode'),
    ]) {
      final label = document.createElement('label') as HTMLLabelElement
        ..className = 'village-toggle';
      final cb = document.createElement('input') as HTMLInputElement
        ..type = 'checkbox'
        ..checked = behaviour[toggle.$1] == true;
      cb.onChange.listen((_) async {
        prefs = VillagePrefs.withBehaviour(prefs, toggle.$1, cb.checked);
        await service.savePrefs(prefs);
        startWander();
      });
      label.append(cb);
      label.append(document.createElement('span') as HTMLSpanElement
        ..textContent = ' ${toggle.$2}');
      box.append(label);
    }

    // Known lands — the avatar's own explored map: every atlas cell it
    // has visited, drawn as a mini geo-map under the avatar settings.
    final knownMap = document.createElement('canvas') as HTMLCanvasElement
      ..className = 'village-known-map'
      ..width = 320
      ..height = 150
      ..style.width = '100%'
      ..style.height = '140px'
      ..style.display = 'block'
      ..style.marginTop = '6px'
      ..style.borderRadius = '6px'
      ..style.background = '#141d16';
    _knownLabel = document.createElement('div') as HTMLDivElement
      ..className = 'village-known'
      ..textContent =
          'Known lands: ${VillagePrefs.exploredCount()} ${VillagePrefs.exploredCount() == 1 ? 'place' : 'places'}';
    box.append(_knownLabel!);
    box.append(knownMap);
    knownMapCanvas = knownMap;
    _drawKnownMap(knownMap);

    // Village account — the node login tied to this village identity.
    // Proxy shadow accounts (Control users acting on the hub) have no
    // password yet; setting one lets them log in here directly.
    final meMember = _asMap(_asMap(_snap.me)?['member']);
    final accountEmail = meMember?['email']?.toString();
    if (accountEmail != null && accountEmail.isNotEmpty) {
      box.append(document.createElement('h4') as HTMLHeadingElement
        ..className = 'village-subhead'
        ..style.marginTop = '14px'
        ..textContent = 'Village account');
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent =
            'Signed in as $accountEmail. Set a password to log in to this village directly.');
      final pwBtn = document.createElement('button') as HTMLButtonElement
        ..className = 'village-btn'
        ..type = 'button'
        ..textContent = 'Set login password';
      pwBtn.onClick.listen((_) {
        OpaModal.show(
          title: 'Village login password',
          contentHtml: '''
            <form class="opa-form" data-village-password-form>
              <p class="village-hint">Set a password for ${OpaDom.esc(accountEmail)}
                 to log in to this village node directly.</p>
              <div class="opa-field">
                <label class="opa-field-label">New password</label>
                <input type="password" name="password" class="opa-input"
                       required minlength="8" autocomplete="new-password">
              </div>
              <div class="opa-field">
                <label class="opa-field-label">Confirm password</label>
                <input type="password" name="confirm" class="opa-input"
                       required minlength="8" autocomplete="new-password">
              </div>
              <div class="opa-field">
                <label class="opa-field-label">Current password
                  <span class="village-hint">(leave blank for first-time village login)</span>
                </label>
                <input type="password" name="current_password" class="opa-input"
                       autocomplete="current-password">
              </div>
              <div class="village-hint" data-pw-error style="color:#e88;display:none"></div>
              <div class="opa-form-actions">
                <button type="submit" class="opa-btn opa-btn-primary">Set password</button>
                <button type="button" class="opa-btn opa-btn-ghost" data-action="close-modal">Cancel</button>
              </div>
            </form>''',
          onReady: (h) {
            OpaModal.wire(h);
            final form = h.querySelector('form[data-village-password-form]');
            if (form == null) return;
            form.addEventListener('submit', ((Event e) {
              e.preventDefault();
              String val(String name) =>
                  (form.querySelector('input[name="$name"]') as HTMLInputElement?)
                          ?.value ??
                      '';
              final pw = val('password');
              final err = h.querySelector('[data-pw-error]') as HTMLElement?;
              void fail(String msg) {
                if (err != null) {
                  err.textContent = msg;
                  err.style.display = 'block';
                }
              }

              if (pw.length < 8) {
                fail('Password must be at least 8 characters.');
                return;
              }
              if (pw != val('confirm')) {
                fail('Passwords do not match.');
                return;
              }
              final submit =
                  h.querySelector('button[type="submit"]') as HTMLButtonElement?;
              if (submit != null) submit.disabled = true;
              service
                  .setPassword(pw,
                      currentPassword: val('current_password').isEmpty
                          ? null
                          : val('current_password'))
                  .then((ok) {
                if (ok) {
                  OpaModal.close();
                  pwBtn.textContent = 'Password set';
                  Timer(const Duration(seconds: 3), () {
                    pwBtn.textContent = 'Set login password';
                  });
                } else {
                  if (submit != null) submit.disabled = false;
                  fail(
                      'Could not set password — check your current password and try again.');
                }
              });
            }).toJS);
          },
        );
      });
      box.append(pwBtn);
    }

    pane.append(box);
  }

  // ------------------------------------------------------------------
  // Village board — petition/chat/share moved here from the public
  // village and gateway pages.
  // ------------------------------------------------------------------

  String _boardSpace = 'bulletin_board';

  Future<void> _loadBoardList(HTMLDivElement list) async {
    final data = await service.spaceGet(_boardSpace);
    if (!card.isConnected || !list.isConnected) return;
    list.textContent = '';
    final items = switch (_boardSpace) {
      'bulletin_board' => data?['posts'] as List? ?? const [],
      'hall' => data?['events'] as List? ?? const [],
      'commons' => data?['resources'] as List? ?? const [],
      'guild_hall' => data?['listings'] as List? ?? const [],
      _ => const [],
    };
    if (items.isEmpty) {
      list.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-empty'
        ..textContent = 'Nothing here yet — be the first to share.');
      return;
    }
    for (final item in items) {
      if (item is! Map) continue;
      final cardEl = document.createElement('div') as HTMLDivElement
        ..className = 'village-card';
      cardEl.append(document.createElement('strong') as HTMLElement
        ..textContent = (item['title'] ?? '').toString());
      final created = (item['created_at'] ?? '').toString();
      final meta = <String>[
        if ((item['author_name'] ?? item['name']) != null)
          (item['author_name'] ?? item['name']).toString(),
        if (created.length >= 10) created.substring(0, 10),
      ];
      if (meta.isNotEmpty) {
        cardEl.append(document.createElement('span') as HTMLSpanElement
          ..className = 'village-card-meta'
          ..textContent = meta.join(' · '));
      }
      final bodyText =
          (item['body'] ?? item['description'] ?? '').toString();
      if (bodyText.isNotEmpty) {
        cardEl.append(document.createElement('p') as HTMLParagraphElement
          ..className = 'village-card-body'
          ..textContent = bodyText);
      }
      list.append(cardEl);
    }
  }

  HTMLDivElement? _boardBody;

  void _drawBoardBody(HTMLDivElement box) {
    _boardBody?.remove();
    final body = document.createElement('div') as HTMLDivElement
      ..className = 'village-board-body';
    _boardBody = body;
    box.append(body);

    final form = document.createElement('form') as HTMLFormElement
      ..className = 'village-compose';
    final titleInput = document.createElement('input') as HTMLInputElement
      ..className = 'village-input'
      ..placeholder = 'Title'
      ..setAttribute('data-draft', 'board-title')
      ..required = true;
    final bodyInput = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'village-input'
      ..placeholder = 'Share with the village…'
      ..setAttribute('data-draft', 'board-body')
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
    body.append(form);

    final list = document.createElement('div') as HTMLDivElement
      ..className = 'village-list';
    list.textContent = 'Loading…';
    body.append(list);

    form.onSubmit.listen((event) async {
      event.preventDefault();
      submit.disabled = true;
      status.textContent = '';
      final ok = await service.spacePost(_boardSpace, {
        'title': titleInput.value,
        'body': bodyInput.value,
      });
      status.textContent = ok
          ? ''
          : switch (_boardSpace) {
              'guild_hall' => 'Guild Hall requires denizen or higher.',
              'hall' => 'The Hall requires steward or higher.',
              _ => 'Requires sojourner or higher — or sign in.',
            };
      if (ok) {
        form.reset();
        _loadBoardList(list);
      }
      submit.disabled = false;
    });

    _loadBoardList(list);
  }


  // ------------------------------------------------------------------
  // Village management — the settlement needs game. Bars tick server-
  // side; members pitch in on village actions. Civic unlocks mirror the
  // first-person thresholds so production bonuses line up.
  // ------------------------------------------------------------------

  /// Civic ids unlocked at [members], same thresholds as the 3D village.
  List<String> _civicUnlocked(int members) => [
        'tavern',
        if (members >= 2) 'smithy',
        if (members >= 3) 'mill',
        if (members >= 4) 'school',
        // The Market opens early when the node's businesses advertise —
        // a listing is the village's invitation to trade.
        if (members >= 5 || _marketCount > 0) 'market',
        if (members >= 6) 'shop',
        if (members >= 8) 'watchtower',
        if (members >= 10) 'chapel',
      ];

  /// [actions] renders the autopilot toggle and action buttons — stats-
  /// only views (the avatar widget) pass false.
  void renderManagement(HTMLDivElement pane, Future<void> Function() reload,
      {bool actions = true}) {
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'village-board';
    box.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..textContent = 'Village management');
    final body = document.createElement('div') as HTMLDivElement
      ..className = 'village-board-body';
    body.textContent = 'Loading…';
    box.append(body);
    pane.append(box);

    final buildings = _civicUnlocked(_memberCount);
    final data = _snap.vitals;
    if (data == null) {
      body.textContent = '';
      body.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-empty'
        ..textContent = 'Village vitals unavailable.');
      return;
    }
    {
      if (!card.isConnected || !body.isConnected) return;
      body.textContent = '';
      // The API returns vitals fields at the top level; tolerate a
      // nested 'vitals' envelope too.
      final v = _asMap(data['vitals']) ?? data.cast<String, dynamic>();
      if (v.isEmpty) {
        body.append(document.createElement('p') as HTMLParagraphElement
          ..className = 'village-empty'
          ..textContent = 'No vitals yet — the village is finding its feet.');
        return;
      }

      // Needs bars.
      for (final (key, label) in [
        ('food', 'Food'),
        ('water', 'Water'),
        ('shelter', 'Shelter'),
        ('morale', 'Morale'),
      ]) {
        final val = ((v[key] as num?)?.toDouble() ?? 0).clamp(0, 100);
        final row = document.createElement('div') as HTMLDivElement
          ..className = 'village-vital';
        row.append(document.createElement('span') as HTMLSpanElement
          ..className = 'village-vital-label'
          ..textContent = label);
        final bar = document.createElement('div') as HTMLDivElement
          ..className = 'village-vital-bar';
        final fill = document.createElement('div') as HTMLDivElement
          ..className =
              'village-vital-fill${val < 30 ? ' low' : ''}'
          ..style.cssText = 'width:${val.round()}%';
        bar.append(fill);
        row.append(bar);
        row.append(document.createElement('span') as HTMLSpanElement
          ..className = 'village-vital-val'
          ..textContent = '${val.round()}');
        body.append(row);
      }

      // Material stockpiles — extraction-fed, not survival needs, so
      // no "low" warning styling.
      for (final (key, label) in [
        ('lumber', 'Lumber'),
        ('stone', 'Stone'),
        ('ore', 'Ore'),
        ('fiber', 'Fiber'),
        ('grain', 'Grain'),
      ]) {
        if (!v.containsKey(key)) continue;
        final val = ((v[key] as num?)?.toDouble() ?? 0).clamp(0, 100);
        final row = document.createElement('div') as HTMLDivElement
          ..className = 'village-vital';
        row.append(document.createElement('span') as HTMLSpanElement
          ..className = 'village-vital-label'
          ..textContent = label);
        final bar = document.createElement('div') as HTMLDivElement
          ..className = 'village-vital-bar';
        bar.append(document.createElement('div') as HTMLDivElement
          ..className = 'village-vital-fill'
          ..style.cssText = 'width:${val.round()}%');
        row.append(bar);
        row.append(document.createElement('span') as HTMLSpanElement
          ..className = 'village-vital-val'
          ..textContent = '${val.round()}');
        body.append(row);
      }
      final ext = v['extractable'];
      var extTotal = 0.0;
      if (ext is Map) {
        for (final k in ['lumber', 'stone', 'ore', 'fiber', 'grain']) {
          extTotal += (ext[k] as num?)?.toDouble() ?? 0;
        }
      }
      if (extTotal == 0) {
        body.append(document.createElement('p') as HTMLParagraphElement
          ..className = 'village-hint'
          ..textContent =
              'No workable ground within reach — materials must be traded for.');
      }

      // Struggle warning — surface critical needs before they become
      // a death spiral.
      final lows = [
        for (final (key, label) in [
          ('food', 'food'),
          ('water', 'water'),
          ('shelter', 'shelter'),
        ])
          if (((v[key] as num?)?.toDouble() ?? 100) < 30) label,
      ];
      if (lows.isNotEmpty) {
        body.append(document.createElement('p') as HTMLParagraphElement
          ..className = 'village-hint'
          ..style.color = '#e0a080'
          ..textContent =
              'The village is struggling — low ${lows.join(', ')}. Hold a feast or fill the granary.');
      }

      // Production hint from unlocked buildings.
      final prod = buildings.where((b) => b != 'tavern' && b != 'watchtower' && b != 'chapel').toList();
      body.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent = prod.isEmpty
            ? 'Only the tavern stands — grow the village to unlock producers.'
            : 'Producers: ${prod.join(', ')}.');

      if (!actions) return;

      // Autopilot toggle + last auto-action notice.
      final auto = v['autopilot'] == true;
      final autoBtn = document.createElement('button') as HTMLButtonElement
        ..className = 'village-tab'
        ..type = 'button'
        ..textContent = auto ? 'Autopilot: ON' : 'Autopilot: off';
      autoBtn.addEventListener('click', ((MouseEvent _) {
        autoBtn.disabled = true;
        unawaited(service.vitalsAutopilot(!auto).then((ok) async {
          if (ok) {
            await reload();
          } else {
            autoBtn.disabled = false;
          }
        }));
      }).toJS);
      final autoRow = document.createElement('div') as HTMLDivElement
        ..className = 'village-tabs';
      autoRow.append(autoBtn);
      final lastAct = v['autopilotAction']?.toString();
      if (lastAct != null && lastAct.isNotEmpty) {
        autoRow.append(document.createElement('span') as HTMLSpanElement
          ..className = 'village-hint'
          ..textContent = 'last: $lastAct');
      }
      body.append(autoRow);

      // Actions.
      final acts = document.createElement('div') as HTMLDivElement
        ..className = 'village-tabs';
      for (final (id, label) in [
        ('feast', 'Hold feast'),
        ('festival', 'Festival'),
        ('granary', 'Fill granary'),
        ('cottage', 'Commission cottage'),
      ]) {
        final btn = document.createElement('button') as HTMLButtonElement
          ..className = 'village-tab'
          ..type = 'button'
          ..textContent = label;
        btn.addEventListener('click', ((MouseEvent _) {
          btn.disabled = true;
          unawaited(service.vitalsAction(id, buildings: buildings).then((ok) async {
            if (ok) {
              await reload();
            } else {
              btn.disabled = false;
            }
          }));
        }).toJS);
        acts.append(btn);
      }
      body.append(acts);
    }
  }

  /// Village status — the settlement at a glance: who lives here and
  /// what they do, which buildings stand vs rise, the tent camp, and
  /// the recent shipment log (trade caravans + mutual aid, both
  /// directions with cargo).
  void renderVillageStatus(HTMLDivElement pane) {
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'village-board';
    box.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..textContent = 'Village status');
    final body = document.createElement('div') as HTMLDivElement
      ..className = 'village-board-body';
    body.textContent = 'Loading…';
    box.append(body);
    pane.append(box);

    String ago(num? ts) {
      if (ts == null) return '';
      final s = (DateTime.now().millisecondsSinceEpoch ~/ 1000) - ts.toInt();
      if (s < 60) return 'just now';
      if (s < 3600) return '${s ~/ 60}m ago';
      if (s < 86400) return '${s ~/ 3600}h ago';
      return '${s ~/ 86400}d ago';
    }

    String partnerName(String slug) {
      for (final v in _atlasVillages) {
        if (v['slug']?.toString() == slug) {
          return v['name']?.toString() ?? slug;
        }
      }
      return slug.replaceAll('-', ' ').replaceAll('_', ' ');
    }

    const civicLabels = {
      'smithy': 'Smithy', 'mill': 'Windmill', 'school': 'Schoolhouse',
      'market': 'Market', 'shop': 'Shop', 'watchtower': 'Watchtower',
      'chapel': 'Chapel', 'cottage': 'Cottage',
    };

    {
      body.textContent = '';
      final v = _snap.vitals ?? const <String, dynamic>{};
      final aid = _snap.aid;

      // Population + jobs.
      final npcs = (v['npcs'] as num?)?.toInt() ?? 0;
      final pop = (v['population'] as num?)?.toInt() ??
          _memberCount + npcs;
      final roles = _asMap(v['npc_roles']) ?? {};
      final providers = (roles['providers'] as num?)?.toInt() ?? 0;
      final workers = (roles['workers'] as num?)?.toInt() ?? 0;
      body.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent = 'Population $pop — $_memberCount members, '
            '$npcs villagers (${providers} providers, $workers workers)');

      // Buildings: civic done vs rising, worker cottages, tent camp.
      final construction = v['construction'];
      var done = 1; // the tavern always stands
      var cottages = (v['cottages'] as num?)?.toInt() ?? 0;
      var rising = <String>[];
      if (construction is Map) {
        construction.forEach((id, rec) {
          final m = rec is Map ? rec.cast<String, dynamic>() : const {};
          final key = '$id'.replaceAll(RegExp(r'-\d+$'), '');
          if (key == 'cottage') return; // counted via cottages/tents
          if (m['done'] == true) {
            done++;
          } else {
            final pct = (((m['progress'] as num?) ?? 0) * 100).round();
            rising.add('${civicLabels[key] ?? key} $pct%');
          }
        });
      }
      final tents = (v['tents'] as num?)?.toInt() ?? npcs.clamp(0, 12);
      body.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent = 'Buildings: $done standing'
            '${rising.isEmpty ? '' : ', raising: ${rising.join(', ')}'}'
            ' · cottages: $cottages · tents: $tents');

      // Build queue — pending and crewed projects in order.
      final queue = (v['build_queue'] as List?) ?? const [];
      if (queue.isNotEmpty) {
        final parts = queue.map((raw) {
          final it = raw is Map ? raw.cast<String, dynamic>() : const {};
          final label = '${it['label'] ?? it['ref'] ?? ''}';
          final status = '${it['status'] ?? 'queued'}';
          final pct = status == 'done'
              ? '' : ' ${(100 * ((it['progress'] as num?) ?? 0)).round()}%';
          return '$label ${status == 'active' ? '⚒' : '…'}$pct';
        }).join(' · ');
        body.append(document.createElement('p') as HTMLParagraphElement
          ..className = 'village-hint'
          ..textContent = 'Build queue: $parts.');
      }

      // Work: the founding roster plus whatever the economy implied.
      final crew = _asMap(v['work']) ?? {};
      final work = <String>[
        if (((crew['scouting'] as num?) ?? 0) > 0)
          '${crew['scouting']} scouting',
        if (((crew['tending'] as num?) ?? 0) > 0)
          '${crew['tending']} tending the tavern',
        if (((crew['felling'] as num?) ?? 0) > 0)
          '${crew['felling']} felling timber',
        if (((crew['quarrying'] as num?) ?? 0) > 0)
          '${crew['quarrying']} quarrying stone',
        if (((crew['mining'] as num?) ?? 0) > 0)
          '${crew['mining']} mining ore',
        if (((crew['gathering'] as num?) ?? 0) > 0)
          '${crew['gathering']} gathering fibre & grain',
        if (((crew['building'] as num?) ?? 0) > 0)
          '${crew['building']} site(s) under construction',
      ];
      if (providers > 0) work.add('$providers homesteading');
      if (workers > 0) work.add('$workers on trade labour');
      body.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent = work.isEmpty
            ? 'No NPC labour yet — the tavern staff keep the fires lit.'
            : 'Work: ${work.join(' · ')}.');

      // Shipments — caravans and mutual aid, sent and received.
      final ships = ((aid?['shipments'] as List?) ?? const [])
          .whereType<Map>()
          .map((s) => s.cast<String, dynamic>())
          .take(8)
          .toList();
      body.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-subhead'
        ..textContent = 'Trade & aid');
      if (ships.isEmpty) {
        body.append(document.createElement('p') as HTMLParagraphElement
          ..className = 'village-hint'
          ..textContent = aid == null
              ? 'Shipment log unavailable.'
              : 'No shipments yet — accept a trade offer or a partner '
                  'in need will draw a caravan.');
      } else {
        for (final s in ships) {
          final sent = s['direction']?.toString() != 'received';
          final partner = s['partner']?.toString() ??
              s['to']?.toString() ??
              s['from']?.toString() ??
              'a neighbor';
          final kind = s['kind']?.toString() == 'caravan'
              ? 'caravan'
              : 'aid';
          final cargo = '${s['amount'] ?? 0} ${s['resource'] ?? ''}'.trim();
          final row = document.createElement('p') as HTMLParagraphElement
            ..className = 'village-hint'
            ..textContent = '${sent ? '→' : '←'} '
                '${partnerName(partner)} — $cargo ($kind) · '
                '${ago(s['ts'] as num?)}';
          body.append(row);
        }
      }

      // Aid requests — what the village has asked neighboring
      // villages for, and whether help actually shipped.
      final reqs = ((aid?['requests'] as List?) ?? const [])
          .whereType<Map>()
          .map((r) => r.cast<String, dynamic>())
          .take(6)
          .toList();
      if (reqs.isNotEmpty) {
        for (final r in reqs) {
          final status = r['status']?.toString() ?? 'open';
          final res = r['resource']?.toString() ?? 'goods';
          final line = switch (status) {
            'answered' =>
              'answered by ${partnerName('${r['answered_by']}')} — '
                  '${r['amount'] ?? 0} $res received',
            'ignored' => 'no help came — request ignored',
            _ => 'awaiting aid — partners can reply with a wagon',
          };
          body.append(document.createElement('p') as HTMLParagraphElement
            ..className = 'village-hint'
            ..textContent = 'Aid request: $res — $line · '
                '${ago(r['ts'] as num?)}');
        }
      }
    }
  }

  /// Village commons — the sharing shelf: real-world goods and
  /// services (and game resources) villagers post for each other.
  /// Listings move published → claimed → released/removed.
  void renderCommons(HTMLDivElement pane, Future<void> Function() reload) {
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'village-board';
    box.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..textContent = 'Village commons');
    final body = document.createElement('div') as HTMLDivElement
      ..className = 'village-board-body';
    box.append(body);
    pane.append(box);

    void paint() {
      body.textContent = '';
      // Share form — what is offered to the village (or the world).
      final form = document.createElement('div') as HTMLDivElement;
      form.style.display = 'flex';
      form.style.flexDirection = 'column';
      form.style.gap = '6px';
      form.style.marginBottom = '10px';

      final titleIn = document.createElement('input') as HTMLInputElement
        ..className = 'form-input'
        ..placeholder = 'What are you sharing? (e.g. Fresh eggs, Rides to market)';
      final kindSel = document.createElement('select') as HTMLSelectElement
        ..className = 'form-select';
      for (final k in const [
        'goods', 'service', 'skill', 'file', 'game', 'note'
      ]) {
        final o = document.createElement('option') as HTMLOptionElement
          ..value = k
          ..text = k;
        kindSel.appendChild(o);
      }
      final descIn = document.createElement('input') as HTMLInputElement
        ..className = 'form-input'
        ..placeholder = 'Details (optional)';
      final scopeSel = document.createElement('select') as HTMLSelectElement
        ..className = 'form-select';
      for (final s in const ['village', 'global']) {
        final o = document.createElement('option') as HTMLOptionElement
          ..value = s
          ..text = s == 'village' ? 'this village' : 'the whole world';
        scopeSel.appendChild(o);
      }
      final shareBtn = document.createElement('button') as HTMLButtonElement
        ..className = 'btn-primary'
        ..textContent = 'Share';
      shareBtn.addEventListener('click', ((Event e) {
        final title = titleIn.value.trim();
        if (title.isEmpty) return;
        shareBtn.disabled = true;
        service
            .commonsShare(
                title: title,
                kind: kindSel.value,
                description: descIn.value.trim(),
                scope: scopeSel.value)
            .then((ok) async {
          shareBtn.disabled = false;
          if (ok) {
            titleIn.value = '';
            descIn.value = '';
            await reload();
          }
        });
      }).toJS);
      form.append(titleIn);
      form.append(kindSel);
      form.append(descIn);
      form.append(scopeSel);
      form.append(shareBtn);
      body.append(form);

      {
        final items = _snap.commons;
        if (items == null) {
          body.append(document.createElement('p') as HTMLParagraphElement
            ..className = 'village-hint'
            ..textContent = 'The commons shelf is unavailable.');
          return;
        }
        if (items.isEmpty) {
          body.append(document.createElement('p') as HTMLParagraphElement
            ..className = 'village-hint'
            ..textContent = 'Nothing on the shelf yet — share the first thing.');
          return;
        }
        for (final r in items) {
          final id = (r['id'] as num?)?.toInt() ?? 0;
          final status = r['status']?.toString() ?? 'published';
          if (status == 'removed') continue;
          final isAuthor =
              (r['author_user_id'] as num?)?.toInt() == _myUserId;
          final claimedBy =
              (r['claimed_by_user_id'] as num?)?.toInt();
          final mine = claimedBy != null && claimedBy == _myUserId;

          final row = document.createElement('div') as HTMLDivElement
            ..className = 'village-hint';
          row.style.marginBottom = '6px';
          final head = document.createElement('strong') as HTMLElement
            ..textContent = '${r['title'] ?? '(untitled)'}';
          row.append(head);
          row.append(document.createTextNode(
              ' — ${r['kind'] ?? 'note'}'
              '${r['author_name'] != null ? ' · by ${r['author_name']}' : ''}'));
          final state = switch (status) {
            'claimed' =>
              'claimed by ${r['claimed_by_name'] ?? 'someone'}',
            _ => 'open',
          };
          row.append(document.createElement('span') as HTMLSpanElement
            ..className = 'village-hint'
            ..textContent = ' · $state');
          final desc = r['description']?.toString() ?? '';
          if (desc.isNotEmpty) {
            row.append(document.createElement('div') as HTMLDivElement
              ..className = 'village-hint'
              ..textContent = desc);
          }

          final acts = document.createElement('div') as HTMLDivElement;
          acts.style.display = 'flex';
          acts.style.gap = '6px';
          acts.style.marginTop = '4px';
          var hasAct = false;
          void act(String a, String label) {
            hasAct = true;
            final b = document.createElement('button') as HTMLButtonElement
              ..className = 'btn-small'
              ..textContent = label;
            b.addEventListener('click', ((Event e) {
              b.disabled = true;
              service.commonsAction(id, a).then((ok) async {
                b.disabled = false;
                if (ok) await reload();
              });
            }).toJS);
            acts.append(b);
          }

          if (status == 'published' && !isAuthor && _myUserId != null) {
            act('claim', 'Claim');
          }
          if (status == 'claimed' && (mine || isAuthor)) {
            act('release', 'Release');
          }
          if (isAuthor || _myRoleRank != null && _myRoleRank! >= 4) {
            act('remove', 'Remove');
          }
          if (hasAct) row.append(acts);
          body.append(row);
        }
      }
    }

    paint();
  }

  void renderBoard(HTMLDivElement pane) {
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'village-board';
    box.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..textContent = 'Village board');

    final tabs = document.createElement('div') as HTMLDivElement
      ..className = 'village-tabs';
    for (final (key, label) in [
      ('bulletin_board', 'Board'),
      ('hall', 'Hall'),
      ('commons', 'Commons'),
      ('guild_hall', 'Guild'),
    ]) {
      final tab = document.createElement('button') as HTMLButtonElement
        ..className =
            'village-tab${key == _boardSpace ? ' active' : ''}'
        ..type = 'button'
        ..textContent = label;
      tab.onClick.listen((_) {
        _boardSpace = key;
        _drawBoardBody(box);
      });
      tabs.append(tab);
    }
    box.append(tabs);
    pane.append(box);
    _drawBoardBody(box);
  }

  /// Trade offers raised when an explorer discovers a new village.
  /// Elders/mayors (rank >= 4) can accept (starts a road) or decline.
  void renderTrade(HTMLDivElement pane, Future<void> Function() reload) {
    final res = _snap.trade;
    if (res != null) {
      final offers = (res['offers'] as List? ?? const [])
          .whereType<Map>()
          .map((o) => o.cast<String, dynamic>())
          .toList();
      if (offers.isEmpty) return;
      final canDecide = (_myRoleRank ?? 0) >= 4;

      pane.append(document.createElement('h4') as HTMLHeadingElement
        ..className = 'village-subhead'
        ..textContent = 'Trade offers');
      for (final o in offers) {
        final status = o['status']?.toString() ?? 'pending';
        final row = document.createElement('div') as HTMLDivElement
          ..className = 'village-card village-vouch-row';
        final geo = _asMap(o['geo']) ?? {};
        final trustLevel = o['trust_level']?.toString();
        final goods = _asMap(o['goods']) ?? {};
        final goodsText = goods.isEmpty
            ? ''
            : ' · caravan: '
                '${goods.entries.map((e) => '${e.value} ${e.key}').join(', ')}';
        final terms = _asMap(o['terms']) ?? {};
        final termsText = terms.isEmpty
            ? ''
            : ' · terms: '
                '${terms.entries.map((e) => '${e.value} ${e.key}').join(', ')}';
        row.append(document.createElement('span') as HTMLSpanElement
          ..textContent =
              '${o['village_name'] ?? o['name'] ?? o['village_slug'] ?? o['slug']} discovered at '
              '${geo['x']},${geo['y']} — $status'
              '${trustLevel != null ? ' · trust: $trustLevel (${o['trust_score'] ?? 0})' : ''}'
              '${status == 'accepted' && o['road'] != null ? ' (road under construction)' : ''}'
              '$goodsText$termsText');
        if (status == 'pending' && canDecide) {
          // Caravan manifest — units per resource; zero means leave it.
          final inputs = <String, HTMLInputElement>{};
          final goodsRow = document.createElement('div') as HTMLDivElement
            ..className = 'village-card village-vouch-row';
          goodsRow.append(document.createElement('span') as HTMLSpanElement
            ..textContent = 'Caravan:');
          for (final res in ['food', 'water', 'lumber', 'stone']) {
            // Trust terms prefill the manifest — the elder can trim
            // or top up before sending.
            final term = (terms[res] as num?)?.toInt() ?? 0;
            final input = document.createElement('input') as HTMLInputElement
              ..type = 'number'
              ..min = '0'
              ..max = '200'
              ..value = '$term'
              ..className = 'village-input'
              ..style.width = '3.2rem';
            inputs[res] = input;
            goodsRow.append(document.createElement('span') as HTMLSpanElement
              ..textContent = ' $res ');
            goodsRow.append(input);
          }
          row.append(goodsRow);
          for (final (decision, label) in [
            ('accept', 'Accept trade'),
            ('accept', 'Accept + caravan'),
            ('decline', 'Decline'),
          ]) {
            final btn = document.createElement('button') as HTMLButtonElement
              ..className = 'village-btn'
              ..type = 'button'
              ..textContent = label;
            btn.onClick.listen((_) async {
              btn.disabled = true;
              final id = int.tryParse('${o['id']}') ?? 0;
              Map<String, num>? goods;
              if (label == 'Accept + caravan') {
                goods = {
                  for (final e in inputs.entries)
                    if ((num.tryParse(e.value.value) ?? 0) > 0)
                      e.key: num.tryParse(e.value.value) ?? 0,
                };
                if (goods.isEmpty) {
                  btn.disabled = false;
                  return;
                }
              }
              if (await service.tradeResolve(id, decision, goods: goods)) {
                await reload();
              } else {
                btn.disabled = false;
              }
            });
            row.append(btn);
          }
        }
        pane.append(row);
      }
    }
  }

  /// Fund balances, quest progress, and contribute/post forms for one
  /// guild card. [fv] is the guild-fund GET payload.
  void _guildFundRows(HTMLDivElement card, int gid,
      Map<String, dynamic> fv, Future<void> Function() reload) {
    final fund = _asMap(fv['fund']) ?? {};
    final role = fv['role']?.toString();
    final quests = (fv['quests'] as List? ?? const [])
        .whereType<Map>()
        .map((q) => q.cast<String, dynamic>())
        .toList();

    if (fund.isNotEmpty) {
      card.append(document.createElement('div') as HTMLDivElement
        ..className = 'village-sub'
        ..textContent =
            'Fund: ${fund.entries.map((e) => '${e.value} ${e.key}').join(', ')}');
    }
    for (final q in quests) {
      final pct = (((q['progress'] as num?) ?? 0) * 100).round();
      card.append(document.createElement('div') as HTMLDivElement
        ..className = 'village-sub'
        ..textContent =
            '⚔ ${q['label']} — $pct% ${q['status'] == 'done' ? '(complete)' : 'of ${q['target']} ${q['resource']}'}');
    }

    HTMLSelectElement resourcePick() {
      final pick = document.createElement('select') as HTMLSelectElement
        ..className = 'village-input';
      for (final r in ['food', 'water', 'lumber', 'stone']) {
        pick.append((document.createElement('option') as HTMLOptionElement)
          ..value = r
          ..text = r);
      }
      return pick;
    }

    // Contribute — any guild member.
    if (role != null) {
      final row = document.createElement('div') as HTMLDivElement
        ..className = 'village-vouch-row';
      final pick = resourcePick();
      final amount = document.createElement('input') as HTMLInputElement
        ..className = 'village-input'
        ..type = 'number'
        ..min = '1'
        ..max = '200'
        ..value = '10'
        ..style.width = '3.2rem';
      final btn = document.createElement('button') as HTMLButtonElement
        ..className = 'village-btn'
        ..type = 'button'
        ..textContent = 'Give to fund';
      btn.onClick.listen((_) async {
        btn.disabled = true;
        final n = num.tryParse(amount.value) ?? 0;
        if (n > 0 && await service.guildFundGive(gid, pick.value, n)) {
          await reload();
        } else {
          btn.disabled = false;
        }
      });
      row.append(pick);
      row.append(amount);
      row.append(btn);
      card.append(row);
    }

    // Post a quest — founders and officers.
    if (role == 'founder' || role == 'officer') {
      final row = document.createElement('div') as HTMLDivElement
        ..className = 'village-vouch-row';
      final pick = resourcePick();
      final target = document.createElement('input') as HTMLInputElement
        ..className = 'village-input'
        ..type = 'number'
        ..min = '5'
        ..max = '500'
        ..value = '20'
        ..style.width = '3.2rem';
      final label = document.createElement('input') as HTMLInputElement
        ..className = 'village-input'
        ..type = 'text'
        ..placeholder = 'quest label'
        ..style.width = '7rem';
      final btn = document.createElement('button') as HTMLButtonElement
        ..className = 'village-btn'
        ..type = 'button'
        ..textContent = 'Post quest';
      btn.onClick.listen((_) async {
        btn.disabled = true;
        final n = num.tryParse(target.value) ?? 0;
        if (n >= 5 &&
            await service.guildQuestPost(gid, pick.value, n, label.value)) {
          await reload();
        } else {
          btn.disabled = false;
        }
      });
      row.append(pick);
      row.append(target);
      row.append(label);
      row.append(btn);
      card.append(row);
    }
  }

  /// Rules/regulations, the members-only discussion thread and the
  /// guild's classifieds — all carried on the enriched guild payload
  /// from `GET /village/guilds` ([g]['rules'|'posts'|'classifieds',
  /// 'my_role']).
  void _guildDepthRows(HTMLDivElement card, Map<String, dynamic> g, int gid,
      Future<void> Function() reload) {
    final role = g['my_role']?.toString();
    final isMember = role != null;
    final isOfficer = role == 'founder' || role == 'officer';

    // Rules — shown to everyone; editable by founders/officers.
    final rules = (g['rules'] as String?)?.trim() ?? '';
    if (rules.isNotEmpty) {
      card.append(document.createElement('div') as HTMLDivElement
        ..className = 'village-sub'
        ..style.whiteSpace = 'pre-wrap'
        ..textContent = '📜 $rules');
    }
    if (isOfficer) {
      final editBtn = document.createElement('button') as HTMLButtonElement
        ..className = 'village-btn'
        ..type = 'button'
        ..textContent = rules.isEmpty ? 'Set rules' : 'Edit rules';
      final editor = document.createElement('div') as HTMLDivElement
        ..className = 'village-vouch-row'
        ..style.display = 'none';
      final area = document.createElement('textarea') as HTMLTextAreaElement
        ..className = 'village-input'
        ..placeholder = 'Guild rules & regulations'
        ..value = rules
        ..style.width = '100%';
      final save = document.createElement('button') as HTMLButtonElement
        ..className = 'village-btn'
        ..type = 'button'
        ..textContent = 'Save rules';
      save.onClick.listen((_) async {
        save.disabled = true;
        if (await service.guildSetRules(gid, area.value.trim())) {
          await reload();
        } else {
          save.disabled = false;
        }
      });
      editor.append(area);
      editor.append(save);
      editBtn.onClick.listen((_) {
        final open = editor.style.display == 'none';
        editor.style.display = open ? 'flex' : 'none';
        if (open) area.focus();
      });
      card.append(editBtn);
      card.append(editor);
    }

    // Discussion — members-only thread with composer and delete.
    final posts = (g['posts'] as List? ?? const [])
        .whereType<Map>()
        .map((p) => p.cast<String, dynamic>())
        .toList();
    if (isMember) {
      card.append(document.createElement('div') as HTMLDivElement
        ..className = 'village-subhead'
        ..textContent = 'Discussion');
      if (posts.isEmpty) {
        card.append(document.createElement('div') as HTMLDivElement
          ..className = 'village-hint'
          ..textContent = 'No posts yet — start the conversation.');
      }
      for (final p in posts.take(10)) {
        final row = document.createElement('div') as HTMLDivElement
          ..className = 'village-sub';
        final pid = int.tryParse('${p['id']}') ?? 0;
        final mine = (p['user_id'] as num?)?.toInt() == _myUserId;
        if (isOfficer || mine) {
          final del = document.createElement('button') as HTMLButtonElement
            ..className = 'village-btn'
            ..type = 'button'
            ..textContent = '✕'
            ..setAttribute('aria-label', 'Delete post')
            ..style.padding = '0 0.3rem';
          del.onClick.listen((_) async {
            del.disabled = true;
            if (await service.guildDeletePost(gid, pid)) {
              await reload();
            } else {
              del.disabled = false;
            }
          });
          row.append(del);
        }
        row.append(document.createTextNode(
            '${p['user_name'] ?? 'member'}: ${p['body'] ?? ''}'));
        card.append(row);
      }
      final composer = document.createElement('div') as HTMLDivElement
        ..className = 'village-vouch-row';
      final input = document.createElement('input') as HTMLInputElement
        ..className = 'village-input'
        ..type = 'text'
        ..placeholder = 'Post to the guild…'
        ..style.flex = '1';
      final btn = document.createElement('button') as HTMLButtonElement
        ..className = 'village-btn'
        ..type = 'button'
        ..textContent = 'Post';
      btn.onClick.listen((_) async {
        final body = input.value.trim();
        if (body.isEmpty) return;
        btn.disabled = true;
        if (await service.guildPostMessage(gid, body)) {
          await reload();
        } else {
          btn.disabled = false;
        }
      });
      composer.append(input);
      composer.append(btn);
      card.append(composer);
    }

    // Classifieds — visible to all village viewers, posted by members.
    final classifieds = (g['classifieds'] as List? ?? const [])
        .whereType<Map>()
        .map((c) => c.cast<String, dynamic>())
        .toList();
    card.append(document.createElement('div') as HTMLDivElement
      ..className = 'village-subhead'
      ..textContent = 'Classifieds');
    if (classifieds.isEmpty) {
      card.append(document.createElement('div') as HTMLDivElement
        ..className = 'village-hint'
        ..textContent = 'No ads yet.');
    }
    for (final c in classifieds.take(10)) {
      card.append(document.createElement('div') as HTMLDivElement
        ..className = 'village-sub'
        ..textContent = '📌 ${c['title']}'
            '${(c['description'] as String?)?.isNotEmpty == true ? ' — ${c['description']}' : ''}'
            ' (${c['author_name'] ?? 'anon'})');
    }
    if (isMember) {
      final row = document.createElement('div') as HTMLDivElement
        ..className = 'village-vouch-row';
      final title = document.createElement('input') as HTMLInputElement
        ..className = 'village-input'
        ..type = 'text'
        ..placeholder = 'Ad title'
        ..style.flex = '1';
      final desc = document.createElement('input') as HTMLInputElement
        ..className = 'village-input'
        ..type = 'text'
        ..placeholder = 'Details (optional)'
        ..style.flex = '1';
      final btn = document.createElement('button') as HTMLButtonElement
        ..className = 'village-btn'
        ..type = 'button'
        ..textContent = 'Post ad';
      btn.onClick.listen((_) async {
        if (title.value.trim().isEmpty) return;
        btn.disabled = true;
        if (await service.guildClassified(
            gid, title.value.trim(), desc.value.trim())) {
          await reload();
        } else {
          btn.disabled = false;
        }
      });
      row.append(title);
      row.append(desc);
      row.append(btn);
      card.append(row);
    }
  }

  /// Village happenings — joins, petitions, trade, construction, road
  /// completions and vitals events, newest first.
  void renderNews(HTMLDivElement pane) {
    final res = _snap.news;
    if (res != null) {
      final items = (res['news'] as List? ?? const [])
          .whereType<Map>()
          .map((n) => n.cast<String, dynamic>())
          .toList();
      if (items.isEmpty) return;

      const icons = {
        'member': '🏡', 'petition': '📜', 'trade': '🤝',
        'construction': '🔨', 'roads': '🛤️', 'vitals': '🌾',
        'aid': '🆘', 'role': '🎖️', 'trust': '⭐', 'tavern': '🍺',
        'explore': '🧭', 'guild': '🛡️',
      };
      pane.append(document.createElement('h4') as HTMLHeadingElement
        ..className = 'village-subhead'
        ..textContent = 'Village news');
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      for (final n in items.take(8)) {
        final ts = (n['ts'] as num?)?.toInt() ?? 0;
        final age = now - ts;
        final when = age < 3600
            ? '${(age / 60).ceil().clamp(1, 59)}m ago'
            : age < 86400
                ? '${(age / 3600).floor()}h ago'
                : '${(age / 86400).floor()}d ago';
        final row = document.createElement('div') as HTMLDivElement
          ..className = 'village-card village-vouch-row';
        row.append(document.createElement('span') as HTMLSpanElement
          ..textContent =
              '${icons[n['kind']] ?? '•'} ${n['text']} '
              '($when)');
        pane.append(row);
      }
    }
  }

  /// Guilds — real guild entities formed by consenting villagers.
  /// Pending invitations get Accept/Decline; active guilds list their
  /// members; any villager can found one with a name + invitee.
  void renderGuilds(HTMLDivElement pane, Future<void> Function() reload) {
    final res = _snap.guilds;
    if (res == null) return;
    final guilds = (res['guilds'] as List? ?? const [])
        .whereType<Map>()
        .map((g) => g.cast<String, dynamic>())
        .toList();
    final invites = (res['invitations'] as List? ?? const [])
        .whereType<Map>()
        .map((g) => g.cast<String, dynamic>())
        .toList();
    if (guilds.isEmpty && invites.isEmpty && _myUserId == null) return;

    pane.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..textContent = 'Guilds');

    for (final inv in invites) {
      final row = document.createElement('div') as HTMLDivElement
        ..className = 'village-card village-vouch-row';
      row.append(document.createElement('span') as HTMLSpanElement
        ..textContent =
            'Invited to join "${inv['guild_name']}"');
      for (final (action, label) in [
        ('accept', 'Accept'),
        ('decline', 'Decline'),
      ]) {
        final btn = document.createElement('button') as HTMLButtonElement
          ..className = 'village-btn'
          ..type = 'button'
          ..textContent = label;
        btn.onClick.listen((_) async {
          btn.disabled = true;
          final id = int.tryParse('${inv['guild_id']}') ?? 0;
          if (await service.guildAction(id, action)) {
            await reload();
          } else {
            btn.disabled = false;
          }
        });
        row.append(btn);
      }
      pane.append(row);
    }

    // Fund details load lazily per guild — the card paints first and
    // the fund/quest rows append when their fetch lands.
    for (final g in guilds) {
      final members = (g['members'] as List? ?? const [])
          .whereType<Map>()
          .where((m) => m['status'] == 'joined')
          .map((m) => '${m['user_name'] ?? 'member'}${m['role'] == 'founder' ? ' ★' : ''}')
          .join(', ');
      final card = document.createElement('div') as HTMLDivElement
        ..className = 'village-card';
      card.append(document.createElement('span') as HTMLSpanElement
        ..textContent = '${g['name']} — $members');
      final gid = int.tryParse('${g['id']}') ?? 0;
      if (gid > 0) {
        unawaited(service.guildFundGet(gid).then((fv) {
          if (fv != null && card.isConnected) {
            _guildFundRows(card, gid, fv, reload);
          }
        }));
        _guildDepthRows(card, g, gid, reload);
      }
      pane.append(card);
    }

    // Found-a-guild form: name + invitee picked from the member list.
    // The member list loads lazily — it is only needed to populate
    // the invitee picker.
    if (_myUserId != null) {
      unawaited(service.members().then((mres) {
        if (!pane.isConnected) return;
        final candidates = ((mres['members'] as List? ?? const [])
                .whereType<Map>()
                .map((m) => m.cast<String, dynamic>())
                .where((m) =>
                    (m['user_id'] as num?)?.toInt() != _myUserId)
                .toList());
        if (candidates.isEmpty) return;
        final box = document.createElement('div') as HTMLDivElement
          ..className = 'village-card';
        final nameInput = document.createElement('input')
            as HTMLInputElement
          ..className = 'village-input'
          ..type = 'text'
          ..placeholder = 'Guild name'
          ..setAttribute('data-draft', 'guild-name');
        final pick = document.createElement('select')
            as HTMLSelectElement
          ..className = 'village-input';
        for (final m in candidates) {
          final opt = document.createElement('option') as HTMLOptionElement
            ..value = '${m['user_id']}'
            ..text = '${m['name'] ?? m['user_name'] ?? 'villager'}';
          pick.append(opt);
        }
        final btn = document.createElement('button') as HTMLButtonElement
          ..className = 'village-btn'
          ..type = 'button'
          ..textContent = 'Found guild';
        btn.onClick.listen((_) async {
          final name = nameInput.value.trim();
          final uid = int.tryParse(pick.value) ?? 0;
          if (name.isEmpty || uid == 0) return;
          btn.disabled = true;
          if (await service.guildPropose(name, uid)) {
            await reload();
          } else {
            btn.disabled = false;
          }
        });
        box.append(nameInput);
        box.append(pick);
        box.append(btn);
        pane.append(box);
      }).catchError((_) {}));
    }
  }

  /// Report the avatar's explored atlas cells to the village's
  /// cumulative map — discoveries raise trade offers for the mayor.
  Future<void> _reportExplored() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastExploredReport < 60000) return;
    final raw = VillagePrefs.load()['explored'];
    if (raw is! Map || raw.isEmpty) return;
    final cells = <String>[
      for (final k in raw.keys)
        if (k.toString().contains(':')) k.toString().split(':').last,
    ];
    if (cells.isEmpty) return;
    // Skip the push when nothing new has been charted since last time —
    // peers may join later, but the 60s throttle already covers retries.
    if (cells.length == _exploredReported && _exploredReported > 0) return;
    _lastExploredReport = now;
    final res = await service.exploredReport(cells);
    if (!card.isConnected || res == null) return;
    _exploredReported = cells.length;
    final discoveries = (res['discoveries'] as List? ?? const [])
        .whereType<Map>()
        .toList();
    for (final d in discoveries) {
      _journalAdd(
          'discovered ${d['name'] ?? d['slug']} — trade offer sent to the mayor',
          x: agent.absX, z: agent.absZ);
    }
  }

  /// Mini geo-map of the avatar's explored cells: hex per atlas cell,
  /// villages ringed, the avatar's current cell highlighted.
  /// Probe presence + position every 10s and narrate what happened.
  Future<void> _journalTick() async {
    if (!agent.running || !card.isConnected) return;
    final km = knownMapCanvas;
    if (km != null && km.isConnected) _drawKnownMap(km);
    final px = agent.x, pz = agent.z;
    final ax = agent.absX, az = agent.absZ;

    // Atlas tile crossing: which village tile is the avatar standing in?
    String? tileName;
    for (final v in _atlasVillages) {
      final geo = _asMap(v['geo']) ?? {};
      final ox = ((geo['x'] as num?)?.toInt() ?? 0) *
          VillageAvatarAgent.tilePitch;
      final oz = ((geo['y'] as num?)?.toInt() ?? 0) *
          VillageAvatarAgent.tilePitch;
      if ((ax - ox).abs() <= 22 && (az - oz).abs() <= 22) {
        tileName = v['name']?.toString() ?? 'a village';
        break;
      }
    }
    if (tileName != null && tileName != _currentTile) {
      _journalAdd(tileName == _atlasSelfName
          ? 'returned to $tileName'
          : 'crossed into $tileName',
          x: ax, z: az);
      _currentTile = tileName;
    }

    // Zone transitions.
    String? zone;
    for (final z in _zones) {
      final d = math.sqrt((px - z.$2) * (px - z.$2) + (pz - z.$3) * (pz - z.$3));
      if (d < z.$4) {
        zone = z.$1;
        break;
      }
    }
    if (zone != _currentZone) {
      if (zone != null) {
        _journalAdd('wandered into $zone', x: ax, z: az);
      } else if (_currentZone != null) {
        _journalAdd('stepped back into the open', x: ax, z: az);
      }
      _currentZone = zone;
    }

    // Presence: meetings, origin discoveries, gap reports.
    final data = await service.presence();
    if (!card.isConnected) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final list = (data['presence'] as List? ?? const []).whereType<Map>();
    for (final e in list) {
      final m = e.cast<String, dynamic>();
      final ex = (m['x'] as num?)?.toDouble() ?? 99;
      final ez = (m['z'] as num?)?.toDouble() ?? 99;
      final d = math.sqrt((ax - ex) * (ax - ex) + (az - ez) * (az - ez));
      // Skip ourselves (same spot = our own echoed presence).
      if (d < 0.6) continue;
      final name = (m['name'] ?? 'Someone').toString();
      final origin = m['origin']?.toString();
      final label = origin == null ? name : '$name from $origin';

      if (d < 2.6) {
        final key = 'meet:${m['key']}';
        final last = _meetCooldown[key] ?? 0;
        if (now - last > 90000) {
          _meetCooldown[key] = now;
          _journalAdd('crossed paths with $label', x: ex, z: ez);
        }
      }
      if (origin != null && _seenOrigins.add(origin)) {
        _journalAdd('discovered a new village: $origin', x: ex, z: ez);
      }
    }

    // Gap reports (admin-readable on the node).
    final gapsData = await service.gaps();
    if (gapsData != null && card.isConnected) {
      final gaps = (gapsData['gaps'] as List? ?? const []).whereType<Map>();
      for (final g in gaps) {
        final msg = (g['msg'] ?? g['message'])?.toString() ?? '';
        if (msg.isNotEmpty && _seenGaps.add(msg)) {
          _journalAdd('world gap reported: $msg');
        }
      }
    }

    unawaited(_reportExplored());
    if (card.isConnected) renderJournal(_journalHost ?? pane);
  }

  void renderVillageConfig(HTMLDivElement pane, Future<void> Function() reload) {
    // Node admins (and village elders/reeves) can rename + restyle.
    String? role;
    try {
      role = locator.get<AuthService>().userRole?.name;
    } catch (_) {}
    final res = _snap.me;
    {
      final vRole = res?['member']?['role']?.toString() ?? '';
      final isAdmin = vRole == 'reeve' ||
          vRole == 'mayor' ||
          vRole == 'elder' ||
          role == 'admin' ||
          role == 'superAdmin' ||
          role == 'superadmin';
      if (!isAdmin) return;
      final box = document.createElement('div') as HTMLDivElement
        ..className = 'village-avatar-settings';
      box.append(document.createElement('h4') as HTMLHeadingElement
        ..className = 'village-subhead'
        ..textContent = 'Village settings');
      final nameInput = document.createElement('input') as HTMLInputElement
        ..className = 'village-input'
        ..placeholder = 'Village name'
        ..setAttribute('data-draft', 'village-name');
      final themeSelect = document.createElement('select') as HTMLSelectElement
        ..className = 'village-input';
      for (final t in ['meadow', 'fairy', 'dusk', 'frost', 'atlantis']) {
        final opt = document.createElement('option') as HTMLOptionElement
          ..value = t
          ..textContent = t;
        themeSelect.append(opt);
      }
      final save = document.createElement('button') as HTMLButtonElement
        ..className = 'village-btn'
        ..type = 'button'
        ..textContent = 'Save';
      save.onClick.listen((_) async {
        save.disabled = true;
        if (await service.saveConfig(
            name: nameInput.value.trim().isEmpty ? null : nameInput.value.trim(),
            theme: themeSelect.value)) {
          await reload();
        }
        save.disabled = false;
      });
      box.append(nameInput);
      box.append(themeSelect);
      box.append(save);
      pane.append(box);
    }
  }

  /// Village Control — role-gated settlement policy: autopilot
  /// sub-toggles (auto trade, auto mutual aid) and the village's
  /// cumulative discovered map. Per-partner trade settings land with
  /// the trust-economy backend.
  void renderVillageControl(HTMLDivElement pane, Future<void> Function() reload) {
    String? role;
    try {
      role = locator.get<AuthService>().userRole?.name;
    } catch (_) {}
    // Village management is node-admin only — whoever hosts the
    // village (the admin who flipped the switch) is its mayor.
    final isAdmin = role == 'admin' ||
        role == 'superAdmin' ||
        role == 'superadmin';
    if (!isAdmin) {
      // Say why the section is empty instead of rendering nothing —
      // a silent gap looks like a missing feature.
      final note = document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent =
            'Village control is available to node admins only — '
            'sign in with an admin account to manage hosting.';
      pane.append(note);
      return;
    }

    // Renders straight from the snapshot — no me() gate, so the host
    // switch is always reachable for a node admin even before they
    // hold a village membership.
    {
      final box = document.createElement('div') as HTMLDivElement
        ..className = 'village-avatar-settings';
      box.append(document.createElement('h4') as HTMLHeadingElement
        ..className = 'village-subhead'
        ..textContent = 'Village control');

      // Server state: hosting flag + vitals autopilot toggles.
      final host = _snap.host;
      final vit = _snap.vitals;
      final v = _asMap(vit?['vitals']) ??
          vit?.cast<String, dynamic>() ??
          const <String, dynamic>{};
      bool flag(String k) => v[k] == true;

      void addToggle(String label, String hint, bool checked,
          Future<bool> Function(bool) setter, {bool dangerous = false}) {
        final row = document.createElement('label') as HTMLLabelElement
          ..className = 'village-toggle';
        final cb = document.createElement('input') as HTMLInputElement
          ..type = 'checkbox'
          ..checked = checked;
        cb.onChange.listen((_) async {
          cb.disabled = true;
          final ok = await setter(cb.checked);
          cb.disabled = false;
          if (!ok) cb.checked = !cb.checked;
        });
        row.append(cb);
        row.append(document.createElement('span') as HTMLSpanElement
          ..textContent = ' $label'
          ..style.color = dangerous ? '#e0a0a0' : '');
        box.append(row);
        box.append(document.createElement('p') as HTMLParagraphElement
          ..className = 'village-hint'
          ..textContent = hint);
      }

      // Hosting master switch — creates/dissolves the settlement.
      addToggle(
        'Host village',
        'Run the settlement: workers, explorers, trade and mutual aid. '
            'Turning it off dissolves memberships — everyone becomes a stranger.',
        host?['hosted'] == true,
        (on) async {
          final ok = await service.hostVillage(on);
          if (ok) await reload();
          return ok;
        },
        dangerous: true,
      );

      // Management autopilots — all default on for a hosted village.
      addToggle('Autopilot',
          'Manage workers and explorers, and run village actions on the neediest vital.',
          flag('autopilot'), service.vitalsAutopilot);
      addToggle('Auto trade',
          'Accept pending trade offers each vitals tick — roads and caravans run themselves.',
          flag('autoTrade') || flag('auto_trade'), service.vitalsAutoTrade);
      addToggle('Auto mutual aid',
          'Ship surplus to partners in need each vitals tick.',
          flag('autoAid') || flag('auto_aid'), service.vitalsAutoAid);

      // Layout reset — clears this village's explored map and
      // construction tracking so the settlement rebuilds from
      // scratch. Membership, economy and the world geomap stay.
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-subhead'
        ..textContent = 'World');
      final resetBtn = document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className = 'village-btn village-btn-danger'
        ..textContent = 'Reset village layout';
      resetBtn.onClick.listen((_) {
        OpaModal.show(
          title: 'Reset village layout?',
          size: 'small',
          contentHtml: '''
            <p style="margin:0 0 12px">This clears the village's explored
            map and restarts all construction — every building goes back
            to its build site and the crew raises them again. Your
            explored lands fog over until you walk them again.</p>
            <div style="display:flex;gap:8px;justify-content:flex-end">
              <button type="button" class="opa-btn" data-action="close-modal">Cancel</button>
              <button type="button" class="opa-btn opa-btn-danger" id="village-layout-reset-confirm">Reset</button>
            </div>''',
          onReady: (host) {
            OpaModal.wire(host);
            (host.querySelector('#village-layout-reset-confirm')
                    as HTMLButtonElement?)
                ?.onClick
                .listen((_) async {
              OpaModal.close();
              resetBtn.disabled = true;
              final ok = await service.layoutReset();
              resetBtn.disabled = false;
              if (ok) {
                // The local explored map is per-browser — clear it so
                // this admin's fog-of-war resets too.
                final prefs = VillagePrefs.load()
                  ..remove('explored');
                VillagePrefs.save(prefs);
                await reload();
              }
            });
          },
        );
      });
      box.append(resetBtn);
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent = 'Clears explored lands + construction progress; '
            'members, resources and the world map are kept.');

      // World reset — the from-scratch button: every village, member,
      // road, resource and the geomap itself is wiped. The default
      // village re-provisions dormant; hosted villages need re-hosting.
      final worldResetBtn =
          document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className = 'village-btn village-btn-danger'
        ..textContent = 'Reset world (everything)';
      worldResetBtn.onClick.listen((_) {
        OpaModal.show(
          title: 'Reset the entire world?',
          size: 'small',
          contentHtml: '''
            <p style="margin:0 0 12px">This wipes <strong>everything</strong>:
            all villages, memberships, petitions, posts, events,
            resources, guilds, roads, the world map and every explored
            cell. Everyone becomes a stranger; hosted villages must be
            re-hosted. User accounts and site settings are kept.</p>
            <div style="display:flex;gap:8px;justify-content:flex-end">
              <button type="button" class="opa-btn" data-action="close-modal">Cancel</button>
              <button type="button" class="opa-btn opa-btn-danger" id="village-world-reset-confirm">Reset world</button>
            </div>''',
          onReady: (host) {
            OpaModal.wire(host);
            (host.querySelector('#village-world-reset-confirm')
                    as HTMLButtonElement?)
                ?.onClick
                .listen((_) async {
              OpaModal.close();
              worldResetBtn.disabled = true;
              final ok = await service.worldReset();
              worldResetBtn.disabled = false;
              if (ok) {
                final prefs = VillagePrefs.load()
                  ..remove('explored');
                VillagePrefs.save(prefs);
                await reload();
              }
            });
          },
        );
      });
      box.append(worldResetBtn);
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent = 'Nuclear option: wipes all villages, members, '
            'roads, resources and the world map. Re-host afterwards.');

      // Invite a stranger straight to membership (elder+ server-side).
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-subhead'
        ..textContent = 'Invite a stranger');
      final inviteRow = document.createElement('div') as HTMLDivElement
        ..style.display = 'flex'
        ..style.gap = '6px';
      final inviteInput = document.createElement('input') as HTMLInputElement
        ..type = 'email'
        ..placeholder = 'user@example.com'
        ..style.flex = '1'
        ..style.minWidth = '0';
      final inviteBtn = document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className = 'village-btn'
        ..textContent = 'Invite';
      inviteBtn.onClick.listen((_) async {
        final email = inviteInput.value.trim();
        if (email.isEmpty) return;
        inviteBtn.disabled = true;
        final ok = await service.invite(email);
        inviteBtn.disabled = false;
        inviteInput.value = '';
        if (!ok) {
          inviteBtn.textContent = 'No such user';
          Timer(const Duration(seconds: 2),
              () => inviteBtn.textContent = 'Invite');
        } else {
          await reload();
        }
      });
      inviteRow.append(inviteInput);
      inviteRow.append(inviteBtn);
      box.append(inviteRow);

      // Pending join petitions — approve or deny from management;
      // they also appear on the hall notice wall.
      final pet = _snap.petitions;
      final pending = ((pet?['petitions'] as List?) ?? const [])
            .whereType<Map>()
            .toList();
        if (pending.isNotEmpty) {
          box.append(document.createElement('p') as HTMLParagraphElement
            ..className = 'village-subhead'
            ..textContent = 'Petitions (${pending.length})');
          for (final p in pending) {
            final pid = int.tryParse('${p['id']}') ?? 0;
            if (pid == 0) continue;
            final row = document.createElement('div') as HTMLDivElement
              ..className = 'village-petition-row'
              ..style.display = 'flex'
              ..style.alignItems = 'center'
              ..style.gap = '6px'
              ..style.marginBottom = '4px';
            row.append(document.createElement('span') as HTMLSpanElement
              ..textContent =
                  '${p['user_name'] ?? p['name'] ?? 'Petitioner'}'
              ..style.flex = '1');
            for (final (action, label) in [('approve', '✓'), ('deny', '✗')]) {
              final b = document.createElement('button') as HTMLButtonElement
                ..type = 'button'
                ..className = 'village-btn'
                ..textContent = label;
              b.onClick.listen((_) async {
                b.disabled = true;
                await service.resolvePetition(pid, action);
                await reload();
              });
              row.append(b);
            }
            box.append(row);
          }
        }

      // Discovered map — the village's cumulative explored cells
      // (union of member + NPC charting) with atlas villages marked.
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-subhead'
        ..textContent = 'Discovered map');
      final mapCanvas = document.createElement('canvas') as HTMLCanvasElement
        ..className = 'village-known-map'
        ..width = 320
        ..height = 150
        ..style.width = '100%'
        ..style.height = '140px'
        ..style.display = 'block'
        ..style.borderRadius = '6px'
        ..style.background = '#141d16';
      box.append(mapCanvas);
      try {
        final exp = _snap.explored;
        final cells = (exp?['cells'] as List? ?? const [])
            .map((c) => '$c')
            .where((c) => c.contains(','))
            .toList();
        final ctx = mapCanvas.getContext('2d');
        if (ctx is CanvasRenderingContext2D) {
          final rd = _snap.roads;
          drawKnownLandsMap(
            ctx,
            width: mapCanvas.width.toDouble(),
            height: mapCanvas.height.toDouble(),
            explored: {for (final c in cells) c: ''},
            villages: [
              for (final v in _atlasVillages)
                (
                  gx: (_asMap(v['geo'])?['x'] as num?)?.toInt() ?? 0,
                  gz: (_asMap(v['geo'])?['y'] as num?)?.toInt() ?? 0,
                  name: v['name']?.toString() ?? 'Village',
                ),
            ],
            roads: (rd?['roads'] as List? ?? const [])

                .whereType<Map>()
                .map((r) => r.cast<String, dynamic>())
                .toList(),
          );
        }
      } catch (_) {}

      // Trade policy per known village — reserves, mutual aid, aid
      // threshold. Policies persist server-side; elder+ to save.
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-subhead'
        ..textContent = 'Trade policy');
      final known = <String, String>{}; // partner key -> label
      for (final v in _atlasVillages) {
        if (v['self'] == true) continue;
        final geo = _asMap(v['geo']) ?? {};
        final key = v['slug']?.toString() ??
            '${(geo['x'] as num?)?.toInt() ?? 0},${(geo['y'] as num?)?.toInt() ?? 0}';
        known[key] = v['name']?.toString() ?? key;
      }
      if (known.isEmpty) {
        box.append(document.createElement('p') as HTMLParagraphElement
          ..className = 'village-hint'
          ..textContent =
              'No other villages known yet — explorers chart them.');
      } else {
        final policies = <String, Map<String, dynamic>>{};
        final tp = _snap.tradePolicy;
        final partners = _asMap(tp?['partners']) ?? const {};
        partners.forEach((k, v) {
          if (v is Map) {
            policies['$k'] = v.cast<String, dynamic>();
          }
        });

        final pick = document.createElement('select') as HTMLSelectElement
          ..className = 'village-input';
        for (final e in known.entries) {
          pick.append(document.createElement('option') as HTMLOptionElement
            ..value = e.key
            ..textContent = e.value);
        }
        box.append(pick);

        Map<String, dynamic> current() =>
            policies[pick.value] ?? const {};
        int num_(String k, int dflt) =>
            (current()[k] as num?)?.toInt() ?? dflt;

        final fields = <String, HTMLInputElement>{};
        for (final (key, label, dflt) in [
          ('reserve_food', 'Keep food', 0),
          ('reserve_water', 'Keep water', 0),
          ('aid_threshold', 'Aid below vital', 30),
        ]) {
          final row = document.createElement('label') as HTMLLabelElement
            ..className = 'village-body-row';
          row.append(document.createElement('span') as HTMLSpanElement
            ..className = 'village-hint'
            ..textContent = '$label:');
          final inp = document.createElement('input') as HTMLInputElement
            ..className = 'village-input'
            ..type = 'number'
            ..min = '0'
            ..value = '${num_(key, dflt)}';
          fields[key] = inp;
          row.append(inp);
          box.append(row);
        }
        final aidRow = document.createElement('label') as HTMLLabelElement
          ..className = 'village-toggle';
        final aidCb = document.createElement('input') as HTMLInputElement
          ..type = 'checkbox'
          ..checked = current()['mutual_aid'] == true;
        aidRow.append(aidCb);
        aidRow.append(document.createElement('span') as HTMLSpanElement
          ..textContent = ' Mutual aid with ${known[pick.value] ?? 'this village'}');
        box.append(aidRow);

        // Repopulate fields when the partner changes.
        pick.onChange.listen((_) {
          for (final e in fields.entries) {
            e.value.value = '${num_(e.key, e.key == 'aid_threshold' ? 30 : 0)}';
          }
          aidCb.checked = current()['mutual_aid'] == true;
        });

        final save = document.createElement('button') as HTMLButtonElement
          ..className = 'village-btn'
          ..type = 'button'
          ..textContent = 'Save policy';
        save.onClick.listen((_) async {
          save.disabled = true;
          final ok = await service.tradePolicySave(pick.value, {
            'reserve_food': int.tryParse(fields['reserve_food']!.value) ?? 0,
            'reserve_water': int.tryParse(fields['reserve_water']!.value) ?? 0,
            'aid_threshold': int.tryParse(fields['aid_threshold']!.value) ?? 30,
            'mutual_aid': aidCb.checked,
          });
          if (ok) {
            policies[pick.value] = {
              'reserve_food': int.tryParse(fields['reserve_food']!.value) ?? 0,
              'reserve_water': int.tryParse(fields['reserve_water']!.value) ?? 0,
                'aid_threshold': int.tryParse(fields['aid_threshold']!.value) ?? 30,
              'mutual_aid': aidCb.checked,
            };
          }
          save.disabled = false;
        });
        box.append(save);
      }

      // Mutual aid — recent shipments plus a manual send form.
      // Reserves and thresholds come from the trade policies above.
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-subhead'
        ..textContent = 'Mutual aid');
      final aid = _snap.aid;
      {
        final ships = (aid?['shipments'] as List? ?? const [])
            .whereType<Map>()
            .take(5);
        var any = false;
        for (final s in ships) {
          any = true;
          final sent = s['direction']?.toString() == 'sent';
          final who = sent
              ? (s['to'] ?? s['partner'] ?? 'partner')
              : (s['from'] ?? s['partner'] ?? 'neighbor');
          box.append(document.createElement('p') as HTMLParagraphElement
            ..className = 'village-hint'
            ..textContent =
                '${sent ? '→' : '←'} $who — ${s['amount']} ${s['resource']}');
        }
        if (!any) {
          box.append(document.createElement('p') as HTMLParagraphElement
            ..className = 'village-hint'
            ..textContent = 'No aid shipments yet.');
        }
      }

      if (known.isNotEmpty) {
        final aidPick = document.createElement('select') as HTMLSelectElement
          ..className = 'village-input';
        for (final e in known.entries) {
          aidPick.append(document.createElement('option') as HTMLOptionElement
            ..value = e.key
            ..textContent = e.value);
        }
        box.append(aidPick);
        final resPick = document.createElement('select') as HTMLSelectElement
          ..className = 'village-input';
        for (final r in ['food', 'water']) {
          resPick.append(document.createElement('option') as HTMLOptionElement
            ..value = r
            ..textContent = r);
        }
        box.append(resPick);
        final amt = document.createElement('input') as HTMLInputElement
          ..className = 'village-input'
          ..type = 'number'
          ..min = '1'
          ..max = '200'
          ..value = '10';
        box.append(amt);
        final sendBtn = document.createElement('button') as HTMLButtonElement
          ..className = 'village-btn'
          ..type = 'button'
          ..textContent = 'Send aid';
        final aidHint = document.createElement('p') as HTMLParagraphElement
          ..className = 'village-hint';
        sendBtn.onClick.listen((_) async {
          sendBtn.disabled = true;
          aidHint.textContent = '';
          final ok = await service.aidSend(
              aidPick.value, resPick.value,
              num.tryParse(amt.value) ?? 10);
          if (ok) {
            aidHint.textContent = 'Aid shipped — surplus above reserve sent.';
            unawaited(reload());
          } else {
            aidHint.textContent =
                'Could not send — check reserves and partner.';
            sendBtn.disabled = false;
          }
        });
        box.append(sendBtn);
        box.append(aidHint);
      }

      // Trust — derived standing per partner village.
      {
        final trust = _snap.trust;
        final partners = _asMap(trust?['partners']) ?? const {};
        if (partners.isNotEmpty) {
          box.append(document.createElement('p') as HTMLParagraphElement
            ..className = 'village-subhead'
            ..textContent = 'Trust');
          final entries = partners.entries.toList()
            ..sort((a, b) => ((b.value as Map)['score'] as num? ?? 0)
                .compareTo((a.value as Map)['score'] as num? ?? 0));
          for (final e in entries.take(8)) {
            final t = (e.value as Map).cast<String, dynamic>();
            final label = known[e.key] ??
                _atlasVillages
                    .where((v) => v['slug']?.toString() == e.key)
                    .map((v) => v['name']?.toString() ?? e.key)
                    .firstOrNull ??
                e.key;
            box.append(document.createElement('p') as HTMLParagraphElement
              ..className = 'village-hint'
              ..textContent =
                  '$label — ${t['level']} (${t['score']})');
          }
        }
      }

      pane.append(box);
    }
  }

  Iterable<HTMLElement> _draftFields() sync* {
    final list = pane.querySelectorAll('[data-draft]');
    for (var i = 0; i < list.length; i++) {
      final el = list.item(i);
      if (el is HTMLElement) yield el;
    }
  }

  String? _fieldValue(HTMLElement el) {
    if (el is HTMLInputElement) return el.value;
    if (el is HTMLTextAreaElement) return el.value;
    if (el is HTMLSelectElement) return el.value;
    return null;
  }

  void _setFieldValue(HTMLElement el, String v) {
    if (el is HTMLInputElement) {
      el.value = v;
    } else if (el is HTMLTextAreaElement) {
      el.value = v;
    } else if (el is HTMLSelectElement) {
      el.value = v;
    }
  }

  void _snapshotDrafts() {
    for (final el in _draftFields()) {
      final key = el.getAttribute('data-draft');
      final v = _fieldValue(el);
      if (key != null && key.isNotEmpty && v != null) _drafts[key] = v;
    }
  }

  void _restoreDrafts() {
    for (final el in _draftFields()) {
      final key = el.getAttribute('data-draft');
      final draft = key == null ? null : _drafts[key];
      if (draft != null) _setFieldValue(el, draft);
    }
  }

  /// True when focus is in an editable field inside this widget —
  /// reloads are deferred so typing is never interrupted.
  bool _userTyping() {
    final el = document.activeElement;
    return el is HTMLElement &&
        card.contains(el) &&
        (el is HTMLInputElement ||
            el is HTMLTextAreaElement ||
            el is HTMLSelectElement);
  }

  /// Debounced reload on broadcast; retries while the user is typing
  /// so a mid-sentence refresh never eats a draft.
  void _scheduleLiveReload() {
    _liveDebounce?.cancel();
    _liveDebounce = Timer(const Duration(milliseconds: 600), () async {
      if (!card.isConnected) return;
      if (_userTyping()) {
        _scheduleLiveReload();
        return;
      }
      final r = _reloadCallback;
      if (r != null) await r();
    });
  }

  /// Live updates over the shared Reverb socket: `village-updated`
  /// broadcasts (membership, petitions, posts, vitals, trade…) trigger
  /// an instant reload. The WidgetPoller remains as the no-socket
  /// fallback. Nodes broadcast on `village-updates.<site-domain>`,
  /// which differs from the dashboard host when the widget is reached
  /// through Control's proxy — subscribe to both candidates.
  void _connectLive() {
    if (_liveConnected) return;
    RealtimeService? realtime;
    try {
      realtime = locator.get<RealtimeService>();
    } catch (_) {}
    if (realtime == null || !realtime.isLive) return;

    final channels = <String>{
      'village-updates.${window.location.hostname}',
    };
    final slug = journalSlug;
    if (slug != null && slug.contains('-')) {
      final parts = slug.split('-');
      channels.add(
          'village-updates.${parts.sublist(0, parts.length - 1).join('-')}.${parts.last}');
    }
    for (final ch in channels) {
      realtime.subscribe(ch);
    }
    _liveSub = realtime.events.listen((event) {
      final name = (event['event'] ?? event['type'])?.toString() ?? '';
      if (name != 'village-updated') return;
      _scheduleLiveReload();
    });
    _liveConnected = true;
  }

  String? _lastSig;

  Future<void> _load({required bool force}) async {
    // Sections get a forced-reload callback: their mutations must
    // rebuild even when the info signature hasn't changed yet.
    Future<void> forceReload() => _load(force: true);
    _snapshotDrafts();
    try {
      final info = await service.info();
      if (!card.isConnected) return;
      final village = _asMap(info['village']) ?? {};
      journalSlug = village['slug']?.toString();
      service.villageSlug = journalSlug;
      _connectLive();
      _journalLoad();
      if (view == 'widget') {
        // FP scene removed from dashboards — the widget view is now a
        // lightweight card that links through to /village.
        if (!_chromeBuilt) {
          _chromeBuilt = true;
          final village = _asMap(info['village']) ?? {};
          pane.append(document.createElement('p') as HTMLParagraphElement
            ..className = 'village-hint'
            ..textContent =
                '${village['name'] ?? 'The Village'} — ${info['member_count'] ?? 0} villagers');
          pane.append(document.createElement('a') as HTMLAnchorElement
            ..className = 'village-btn'
            ..href = '/village'
            ..textContent = 'Enter the village →');
        }
        return;
      }
      // Signature gate: identical info means every section below would
      // render the same DOM — skip the wipe/rebuild and just tick the
      // journal. Live events and user actions come through reload().
      final sig = jsonEncode(info);
      if (!force && sig == _lastSig) {
        unawaited(_journalTick());
        return;
      }
      _lastSig = sig;
      _memberCount = (info['member_count'] as num?)?.toInt() ?? 0;
      _marketCount = (info['market'] as num?)?.toInt() ?? 0;

      // Which sections will render this load — the snapshot only
      // fetches endpoints those sections consume.
      final needed = <String>{
        for (final s in ['standing', 'vouches', 'avatar', 'board', 'stats',
            'status', 'commons', 'trade', 'guilds', 'config', 'control',
            'walkthrough', 'scene', 'journal', 'news'])
          if (show(s)) s,
      };

      // Static chrome is built once — the pane is never wiped, so
      // scroll position, focus and canvas state survive every reload.
      if (!_chromeBuilt) {
        _chromeBuilt = true;
        pane.append(document.createElement('p') as HTMLParagraphElement
          ..className = 'village-hint'
          ..textContent =
              '${village['name'] ?? 'The Village'} — ${info['member_count'] ?? 0} villagers');
        final enter = document.createElement('a') as HTMLAnchorElement
          ..className = 'village-btn'
          ..href = '/village'
          ..textContent = 'Enter the village →';
        pane.append(enter);
      }

      // Role chips live in their own section box — cheap to rebuild.
      final chipsBox = _sectionBox('stats');
      chipsBox.textContent = '';
      final roles = _asMap(info['roles']) ?? {};
      final chips = document.createElement('div') as HTMLDivElement
        ..className = 'village-stats';
      for (final entry in roles.entries) {
        final chip = document.createElement('span') as HTMLSpanElement
          ..className = 'village-chip'
          ..textContent = '${entry.key}: ${entry.value}';
        chips.append(chip);
      }
      chipsBox.append(chips);

      // Data fetch — snapshot (all visible sections' endpoints), atlas
      // and world map in parallel. Renderers below are synchronous.
      final buildings = _civicUnlocked(_memberCount);
      final results = await Future.wait([
        service.snapshot(needed, buildings: buildings),
        service.atlas().catchError((_) => <String, dynamic>{}),
        service.world().catchError((_) => <String, dynamic>{}),
      ]);
      if (!card.isConnected) return;
      _snap = results[0] as VillageSnapshot;
      // Membership fields feed role-gated sections (trade decisions,
      // commons actions, guild founding) — resolve once per load.
      final meRes = _snap.me;
      final meMember = _asMap(meRes?['member']);
      _myRoleRank = (meRes?['role_rank'] as num?)?.toInt();
      _myUserId = (meMember?['user_id'] as num?)?.toInt();
      final atlas = results[1] as Map<String, dynamic>;
      final wd = results[2] as Map<String, dynamic>;
      {
        final villages = (atlas['villages'] as List? ?? const [])
            .whereType<Map>()
            .map((v) => v.cast<String, dynamic>())
            .toList();
        _atlasVillages = villages;
        agent.villages = villages;
        for (final v in villages) {
          if (v['self'] == true) {
            _atlasSelfName = v['name']?.toString();
            final geo = _asMap(v['geo']) ?? {};
            agent.offX = ((geo['x'] as num?)?.toInt() ?? 0) *
                VillageAvatarAgent.tilePitch;
            agent.offZ = ((geo['y'] as num?)?.toInt() ?? 0) *
                VillageAvatarAgent.tilePitch;
            agent.theme = v['theme']?.toString() ?? 'meadow';
            _currentTile = _atlasSelfName;
            break;
          }
        }
        // Geo-map bounds from the hub world map — wanderers range the
        // whole map, sleepwalkers stay inside explored cells.
        agent.setWorldBounds(
          (wd['min_x'] as num?)?.toInt() ?? -10,
          (wd['max_x'] as num?)?.toInt() ?? 10,
          (wd['min_y'] as num?)?.toInt() ?? -10,
          (wd['max_y'] as num?)?.toInt() ?? 10,
        );
      }

      // Each section renders into its own persistent container — a
      // reload updates only the sections whose data changed, and a
      // section containing the focused element is left untouched so
      // typing is never interrupted.
      void sec(String key, void Function(HTMLDivElement box) render) {
        final box = _sectionBox(key);
        // Skip only while the user is editing text — a focused button
        // must not freeze its section after a mutation reload.
        final ae = document.activeElement;
        final editing = ae is HTMLInputElement ||
            ae is HTMLTextAreaElement ||
            ae is HTMLSelectElement;
        if (editing && box.contains(ae)) return;
        box.textContent = '';
        try {
          render(box);
        } catch (e, st) {
          // One bad section must not take down the whole widget.
          TrellisLogger.error('Village section "$key" failed: $e', e, st);
          box.textContent = '';
          box.append(document.createElement('p') as HTMLParagraphElement
            ..className = 'village-hint'
            ..textContent = 'This section failed to load.');
        }
      }

      if (show('standing')) sec('standing', (b) => renderStanding(b, forceReload));
      if (show('vouches')) sec('vouches', (b) => renderVouches(b, forceReload));
      if (show('avatar')) sec('avatar', (b) => renderAvatarSettings(b));
      if (show('board')) sec('board', (b) => renderBoard(b));
      if (show('stats')) sec('management', (b) => renderManagement(b, forceReload, actions: view != 'avatar'));
      if (show('status')) sec('status', (b) => renderVillageStatus(b));
      if (show('commons')) sec('commons', (b) => renderCommons(b, forceReload));
      if (show('trade')) sec('trade', (b) => renderTrade(b, forceReload));
      if (show('guilds')) sec('guilds', (b) => renderGuilds(b, forceReload));
      if (show('config')) sec('config', (b) => renderVillageConfig(b, forceReload));
      if (show('control')) sec('control', (b) => renderVillageControl(b, forceReload));
      if (show('walkthrough')) sec('walkthrough', (b) => renderWalkthrough(b));
      if (show('scene')) _loadSceneView(info);
      if (show('journal')) sec('journal', (b) => renderJournal(b));
      if (show('news')) sec('news', (b) => renderNews(b));
      _restoreDrafts();
      unawaited(_journalTick());
    } catch (e, st) {
      if (card.isConnected) {
        pane.textContent = 'Village unavailable: $e';
      }
      TrellisLogger.error('Village widget load failed: $e', e, st);
    }
  }

  /// Soft refresh — used by the poll fallback. Skips the DOM rebuild
  /// entirely when the village info payload is unchanged, so quiet
  /// periods don't flicker the whole widget every 30s.
  Future<void> load() => _load(force: false);

  /// Forced refresh — user actions, live `village-updated` events and
  /// the manual refresh button always rebuild.
  Future<void> reload() => _load(force: true);

  _reloadCallback = reload;
  refresh.onClick.listen((_) => reload());
  _fpExitSpaceRef = _fpExitSpace;
  load();
  startWander();
  journalTimer ??= Timer.periodic(
      const Duration(seconds: 10), (_) => unawaited(_journalTick()));
  _mapTimer ??= Timer.periodic(const Duration(seconds: 2), (_) {
    final km = knownMapCanvas;
    if (km != null && km.isConnected) {
      _drawKnownMap(km);
      final n = VillagePrefs.exploredCount();
      final cgx =
          ((agent.absX + 22) / VillageAvatarAgent.tilePitch).floor();
      final cgz =
          ((agent.absZ + 22) / VillageAvatarAgent.tilePitch).floor();
      final label =
          'Known lands: $n ${n == 1 ? 'place' : 'places'} · at $cgx,$cgz';
      if (label != _lastKnownLabel) {
        _lastKnownLabel = label;
        _knownLabel?.textContent = label;
      }
    }
  });
  onWidgetRemoved(card, () {
    agent.stop();
    journalTimer?.cancel();
    _mapTimer?.cancel();
    walkTimer?.cancel();
    _liveDebounce?.cancel();
    _disposeScene();
    unawaited(_liveSub?.cancel() ?? Future.value());
  });

  // Poll fallback — covers the no-WebSocket case only. While the
  // realtime socket is live, `village-updated` broadcasts already drive
  // debounced reloads, so polling would just repaint identical data.
  // Skips ticks while the user is typing so drafts are never eaten
  // mid-sentence.
  autoRefreshWidget(card, 'village-overview', const Duration(seconds: 30),
      () async {
    if (_userTyping()) return;
    try {
      if (locator.get<RealtimeService>().isLive) return;
    } catch (_) {}
    await load();
  });

  return card;
}

/// [VillageFpApi] over the widget's shared [ApiClient] — the same
/// `/api/village/*` surface the /village first-person section uses.
/// Failures degrade to empty maps so the scene renders offline.
class _WidgetFpApi implements VillageFpApi {
  ApiClient get _client => locator.get<ApiClient>();

  @override
  Future<Map<String, dynamic>> getJson(String path) async {
    try {
      return await _client.getJson(path);
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  @override
  Future<Map<String, dynamic>?> post(String path,
      {Map<String, dynamic>? body}) async {
    try {
      return await _client.postJson(path, body: body ?? const {});
    } catch (_) {
      return null;
    }
  }

  @override
  bool get isAuthenticated => _client.token != null;

  /// Dashboard context — the fp session is the Trellis account itself,
  /// so no logout affordance is exposed inside the widget.
  @override
  void Function()? get logout => null;
}
