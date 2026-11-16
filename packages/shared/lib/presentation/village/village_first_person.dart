library trellis_shared.presentation.village.first_person;

import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;

import 'package:web/web.dart';

import '../../widgets/village/village_prefs.dart';
import '../sections/client_portal_common.dart';
import '../../widgets/widget_lifecycle.dart';
import 'village_biomes.dart';
import 'village_explorer.dart';
import 'village_known_map.dart';
import 'village_figure.dart';

/// First-person cartoon village renderer.
///
/// A dependency-free software 3D view: painter's-algorithm boxes for the
/// village buildings, a ground plane, billboarded avatar markers from
/// `/api/village/presence`, and WASD + drag-look controls. Mounted by the
/// `villageScene` section when `content.view == 'firstPerson'`; the DOM
/// top-down scene remains the default.
///
/// MVP rasterizer per docs/planning/VillageGuiPlan.md — a WebGL/Three.js
/// pass can replace it later without changing the presence/API contract.
class VillageFirstPerson {
  VillageFirstPerson({
    required this.api,
    required this.onOpenSpace,
    this.villageSlug,
    this.theme = VillageTheme.meadow,
    this.spawnX,
    this.spawnZ,
    this.startSpace,
  });

  /// API surface — the section passes its ApiClient-backed helpers.
  final VillageFpApi api;
  final String? villageSlug;
  final void Function(String space, Map<String, dynamic>? interior)
      onOpenSpace;

  /// Optional spawn override (e.g. `/village?at=x,z` deep links from the
  /// dashboard journal's "go there").
  final double? spawnX;
  final double? spawnZ;

  /// Optional building to step inside once the world has loaded — the
  /// public face starts visitors in the tavern (`startSpace: 'tavern'`).
  final String? startSpace;

  /// Visual theme — palettes, foliage, building colors, ambient props.
  /// Mutable: the section refreshes it when `/village/info` reports the
  /// node's configured theme.
  VillageTheme theme;

  // ------------------------------------------------------------------
  // World: axis-aligned boxes (center x/z, footprint w×d, height h).
  // ------------------------------------------------------------------

  /// Atlas: each village occupies a tile of [_tilePitch] world units;
  /// content spans ±20 so a 4-unit verge separates neighboring villages.
  static const double _tilePitch = 44.0;
  static const double _tileHalf = 22.0;
  static const double _eyeHeight = 1.7;
  static const double _moveSpeed = 4.0; // units/sec
  static const double _turnSpeed = 2.4; // rad/sec
  static const double _fov = 1.1;

  static final List<_Box> _boxes = [
    _Box('bulletin_board', 'Bulletin Board', -6, -10, 3.2, 2.4, 2.6, 0xE8C86A,
        shape: 'hip'),
    _Box('hall', 'The Hall', 0, -11, 5.0, 3.6, 3.4, 0xC87A4A,
        roofScale: 1.35),
    _Box('commons', 'The Commons', -10, 1, 3.0, 3.0, 2.2, 0x7AB86A,
        shape: 'hip'),
    _Box('guild_hall', 'Guild Hall', 10, 1, 3.4, 3.0, 2.8, 0x9A7AC8,
        shape: 'spire'),
    _Box('well', 'The Well', 0, -2, 1.6, 1.6, 1.0, 0x8A8A96, detailed: false),
    _Box('well_post1', '', -0.55, -2, 0.14, 0.14, 1.15, 0x6B4A2A,
        detailed: false),
    _Box('well_post2', '', 0.55, -2, 0.14, 0.14, 1.15, 0x6B4A2A,
        detailed: false),
    _Box('chimney_cap', '', 1.6, -11.7, 0.8, 0.8, 0.18, 0x7A4A2A,
        detailed: false, y0: 4.55),
    // Plaza fence: posts + rails on all four sides, gaps at the paths.
    _Box('fence_n1', '', -5, -7, 6, 0.14, 0.85, 0x8B6F4A, detailed: false),
    _Box('fence_n2', '', 5, -7, 6, 0.14, 0.85, 0x8B6F4A, detailed: false),
    _Box('fence_s1', '', -5, 7, 6, 0.14, 0.85, 0x8B6F4A, detailed: false),
    _Box('fence_s2', '', 5, 7, 6, 0.14, 0.85, 0x8B6F4A, detailed: false),
    _Box('fence_w1', '', -7, -5, 0.14, 6, 0.85, 0x8B6F4A, detailed: false),
    _Box('fence_w2', '', -7, 5, 0.14, 6, 0.85, 0x8B6F4A, detailed: false),
    _Box('fence_e1', '', 7, -5, 0.14, 6, 0.85, 0x8B6F4A, detailed: false),
    _Box('fence_e2', '', 7, 5, 0.14, 6, 0.85, 0x8B6F4A, detailed: false),
    // Hall chimney poking through the north roof slope.
    _Box('chimney', '', 1.6, -11.7, 0.55, 0.55, 1.5, 0xA0522D,
        detailed: false, y0: 3.1),
    // Signposts beside each plaza gate: wooden post + painted board.
    _Box('sign_n', '', 1.9, -6.9, 0.12, 0.12, 1.3, 0x6B4A2A, detailed: false),
    _Box('sign_n_b', '', 1.9, -6.9, 1.1, 0.08, 0.32, 0xC87A4A,
        detailed: false, y0: 1.02, solid: false),
    _Box('sign_s', '', -1.9, 6.9, 0.12, 0.12, 1.3, 0x6B4A2A, detailed: false),
    _Box('sign_s_b', '', -1.9, 6.9, 1.1, 0.08, 0.32, 0x7AB86A,
        detailed: false, y0: 1.02, solid: false),
    _Box('sign_w', '', -6.9, -1.9, 0.12, 0.12, 1.3, 0x6B4A2A, detailed: false),
    _Box('sign_w_b', '', -6.9, -1.9, 0.08, 1.1, 0.32, 0x9A7AC8,
        detailed: false, y0: 1.02, solid: false),
    _Box('sign_e', '', 6.9, 1.9, 0.12, 0.12, 1.3, 0x6B4A2A, detailed: false),
    _Box('sign_e_b', '', 6.9, 1.9, 0.08, 1.1, 0.32, 0xE8C86A,
        detailed: false, y0: 1.02, solid: false),
    // Tree trunks (foliage cones are added separately).
    _Box('tree1', '', -14, -6, 0.5, 0.5, 2.4, 0x6B4A2A, detailed: false,
        shape: 'cylinder'),
    _Box('tree2', '', -13, 7, 0.5, 0.5, 2.4, 0x6B4A2A, detailed: false,
        shape: 'cylinder'),
    _Box('tree3', '', -4, -14, 0.5, 0.5, 2.4, 0x6B4A2A, detailed: false,
        shape: 'cylinder'),
    _Box('tree4', '', 5, -14, 0.5, 0.5, 2.4, 0x6B4A2A, detailed: false,
        shape: 'cylinder'),
    _Box('tree5', '', 14, -8, 0.5, 0.5, 1.0, 0x6B4A2A, detailed: false,
        shape: 'cylinder'),
    _Box('tree6', '', 15, 9, 0.5, 0.5, 1.2, 0x6B4A2A, detailed: false,
        shape: 'cylinder'),
    _Box('tree7', '', -15, 11, 0.5, 0.5, 2.4, 0x6B4A2A, detailed: false,
        shape: 'cylinder'),
    _Box('tree8', '', 8, 13, 0.5, 0.5, 1.0, 0x6B4A2A, detailed: false,
        shape: 'cylinder'),
  ];

  /// Spaces reachable via the E-key proximity interaction.
  static const _enterable = {
    'bulletin_board',
    'hall',
    'commons',
    'guild_hall',
  };

  /// Trees: position + fairy species. Silhouettes differ per kind —
  /// pine (two-tier cones), spruce (three tiers), maple (wide dome),
  /// oak (big rounded crown), fern (flat frond fan), spiral shrub
  /// (stacked offset cones).
  static const _trees = <(double, double, String)>[
    (-14, -6, 'pine'),
    (-13, 7, 'spruce'),
    (-4, -14, 'maple'),
    (5, -14, 'oak'),
    (14, -8, 'fern'),
    (15, 9, 'spiral'),
    (-15, 11, 'pine'),
    (8, 13, 'fern'),
  ];

  /// Approximate canopy radius per species, for occlusion/probes.
  static const _kindRadius = {
    'pine': 1.5,
    'spruce': 1.4,
    'maple': 1.8,
    'oak': 1.9,
    'fern': 1.5,
    'spiral': 1.0,
  };

  /// Meadow-theme leaf color per species (fairy theme overrides via
  /// [VillageTheme.foliage]).
  static const _kindLeaf = {
    'pine': 0x2E7D32,
    'spruce': 0x1B5E20,
    'maple': 0x43A047,
    'oak': 0x2E7D32,
    'fern': 0x66BB3A,
    'spiral': 0x26A69A,
  };

  // Village atlas tiles (self + mesh peers), loaded async on mount.
  final List<_Tile> _tiles = [_Tile(0, 0, 'The Village', true)];
  double _offX = 0, _offZ = 0; // self tile's world offset

  /// Permanent trade roads from the hub geo map. Under-construction
  /// roads get a road-crew worker walking the route between villages.
  List<Map<String, dynamic>> _roads = const [];
  int _roadsFetchedAt = 0;

  /// Civic construction state for the home village, reported by
  /// /village/vitals (building id → finished). Peer villages' civic
  /// buildings always render finished — only our own build progress
  /// is known locally.
  /// Civic construction progress for the home village (0–1 per
  /// building id; 1.0 = finished), reported by the vitals endpoint.
  final Map<String, double> _constructionProgress = {};
  bool _constructionLoaded = false;
  int _constructionFetchedAt = 0;

  /// Home-village vitals (food/water/shelter/coin/morale, 0–100) from
  /// the same throttled poll — drives NPC behaviour: hungry villages
  /// bench peddlers at the plaza, low morale slows everyone.
  Map<String, dynamic> _vitals = const {};
  /// Local-layout face templates keyed by theme id — each village tile
  /// renders buildings/trees in its own theme's palette.
  final Map<String, List<_Face>> _templates = {};
  final Map<String, List<_Face>> _tileFaces = {};

  /// Rural tiles ringing each village — deterministic countryside
  /// (farms, forests, marshes, highlands, wastes) generated from cell
  /// coordinates, cached by 'gx,gy'.
  final Map<String, _Wild> _wildCache = {};
  List<_Wild> _wild = [];

  /// Hub world-map terrain ('gx,gy' → terrain id). Empty when the node
  /// has no world endpoint — wild tiles then fall back to the local
  /// hash biomes.
  Map<String, String> _terrain = {};

  /// Harvest-eligible resource nodes ('gx,gy' → node record) from
  /// /village/nodes — woodlots and quarries get wild cells and
  /// dressing even beyond the village ring.
  Map<String, Map<String, dynamic>> _nodes = {};

  // Camera state (absolute atlas coordinates).
  double _x = 0, _z = 10, _yaw = 0, _pitch = 0;

  // Camera basis (rebuilt each frame; world→view rotation).
  double _fx = 0, _fy = 0, _fz = -1;
  double _rx = 1, _rz = 0;
  double _ux = 0, _uy = 1, _uz = 0;
  final Set<String> _keys = {};
  bool _dragging = false;
  bool _moving = false;
  double _bob = 0;
  double _dragX = 0, _dragY = 0;

  /// Direction toward the sun in world space (east-south, fairly high).
  /// Baked into face colors at build time via [_lit] — light stays
  /// fixed to the world, not the camera.
  static const double _sunX = 0.52, _sunY = 0.47, _sunZ = 0.71;

  /// Atmospheric-perspective color distant geometry fades toward —
  /// set per frame from the active tile's sky palette.
  int _hazeRgb = 0xBFD8E8;
  int _sunWarmRgb = 0xFFDCA8;
  int _sunCoolRgb = 0x9CC0E8;
  int _sunGlowRgb = 0xFFECAA;

  // Presence — dead-reckoning tracks. Each poll records position +
  // smoothed velocity so remote avatars glide between polls instead of
  // teleporting every 5s.
  final Map<String, _AvatarTrack> _avatarTracks = {};
  String? _myKey;

  // Ambient villager NPCs on deterministic waypoint loops. Position is a
  // pure function of wall-clock time, so every browser window renders the
  // same villagers in the same places. Their routes are audited on mount —
  // any leg that clips geometry is reported as a world gap.
  // Jobbed villagers (miller, smith, teacher, shopkeeper…) appear as
  // workers stationed at their civic buildings — see [_workers].
  final List<_Npc> _npcs = [
    _Npc('Elder Oak', 0.7, const [(-1, -7.9), (1, -7.9), (1, -8.4), (-1, -8.4)]),
    // Explorers sweep their half of the tile systematically — June
    // spirals outward ring by ring (pathfinder frontier), Kit
    // lawnmowers row by row (survey sweep). Loops are generated from
    // the walkable patrol grid in [_ensureNpcPaths], so unreachable
    // space and pathing breaks surface as world-gap reports
    // attributed to them.
    _Npc('Pathfinder June', 1.0, const [],
        waitScale: 0.02,
        explorer: true, explorerWest: true, explorerSpiral: true),
    _Npc('Surveyor Kit', 0.8, const [],
        waitScale: 0.02,
        explorer: true, explorerWest: false),
  ];

  // Cross-tile wanderers — peddlers who walk village-to-village along
  // world-space A* routes through countryside and neighboring
  // settlements. Routes rebuild when the atlas or village sizes change.
  final List<_Wanderer> _wanderers = [
    _Wanderer('Peddler Fern', 1.0, 0.0),
    _Wanderer('Tinker Joss', 0.9, 400.0),
  ];

  /// Worker NPCs — one per civic building on the home tile, each
  /// patrolling a small loop at their workplace doorstep. Rebuilt with
  /// the wanderer routes whenever the atlas/member signature changes.
  final List<_Wanderer> _workers = [];

  // Ground-foraging birds — hop between seed points on the grass,
  // pause to peck, then flutter on. Deterministic like the NPCs.
  final List<_Npc> _forageBirds = [
    _Npc('bird', 1.4, const [(-12, 10), (-8, 10), (-8, 13), (-12, 13)],
        waitScale: 2.2, phaseOffset: 5.0),
    _Npc('bird', 1.2, const [(10, -12), (14, -12), (14, -9), (10, -9)],
        waitScale: 2.6, phaseOffset: 17.0),
    _Npc('bird', 1.5, const [(-14, -11), (-11, -11), (-11, -8), (-14, -8)],
        waitScale: 2.0, phaseOffset: 29.0),
  ];

  // Squirrels — deterministic behavior scripts: scamper, freeze and
  // look around, change direction, run up a tree, sit on a branch,
  // leap to a roof, run the ridge, inspect a hole/gap (reported to the
  // hub), then hop down and hide a nut. Pure functions of elapsed
  // time, so every client sees identical motion.
  final List<_Squirrel> _squirrels = [
    _Squirrel(
        idx: 0, period: 64, phase: 0.0,
        ground: const [(-15.2, -4.8), (-12.8, -4.8), (-12.8, -7.2), (-15.2, -7.2)],
        treeX: -14, treeZ: -6,
        branch: const (-13.2, 2.3, -5.2),
        roofA: const (-11.4, 3.0, 0.4), roofB: const (-8.6, 3.0, 1.6),
        spot: const (-10.0, 1.0), spotY: 3.0, spotLabel: 'The Commons',
        descend: const (-13.0, -5.0)),
    _Squirrel(
        idx: 1, period: 71, phase: 0.37,
        ground: const [(3.8, -15.2), (6.2, -15.2), (6.2, -12.8), (3.8, -12.8)],
        treeX: 5, treeZ: -14,
        branch: const (4.2, 2.3, -13.2),
        roofA: const (-2.3, 3.4, -12.6), roofB: const (2.3, 3.4, -9.4),
        spot: const (0.0, -11.0), spotY: 3.4, spotLabel: 'The Hall',
        descend: const (4.0, -13.0)),
    _Squirrel(
        idx: 2, period: 58, phase: 0.61,
        ground: const [(-5.2, -13.2), (-2.8, -13.2), (-2.8, -10.8), (-5.2, -10.8)],
        treeX: -4, treeZ: -14,
        branch: const (-3.2, 2.3, -13.2),
        roofA: const (-7.4, 2.5, -10.4), roofB: const (-4.6, 2.5, -9.6),
        spot: const (-6.0, -10.0), spotY: 2.5, spotLabel: 'the Bulletin Board',
        descend: const (-4.5, -12.0)),
  ];

  // World-gap reports — mount audit plus live NPC checks, deduplicated.
  // New reports are batched to `POST /village/gaps` so the node can store
  // them locally and forward to Trellis-Control for collation.
  late HTMLDivElement _gaps;
  late HTMLCanvasElement _knownMap;
  Timer? _knownTimer;
  final Set<String> _gapSet = {};
  final Set<String> _unreported = {};
  final Map<String, int> _finderCounts = {};
  // Squirrel roof-gap triage: reports per spot label plus the last
  // severity already sent, so repeat findings escalate instead of
  // spamming identical reports.
  final Map<String, int> _squirrelFindings = {};
  final Map<String, String> _squirrelSeverity = {};
  Timer? _gapTimer;
  Timer? _gapFlushTimer;

  // DOM + loop.
  late HTMLCanvasElement _canvas;
  late HTMLDivElement _hint;
  CanvasRenderingContext2D? _ctx;
  /// Render loop — requestAnimationFrame for vsync-paced frames. The
  /// old 33ms Timer drifted under browser throttling and juddered.
  int? _rafId;
  bool _disposed = false;
  Timer? _presenceTimer;
  bool _startSpacePending = false;
  double _lastT = 0;

  // Wander mode — avatar auto-walks a plaza loop while the visitor
  // watches through its eyes. Synced with the dashboard behaviour pref.
  bool _wander = false;
  int _wanderIdx = 0;
  double _wanderWait = 0;
  bool _sleepwalk = false;
  late HTMLButtonElement _wanderBtn;
  late HTMLButtonElement _avatarBtn;
  late HTMLButtonElement _joinBtn;
  late HTMLButtonElement _journalBtn;
  late HTMLButtonElement _satchelBtn;
  late HTMLButtonElement _pagesBtn;
  late HTMLDivElement _controls;
  late HTMLDivElement _compassNeedle;
  double _lastCompassDeg = -999;
  late HTMLDivElement _avatarPanel;

  // RPG HUD — bottom-left vitals bars + satchel (character sheet).
  late HTMLDivElement _status;
  late HTMLDivElement _statusName;
  final Map<String, HTMLDivElement> _statusFills = {};
  late HTMLDivElement _satchelPanel;
  late HTMLDivElement _pagesPanel;
  bool _satchelOpen = false;
  String _myRole = 'Stranger';

  String get _qs => villageSlug == null || villageSlug!.isEmpty
      ? ''
      : '?village=${Uri.encodeQueryComponent(villageSlug!)}';

  /// Mount into [host] and start the render/presence loops.
  void mount(HTMLDivElement host) {
    if (spawnX != null) _x = spawnX!;
    if (spawnZ != null) _z = spawnZ!;
    // Resume where the avatar left off (building interiors remount the
    // scene — without this, stepping outside teleports to spawn). An
    // explicit ?at=/spawn override always wins.
    var resumed = false;
    if (spawnX == null && spawnZ == null) {
      final saved = VillagePrefs.load()[_posKey];
      if (saved is Map) {
        final sx = (saved['x'] as num?)?.toDouble();
        final sz = (saved['z'] as num?)?.toDouble();
        if (sx != null &&
            sz != null &&
            sx.isFinite &&
            sz.isFinite) {
          _x = sx;
          _z = sz;
          _yaw = (saved['yaw'] as num?)?.toDouble() ?? _yaw;
          _pitch = (saved['pitch'] as num?)?.toDouble() ?? _pitch;
          resumed = true;
        }
      }
    }
    // The start space (e.g. tavern on the public face) is a first-visit
    // beat: once the avatar has a saved position — including the door
    // spot written when an interior closes — remounts must not drag
    // them back inside.
    _startSpacePending = startSpace != null &&
        spawnX == null &&
        spawnZ == null &&
        !resumed;
    host.classList.add('village-fp');
    host.tabIndex = 0;

    _canvas = document.createElement('canvas') as HTMLCanvasElement
      ..className = 'village-fp-canvas';
    _hint = document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-hint'
      ..textContent = 'Drag to look · WASD to walk · arrows turn · E enters';
    _gaps = document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-gaps'
      ..setAttribute('hidden', '');
    _knownMap = document.createElement('canvas') as HTMLCanvasElement
      ..className = 'village-fp-known'
      ..width = 210
      ..height = 104
      ..title = 'Known lands — click for the full map';
    _knownMap.onClick.listen((_) => _toggleAtlas());
    host.appendChild(_canvas);
    host.appendChild(_hint);
    host.appendChild(_gaps);
    host.appendChild(_knownMap);
    final behaviour =
        (VillagePrefs.load()['behaviour'] as Map?)?.cast<String, dynamic>();
    _wander = behaviour?['wander'] == true;
    _sleepwalk = behaviour?['sleepwalk'] == true;
    _controls = document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-controls';
    _wanderBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'village-wander-btn'
      ..type = 'button';
    _wanderBtn.onClick.listen((_) => _toggleWander());
    _controls.appendChild(_wanderBtn);
    _avatarBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'village-wander-btn village-avatar-btn'
      ..type = 'button'
      ..textContent = 'Avatar';
    _avatarBtn.onClick.listen((_) => _toggleAvatarPanel());
    _controls.appendChild(_avatarBtn);
    _journalBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'village-wander-btn village-journal-btn'
      ..type = 'button'
      ..textContent = 'Journal';
    _journalBtn.onClick.listen((_) => _toggleJournal());
    _controls.appendChild(_journalBtn);
    _joinBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'village-wander-btn village-join-btn'
      ..type = 'button'
      ..textContent = 'Join';
    _joinBtn.setAttribute('hidden', '');
    _joinBtn.onClick.listen((_) => _onJoinTap());
    _controls.appendChild(_joinBtn);
    _satchelBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'village-wander-btn village-satchel-btn'
      ..type = 'button'
      ..textContent = 'Satchel';
    _satchelBtn.onClick.listen((_) => _toggleSatchel());
    _controls.appendChild(_satchelBtn);
    _pagesBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'village-wander-btn village-pages-btn'
      ..type = 'button'
      ..textContent = 'Pages';
    _pagesBtn.onClick.listen((_) => _togglePages());
    _controls.appendChild(_pagesBtn);
    host.appendChild(_controls);
    _status = document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-status';
    _statusName = document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-status-name';
    _status.appendChild(_statusName);
    for (final (icon, key, label) in [
      ('🍖', 'food', 'Food'),
      ('💧', 'water', 'Water'),
      ('🪙', 'coin', 'Coin'),
      ('😊', 'morale', 'Morale'),
    ]) {
      final bar = document.createElement('div') as HTMLDivElement
        ..className = 'village-fp-status-row';
      bar.appendChild(document.createElement('span') as HTMLSpanElement
        ..className = 'village-fp-status-icon'
        ..textContent = icon);
      final track = document.createElement('div') as HTMLDivElement
        ..className = 'village-fp-status-track';
      final fill = document.createElement('div') as HTMLDivElement
        ..className = 'village-fp-status-fill';
      _statusFills[key] = fill;
      track.appendChild(fill);
      bar.appendChild(track);
      bar.appendChild(document.createElement('span') as HTMLSpanElement
        ..className = 'village-fp-status-label'
        ..textContent = label);
      _status.appendChild(bar);
    }
    host.appendChild(_status);
    final compass = document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-compass';
    _compassNeedle = document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-compass-needle'
      ..textContent = '▲';
    compass.appendChild(_compassNeedle);
    compass.appendChild(document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-compass-n'
      ..textContent = 'N');
    host.appendChild(compass);
    _avatarPanel = document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-avatar';
    _buildAvatarPanel();
    host.appendChild(_avatarPanel);
    _satchelPanel = document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-avatar village-fp-satchel';
    host.appendChild(_satchelPanel);
    _pagesPanel = document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-avatar village-fp-pages';
    host.appendChild(_pagesPanel);
    _renderSatchel();
    _updateStatus();
    _syncWanderUi();
    unawaited(_checkMembership());
    _auditWorld();
    _gapTimer = Timer.periodic(const Duration(milliseconds: 400), (_) {
      if (!document.hidden) _npcGapTick();
    });
    _gapFlushTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!document.hidden) unawaited(_flushGaps());
    });
    _knownTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!document.hidden) _drawKnownHud();
    });
    final rawCtx = _canvas.getContext('2d');
    _ctx = rawCtx is CanvasRenderingContext2D ? rawCtx : null;

    unawaited(_loadAtlas(host));
    _bindInput(host);
    _presenceTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!document.hidden) unawaited(_presenceTick());
    });
    _startFrameLoop();
    unawaited(_presenceTick());
    onWidgetRemoved(host, dispose);
  }

  String get _posKey => 'pos.${villageSlug ?? 'home'}';

  // Last persisted pose — presence ticks call _savePos every 5s, so
  // skip the localStorage write when nothing meaningful moved (and at
  // most once a minute as a heartbeat).
  double _savedX = double.nan;
  double _savedZ = double.nan;
  double _savedYaw = double.nan;
  double _savedPitch = double.nan;
  int _lastPosSaveMs = 0;

  /// Persist camera position per village — restored on the next mount
  /// (interior exit, widget reload, page revisit).
  void _savePos() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final moved = _savedX.isNaN ||
        (_x - _savedX).abs() > 0.02 ||
        (_z - _savedZ).abs() > 0.02 ||
        (_yaw - _savedYaw).abs() > 0.02 ||
        (_pitch - _savedPitch).abs() > 0.02;
    if (!moved && now - _lastPosSaveMs < 60000) return;
    try {
      final prefs = VillagePrefs.load();
      prefs[_posKey] = {
        'x': _x,
        'z': _z,
        'yaw': _yaw,
        'pitch': _pitch,
      };
      VillagePrefs.save(prefs);
      _savedX = _x;
      _savedZ = _z;
      _savedYaw = _yaw;
      _savedPitch = _pitch;
      _lastPosSaveMs = now;
    } catch (_) {}
  }

  void _startFrameLoop() {
    void tick(num _) {
      if (_disposed) return;
      _frame();
      _rafId = window.requestAnimationFrame(tick.toJS);
    }

    _rafId = window.requestAnimationFrame(tick.toJS);
  }

  void dispose() {
    _disposed = true;
    _closeAtlas();
    if (_rafId != null) window.cancelAnimationFrame(_rafId!);
    _savePos();
    _presenceTimer?.cancel();
    _gapTimer?.cancel();
    _gapFlushTimer?.cancel();
    _knownTimer?.cancel();
    _flushGaps();
  }

  // ------------------------------------------------------------------
  // Input
  // ------------------------------------------------------------------

  void _bindInput(HTMLDivElement host) {
    host.addEventListener(
        'keydown',
        ((KeyboardEvent e) {
          final k = e.key.toLowerCase();
          _keys.add(k);
          if (k == 'e') _enterNearest();
          if (k == 'v') _toggleWander();
          if (k == 'escape' && _atlasOpen) _closeAtlas();
        }).toJS);
    host.addEventListener(
        'keyup', ((KeyboardEvent e) => _keys.remove(e.key.toLowerCase())).toJS);
    _canvas.addEventListener(
        'mousedown',
        ((MouseEvent e) {
          _dragging = true;
          _dragX = e.clientX.toDouble();
          _dragY = e.clientY.toDouble();
        }).toJS);
    document.addEventListener('mousemove', ((MouseEvent e) {
      if (!_dragging) return;
      _yaw += (e.clientX.toDouble() - _dragX) * 0.01;
      _pitch =
          (_pitch + (e.clientY.toDouble() - _dragY) * 0.01).clamp(-1.2, 1.2);
      _dragX = e.clientX.toDouble();
      _dragY = e.clientY.toDouble();
    }).toJS);
    document.addEventListener(
        'mouseup', ((MouseEvent e) => _dragging = false).toJS);
  }

  /// What the player can enter near [x]/[z]: core template buildings
  /// (panel spaces) plus per-tile civic buildings and domiciles
  /// (first-person interiors). Returns (spaceId, label, interior spec).
  (String, String, Map<String, dynamic>?)? _nearestEnterable() {
    final t = _tileAt(_x, _z);
    if (t == null) return null;
    final lx = _x - t.ox, lz = _z - t.oz;
    String? bestId;
    var bestLabel = '';
    String? bestLot;
    Map<String, dynamic>? bestSpec;
    var bestD = 6.0;
    void consider(String id, String label, Map<String, dynamic>? spec) {
      final b = _boxById(id, t) ??
          _grownById(id, t);
      if (b == null) return;
      final d = math.sqrt(math.pow(b.x - lx, 2) + math.pow(b.z - lz, 2));
      if (d < bestD) {
        bestD = d;
        bestId = id;
        bestLabel = label;
        bestLot = b.lot;
        bestSpec = spec;
      }
    }

    for (final b in _boxes) {
      if (!_enterable.contains(b.id) || _coreHidden(t, b.id)) continue;
      consider(b.id, b.label,
          b.id == 'bulletin_board' ? null : _coreSpec(b.id, b.label));
    }
    for (final b in [
      ..._civicFor(t),
      ..._domicilesFor(t),
      ..._npcCottagesFor(t, [..._civicFor(t), ..._domicilesFor(t)]),
      ..._pendingCottageSites(t, const []),
    ]) {
      if (!_grownDone(t, b)) continue;
      final spec = _grownSpec(b.id, t);
      if (spec == null) continue;
      consider(b.id, b.label, spec);
    }
    return bestId == null
        ? null
        : (
            bestId as String,
            bestLot == null ? bestLabel : '$bestLabel · lot $bestLot',
            bestSpec == null
                ? null
                : <String, dynamic>{
                    ...bestSpec!,
                    if (bestLot != null) 'lot': bestLot,
                  });
  }

  _Box? _boxById(String id, _Tile t) {
    for (final b in _boxes) {
      if (b.id == id) return b;
    }
    return null;
  }

  _Box? _grownById(String id, _Tile t) {
    for (final b in [
      ..._civicFor(t),
      ..._domicilesFor(t),
      ..._npcCottagesFor(t, [..._civicFor(t), ..._domicilesFor(t)]),
      ..._pendingCottageSites(t, const []),
    ]) {
      if (b.id == id) return b;
    }
    return null;
  }

  /// Interior spec for a core template building (hall/commons/guild).
  static Map<String, dynamic> _coreSpec(String id, String label) =>
      {'kind': 'generic', 'title': label, 'worker': null};

  /// Whether a grown building stands finished. Domiciles, the tavern,
  /// and peer-village buildings are always done; the home village's
  /// other civic buildings wait on the server's construction clock.
  /// Until the first vitals poll lands we render them finished so
  /// buildings don't flicker into sites on load.
  bool _grownDone(_Tile t, _Box b) {
    if (!t.self || b.id.startsWith('domicile') || b.id == 'tavern') {
      return true;
    }
    if (!_constructionLoaded) return true;
    return (_constructionProgress[b.id] ?? 1.0) >= 1.0;
  }

  /// Construction stage bucket (0–3) for cache signatures — the face
  /// cache only rebuilds when a building crosses a stage boundary.
  static int _stageOf(double p) =>
      p >= 1.0 ? 3 : p >= 0.75 ? 2 : p >= 0.4 ? 1 : 0;

  /// Bit signature of construction state — folded into the wanderer
  /// route signature so workers appear/disappear as sites finish.
  int get _constructionBits {
    if (!_constructionLoaded) return 0;
    final ids = _constructionProgress.keys.toList()..sort();
    var bits = 0;
    for (final id in ids) {
      bits = bits * 4 + _stageOf(_constructionProgress[id] ?? 0);
    }
    return bits;
  }

  /// Vitals → world coupling. Empty vitals (anonymous / unreachable
  /// node) mean a healthy village: full pace, nobody benched.

  /// Fraction of ambient wanderers kept home by hunger/thirst —
  /// 0 when food and water are both ≥ 40, rising to 1 as either
  /// need hits 0.
  double get _needStress {
    if (_vitals.isEmpty) return 0;
    var s = 0.0;
    for (final k in ['food', 'water']) {
      final v = (_vitals[k] as num?)?.toDouble() ?? 60;
      if (v < 40) s = math.max(s, (40 - v) / 40);
    }
    return s.clamp(0.0, 1.0);
  }

  /// Want shows on the land: 0 for a thriving or unknown village,
  /// rising to 1 as any survival vital (food/water/shelter) drops
  /// below 30. Self tiles read the live vitals poll; peer tiles read
  /// the sanitized vitals riding their atlas entry.
  double _tileStress(_Tile t) {
    final v = t.self ? _vitals : t.vitals;
    if (v == null || v.isEmpty) return 0;
    var s = 0.0;
    for (final k in ['food', 'water', 'shelter']) {
      final val = (v[k] as num?)?.toDouble() ?? 60;
      if (val < 30) s = math.max(s, (30 - val) / 30);
    }
    return s.clamp(0.0, 1.0);
  }

  /// Morale pace multiplier for every roamer — 1.0 at morale ≥ 60,
  /// easing down to 0.55 at 0. Workers and traders slow too: a
  /// miserable village works sluggishly.
  double get _moralePace {
    if (_vitals.isEmpty) return 1.0;
    final m = ((_vitals['morale'] as num?)?.toDouble() ?? 55)
        .clamp(0.0, 100.0);
    return (0.55 + 0.45 * (m / 60).clamp(0.0, 1.0)).clamp(0.55, 1.0);
  }

  /// Coarse morale bucket for the wanderer route signature — routes
  /// rebuild only when the pace bucket changes, not every tick.
  int get _paceBucket => (_moralePace * 20).floor();

  /// Tent-camp size from the vitals poll — NPCs beyond cottage
  /// capacity canvas-shelter on the verge. Before the first poll
  /// lands the founding roster is fully housed, so no tents.
  int get _tentCount {
    final n = (_vitals['tents'] as num?)?.toInt();
    if (n != null) return n.clamp(0, 12);
    final npcs = (_vitals['npcs'] as num?)?.toInt();
    return npcs == null ? 0 : npcs.clamp(0, 12);
  }

  /// Finished NPC cottages reported by vitals — the founding roster's
  /// homes plus worker-raised cottages. Pending sites ride the
  /// construction map instead.
  int get _cottageCount =>
      ((_vitals['cottages'] as num?)?.toInt() ?? 6).clamp(0, 40);

  /// Tent-camp positions for a village tile — a seeded cluster on the
  /// south-east verge in loose rows, like a real canvas town. Cached
  /// per tile via the face-cache signature (count changes rebuild).
  List<(double, double)> _tentSpots(_Tile t) {
    final rnd = math.Random(wildHash(t.gx, t.gy, 77));
    final cx = 13.0 + rnd.nextDouble() * 5 - 2.5;
    final cz = 13.0 + rnd.nextDouble() * 5 - 2.5;
    final out = <(double, double)>[];
    for (var r = 0; r < 3; r++) {
      for (var c = 0; c < 4; c++) {
        out.add((
          cx + (c - 1.5) * 2.6 + (rnd.nextDouble() - 0.5),
          cz + (r - 1) * 2.4 + (rnd.nextDouble() - 0.5),
        ));
      }
    }
    return out;
  }

  /// Cache-key fragment for construction state (self tile only).
  String get _constructionSig {
    if (!_constructionLoaded) return '';
    final ids = _constructionProgress.keys.toList()..sort();
    return ids
        .map((id) =>
            '$id:${_stageOf(_constructionProgress[id] ?? 0)}')
        .join(',');
  }

  /// Interior spec for a grown civic building or domicile.
  Map<String, dynamic>? _grownSpec(String id, _Tile t) {
    if (id.startsWith('domicile') ||
        id.startsWith('npc_home') ||
        id.replaceAll(RegExp(r'-\d+$'), '') == 'cottage') {
      return {'kind': 'cottage', 'title': 'Cottage', 'worker': 'Resident'};
    }
    if (id == 'watchtower') return null; // ladder tower — no interior
    final tier = _civicTiers.where((e) => e.$2 == id).firstOrNull;
    if (tier == null) return null;
    return {
      'kind': id,
      'title': tier.$3,
      'worker': tier.$10,
    };
  }

  /// Nearest uninspected ground object within arm's reach of the
  /// avatar — explorer-seeded objects plus the ambient loose set.
  /// Returns (object, distance); null when nothing is close enough.
  (_GroundObject, double)? _nearestInspectable() {
    _GroundObject? best;
    var bestD = 2.0;
    void consider(_GroundObject o) {
      if (o.inspected) return;
      final dx = o.x + _offX - _x, dz = o.z + _offZ - _z;
      final d = math.sqrt(dx * dx + dz * dz);
      if (d < bestD) {
        bestD = d;
        best = o;
      }
    }

    for (final o in _looseObjects) {
      consider(o);
    }
    for (final n in _npcs) {
      for (final o in n.objects) {
        consider(o);
      }
    }
    return best == null ? null : (best as _GroundObject, bestD);
  }

  void _enterNearest() {
    final spot = _nearestInspectable();
    final hit = _nearestEnterable();
    // Picking over a find beats entering a doorway when the avatar
    // is practically on top of it; a building still wins at range.
    if (spot != null && (hit == null ? spot.$2 < 2.0 : spot.$2 < 1.8)) {
      spot.$1.inspected = true;
      final name = VillagePrefs.load()['name']?.toString() ?? '';
      _noteFind('${name.isEmpty ? 'You' : name} found ${spot.$1.label}');
      return;
    }
    if (hit == null) return;
    _standAtDoor(hit.$1);
    // Final presence while stepping inside — remote avatars see
    // "in the cottage at lot …" instead of the avatar vanishing.
    final spec = hit.$3;
    unawaited(api.post('/village/presence$_qs', body: {
      'x': _x,
      'z': _z,
      'ry': _yaw,
      'name': VillagePrefs.avatarName(theme.id),
      'theme': theme.id,
      'guest_id': VillagePrefs.guestId(),
      'space': hit.$1,
      if (spec?['lot'] != null) 'lot': spec!['lot'],
    }));
    onOpenSpace(hit.$1, spec);
  }

  /// Fetch the village atlas and adopt self/peer tile positions.
  Future<void> _loadAtlas(HTMLDivElement host) async {
    try {
      final data = await api.getJson('/village/atlas');
      final list = data['villages'] as List? ?? const [];
      final tiles = <_Tile>[];
      for (final v in list) {
        if (v is! Map) continue;
        final m = v.cast<String, dynamic>();
        final geo = (m['geo'] as Map?)?.cast<String, dynamic>() ?? {};
        tiles.add(_Tile(
          (geo['x'] as num?)?.toInt() ?? 0,
          (geo['y'] as num?)?.toInt() ?? 0,
          m['name']?.toString() ?? 'Village',
          m['self'] == true,
          slug: m['slug']?.toString(),
          theme: m['theme']?.toString() ?? 'meadow',
          members: (m['member_count'] as num?)?.toInt() ?? 0,
          guilds: (m['guild_count'] as num?)?.toInt() ?? 0,
          market: (m['market'] as num?)?.toInt() ?? 0,
          vitals: m['vitals'] is Map
              ? (m['vitals'] as Map).cast<String, dynamic>()
              : null,
        ));
      }
      if (tiles.isEmpty || !host.isConnected) return;
      _tiles
        ..clear()
        ..addAll(tiles);
      final self = _tiles.firstWhere((t) => t.self,
          orElse: () => _tiles.first);
      _offX = self.ox;
      _offZ = self.oz;
      _tileFaces.clear();
      _wildCache.clear();
      _terrain = {};
      try {
        final wd = await api.getJson('/village/world');
        final cells = wd['cells'];
        if (cells is Map) {
          _terrain = {
            for (final e in cells.entries)
              '${e.key}': e.value?.toString() ?? '',
          };
        }
      } catch (_) {}
      _nodes = {};
      try {
        final nd = await api.getJson('/village/nodes');
        _villageSlug = nd['village']?.toString();
        for (final n in (nd['nodes'] as List? ?? const [])) {
          if (n is! Map || n['eligible'] != true) continue;
          final nx = (n['x'] as num?)?.toInt(),
              ny = (n['y'] as num?)?.toInt();
          if (nx == null || ny == null) continue;
          _nodes['$nx,$ny'] = n.cast<String, dynamic>();
        }
      } catch (_) {}
      _wild = _buildWildTiles();
      _wanderRouteCache = null;
      if (spawnX == null && spawnZ == null) {
        _x = _offX;
        _z = _offZ + 10;
      }
      _ensureSpawnClear();
    } catch (_) {}
  }

  /// Core-template box ids hidden for [t]: the Hall needs a second
  /// resident to justify itself, the Guild Hall needs a guild.
  static bool _coreHidden(_Tile t, String id) =>
      ((id == 'hall' || id == 'chimney' || id == 'chimney_cap') &&
          t.members < 2) ||
      (id == 'guild_hall' && t.guilds <= 0);

  /// Local-layout faces (walls, roofs, details, trees, well roof) for
  /// [th]'s palette and [tile]'s gating state, built once per variant.
  List<_Face> _ensureTemplate(VillageTheme th, _Tile tile) {
    final key = '${th.id}:${tile.members >= 2 ? 1 : 0}:${tile.guilds > 0 ? 1 : 0}';
    final cached = _templates[key];
    if (cached != null) return cached;
    final faces = <_Face>[];
    final details = <_Face>[];
    for (final b in _boxes) {
      if (_coreHidden(tile, b.id)) continue;
      _boxFaces(b, faces, details, th);
    }
    for (var i = 0; i < _trees.length; i++) {
      final t = _trees[i];
      final leaf = th.foliage.isEmpty
          ? (_kindLeaf[t.$3] ?? 0x2E7D32)
          : th.foliage[i % th.foliage.length];
      _treeFaces(t.$3, t.$1, t.$2, leaf, faces);
      if (t.$3 != 'fern' && t.$3 != 'spiral') {
        _branchFaces(t.$1, t.$2, faces);
      }
    }
    _coneFaces(0, -2, 1.15, 2.0, 1.25, 0xA0522D, faces, sides: 4);
    faces.addAll(details);
    return _templates[key] = faces;
  }

  /// Template faces translated into [tile]'s world position (cached).
  List<_Face> _facesFor(_Tile tile) {
    return _tileFaces.putIfAbsent(
        '${tile.gx},${tile.gy}:${tile.members}:${tile.guilds}'
        '${tile.self ? ':${_constructionSig}:t$_tentCount:c$_cottageCount' : ''}', () {
      final out = <_Face>[];
      for (final f in _ensureTemplate(tile.style, tile)) {
        out.add(_Face(
          f.verts
              .map((v) => [v[0] + tile.ox, v[1], v[2] + tile.oz])
              .toList(),
          f.color,
          tex: f.tex,
          alpha: f.alpha,
        ));
      }
      // Grown domiciles + civic buildings + NPC cottages —
      // per-village, per-member-count.
      final local = <_Face>[];
      final det = <_Face>[];
      final doms = _domicilesFor(tile);
      final civics = _civicFor(tile);
      final npcHomes = _npcCottagesFor(tile, [...doms, ...civics]);
      final pendingHomes =
          _pendingCottageSites(tile, [...doms, ...civics, ...npcHomes]);
      for (final b in [...doms, ...civics, ...npcHomes, ...pendingHomes]) {
        if (!_grownDone(tile, b)) {
          _siteFaces(b, local, det, tile.style,
              tile.self ? (_constructionProgress[b.id] ?? 0.0) : 0.0);
          continue;
        }
        _boxFaces(b, local, det, tile.style);
        for (final p in _civicProps(b)) {
          _boxFaces(p, local, det, tile.style);
        }
        // House-level lot: a packed-earth pad under each finished
        // building marks its plot within the village's sub-cells.
        _quadFace(local, b.x, b.z, b.w + 1.7, b.d + 1.7, 0x9A7B58,
            y: 0.045);
      }
      // Tent camp — resident NPCs canvas-shelter on the verge while
      // cottages are built; size tracks the vitals-reported npcs.
      if (tile.self) {
        const canvas = [0xC8B08A, 0xBFA87E, 0xD2B894, 0xB7A074];
        final spots = _tentSpots(tile);
        for (var i = 0; i < _tentCount && i < spots.length; i++) {
          final (tx, tz) = spots[i];
          _coneFaces(tx, tz, 0, 1.3 + (i % 3) * 0.15, 1.0,
              canvas[i % canvas.length], local, sides: 3);
        }
      }
      local.addAll(det);
      for (final f in local) {
        out.add(_Face(
          f.verts
              .map((v) => [v[0] + tile.ox, v[1], v[2] + tile.oz])
              .toList(),
          f.color,
          tex: f.tex,
          alpha: f.alpha,
        ));
      }
      return out;
    });
  }

  // ------------------------------------------------------------------
  // Rural surround: deterministic wild tiles ringing each village.
  // ------------------------------------------------------------------

  /// Ring of up to 8 countryside cells per village tile, deduped where
  /// villages share a neighbor. Biome comes from [wildBiomeAt] so every
  /// client generates identical terrain.
  List<_Wild> _buildWildTiles() {
    final occupied = {for (final t in _tiles) '${t.gx},${t.gy}'};
    final out = <_Wild>[];
    final seen = <String>{};
    for (final t in _tiles) {
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          if (dx == 0 && dy == 0) continue;
          final gx = t.gx + dx, gy = t.gy + dy;
          final key = '$gx,$gy';
          if (occupied.contains(key) || !seen.add(key)) continue;
          // Hub terrain wins; local hash biomes are the offline fallback.
          final terr = _terrain[key];
          final bio = terr != null
              ? (terrainToBiome(terr) ?? wildBiomeAt(gx, gy, occupied))
              : wildBiomeAt(gx, gy, occupied);
          if (bio == null) continue;
          out.add(_wildCache.putIfAbsent(key, () => _buildWild(gx, gy, bio)));
        }
      }
    }
    // Resource nodes the village can work get real terrain cells even
    // beyond the village ring — the quarry/woodlot is somewhere you
    // can actually walk to.
    for (final key in _nodes.keys) {
      if (occupied.contains(key) || !seen.add(key)) continue;
      final parts = key.split(',');
      final gx = int.tryParse(parts[0]) ?? 0;
      final gy = int.tryParse(parts[1]) ?? 0;
      final terr = _terrain[key];
      final bio = terr != null
          ? (terrainToBiome(terr) ?? wildBiomeAt(gx, gy, occupied))
          : wildBiomeAt(gx, gy, occupied);
      if (bio == null) continue;
      out.add(_wildCache.putIfAbsent(key, () => _buildWild(gx, gy, bio)));
    }
    return out;
  }

  _Wild _buildWild(int gx, int gy, String biome) {
    final w = _Wild(gx, gy, biome);
    final rnd = math.Random(wildHash(gx, gy, 7));
    final cx = w.ox, cz = w.oz;

    // Dirt tracks: from every village-adjacent edge to a wandering
    // center point, plus one onward lane to a random outer edge —
    // lanes that make sense between settlements. Tracks wind: each
    // leg is subdivided with seeded perpendicular jitter (endpoints
    // stay exact so lanes still connect the villages).
    final occupied = {for (final t in _tiles) '${t.gx},${t.gy}'};
    final center = (cx + (rnd.nextDouble() - 0.5) * 7,
        cz + (rnd.nextDouble() - 0.5) * 7);
    void track(double x1, double z1, double x2, double z2) {
      final dx = x2 - x1, dz = z2 - z1;
      final l = math.sqrt(dx * dx + dz * dz);
      if (l < 1) {
        w.paths.add((x1, z1, x2, z2));
        return;
      }
      final nx = -dz / l, nz = dx / l;
      var px = x1, pz = z1;
      for (var i = 1; i <= 3; i++) {
        final f = i / 3;
        final j = i == 3 ? 0.0 : (rnd.nextDouble() - 0.5) * l * 0.3;
        final mx = x1 + dx * f + nx * j, mz = z1 + dz * f + nz * j;
        w.paths.add((px, pz, mx, mz));
        px = mx;
        pz = mz;
      }
    }

    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        if (dx == 0 && dy == 0) continue;
        if (!occupied.contains('${gx + dx},${gy + dy}')) continue;
        final ex = cx + (dx != 0 ? dx * 21.0 : 0);
        final ez = cz + (dy != 0 ? dy * 21.0 : 0);
        track(ex, ez, center.$1, center.$2);
      }
    }
    // Onward lane through the tile to a random edge midpoint.
    final side = rnd.nextInt(4);
    final (ox2, oz2) = switch (side) {
      0 => (cx + 21.0, cz + (rnd.nextDouble() - 0.5) * 40),
      1 => (cx - 21.0, cz + (rnd.nextDouble() - 0.5) * 40),
      2 => (cx + (rnd.nextDouble() - 0.5) * 40, cz + 21.0),
      _ => (cx + (rnd.nextDouble() - 0.5) * 40, cz - 21.0),
    };
    track(center.$1, center.$2, ox2, oz2);

    // Water before props — scattered dressing must stay out of it.
    _wildWater(w, rnd);
    _wildProps(w, rnd);
    return w;
  }

  /// A point beside a random dirt track on [w] — used to site farms
  /// (and anything else that belongs on the lane). Returns null when
  /// the tile has no tracks.
  (double, double)? _wildPathSide(_Wild w, math.Random rnd) {
    if (w.paths.isEmpty) return null;
    final p = w.paths[rnd.nextInt(w.paths.length)];
    final dx = p.$3 - p.$1, dz = p.$4 - p.$2;
    final l = math.sqrt(dx * dx + dz * dz);
    if (l < 0.01) return null;
    final f = 0.25 + rnd.nextDouble() * 0.5;
    final side = rnd.nextBool() ? 1.0 : -1.0;
    final off = 3.6 + rnd.nextDouble() * 2.4;
    return (
      p.$1 + dx * f + (-dz / l) * off * side,
      p.$2 + dz * f + (dx / l) * off * side,
    );
  }

  /// True when [x]/[z] (world coords) sits on [w]'s dirt tracks.
  bool _onWildPath(_Wild w, double x, double z) {
    for (final p in w.paths) {
      if (_segDistToPoint(p.$1, p.$2, p.$3, p.$4, x, z) < 1.7) {
        return true;
      }
    }
    return false;
  }

  /// Sub-cell granularity: each wild atlas cell is conceptually a
  /// 3×3 grid of plots. [wildSubIndex] maps a point to its plot and
  /// [wildSubRoll] gives that plot a deterministic roll — glades stay
  /// clear, thickets stay dense, everything else jitters the tint.
  static const int _wildSubN = 3;

  /// Plot indices (0..2 per axis) containing world point [x]/[z]
  /// inside wild tile [w].
  static (int, int) _wildSubIndex(_Wild w, double x, double z) {
    final sx = (((x - w.ox + 22) / 44) * _wildSubN)
        .floor()
        .clamp(0, _wildSubN - 1);
    final sz = (((z - w.oz + 22) / 44) * _wildSubN)
        .floor()
        .clamp(0, _wildSubN - 1);
    return (sx, sz);
  }

  /// Deterministic roll for one sub-cell plot of [w].
  static int _wildSubRoll(_Wild w, int sx, int sz) =>
      wildHash(w.gx, w.gy, 700 + sx * _wildSubN + sz);

  /// Ground tint for one sub-cell plot: mostly the biome color with a
  /// small hash jitter; ~10% of plots read as pale glades, ~10% as
  /// darker thicket floor.
  static int _wildSubColor(_Wild w, int sx, int sz) {
    // River cells keep a reed-bank floor in first person — the water
    // itself is the channel quad from _wildWater. Painting the whole
    // tile water-blue made walkable banks read as a lake you could
    // stroll across (the atlas map still shows rivers as water).
    final base = w.biome == 'river' ? 0x6E8A55 : wildGroundColor(w.biome);
    final roll = _wildSubRoll(w, sx, sz);
    final r = roll % 10;
    if (r == 0) return shadeRgb(base, 1.14); // glade
    if (r == 1) return shadeRgb(base, 0.8); // thicket floor
    final j = ((roll >> 4) % 9) - 4; // ±4% luminance jitter
    return shadeRgb(base, 1 + j * 0.01);
  }

  /// Ground tint for one sub-cell plot of a village tile: the center
  /// plot reads as packed-earth plaza, the rest jitter between lit
  /// and shaded yard greens. Same deterministic roll scheme as wild
  /// plots (different salt so villages never mirror wild terrain).
  static int _tileSubColor(_Tile t, int base, int sx, int sz) {
    if (sx == 1 && sz == 1) return blendRgb(base, 0x8A6F4D, 0.42);
    final roll = wildHash(t.gx, t.gy, 900 + sx * _wildSubN + sz);
    final r = roll % 10;
    if (r == 0) return shadeRgb(base, 1.1); // bright yard
    if (r == 1) return shadeRgb(base, 0.86); // shaded yard
    final j = ((roll >> 4) % 9) - 4;
    return shadeRgb(base, 1 + j * 0.012);
  }

  /// Scatter solid props + flat ground details per biome. Positions
  /// keep clear of the dirt tracks and tile edges.
  void _wildProps(_Wild w, math.Random rnd) {
    final leaf = wildLeafColor(w.biome);
    final kinds = ['pine', 'spruce', 'maple', 'oak', 'fern', 'spiral'];

    void tree(double x, double z, String kind) {
      final shrub = kind == 'fern' || kind == 'spiral';
      w.boxes.add(_Box('', '', x, z, 0.5, 0.5, shrub ? 1.0 : 2.3,
          0x6B4A2A, detailed: false, shape: 'cylinder'));
      _treeFaces(kind, x, z, leaf, w.faces);
      if (!shrub) _branchFaces(x, z, w.faces);
    }

    void rock(double x, double z, double s) {
      w.boxes.add(_Box('', '', x, z, s, s * 0.8, s * 0.55, 0x8A8A92,
          detailed: false));
    }

    void spot(void Function(double, double) place) {
      for (var tries = 0; tries < 24; tries++) {
        final x = w.ox + (rnd.nextDouble() - 0.5) * 38;
        final z = w.oz + (rnd.nextDouble() - 0.5) * 38;
        if ((x - w.ox).abs() > 19 || (z - w.oz).abs() > 19) continue;
        if (_onWildPath(w, x, z)) continue;
        if (_wildWaterAt(w, x, z)) continue;
        // Sub-cell clustering: glade plots reject most scatter so
        // woodland/fields break into thickets and clearings instead
        // of dusting the tile uniformly.
        final (sx, sz) = _wildSubIndex(w, x, z);
        if (_wildSubRoll(w, sx, sz) % 5 == 0 && rnd.nextInt(10) < 7) {
          continue;
        }
        place(x, z);
        return;
      }
    }

    void hill(double x, double z, double r, double h, int color,
        {bool snow = false}) {
      _coneFaces(x, z, 0, h, r, color, w.faces, sides: 8);
      if (snow) {
        _coneFaces(x, z, h * 0.72, h * 1.18, r * 0.38, 0xF4F8FF, w.faces,
            sides: 8);
      }
      // Solid ground — you walk around hills/mountains, not through.
      w.obstacles.add((x, z, r * 0.85));
    }

    switch (w.biome) {
      case 'forest':
        for (var i = 0; i < 13; i++) {
          spot((x, z) => tree(x, z, kinds[rnd.nextInt(kinds.length)]));
        }
        spot((x, z) => hill(x, z, 6 + rnd.nextDouble() * 3,
            1.1 + rnd.nextDouble() * 0.8, 0x3E7C3A));
        spot((x, z) => hill(x, z, 5 + rnd.nextDouble() * 2,
            0.9 + rnd.nextDouble() * 0.6, 0x4E8F43));
      case 'farm':
        // Barn + crop fields with tilled rows. The barn sits beside a
        // dirt track where the lane allows — farms grow on the road.
        (double, double)? barnPos;
        for (var tries = 0; tries < 20 && barnPos == null; tries++) {
          final p = _wildPathSide(w, rnd);
          if (p == null) break;
          if ((p.$1 - w.ox).abs() > 16 || (p.$2 - w.oz).abs() > 16) {
            continue;
          }
          if (_wildWaterAt(w, p.$1, p.$2)) continue;
          barnPos = p;
        }
        barnPos ??= (
          w.ox + (rnd.nextDouble() - 0.5) * 10,
          w.oz + (rnd.nextDouble() - 0.5) * 10,
        );
        final bx = barnPos.$1;
        final bz = barnPos.$2;
        final barn = _Box('barn', 'Barn', bx, bz, 4.2, 3.2, 2.6, 0x9A4A3A,
            shape: 'gable', roofScale: 0.8);
        w.boxes.add(barn);
        final det = <_Face>[];
        _boxFaces(barn, w.faces, det, theme);
        w.faces.addAll(det);
        for (var f = 0; f < 3; f++) {
          final fx = w.ox - 14 + f * 9.0 + rnd.nextDouble() * 2;
          final fz = w.oz + 6 + rnd.nextDouble() * 8;
          final fw = 6.5 + rnd.nextDouble() * 2, fd = 4.0 + rnd.nextDouble();
          _quadFace(w.faces, fx, fz, fw, fd, 0x8AB84E);
          for (var r = 0; r < 4; r++) {
            _quadFace(w.faces, fx - fw / 2 + 0.5,
                fz - fd / 2 + 0.6 + r * (fd - 1.2) / 3, fw - 1.0, 0.35,
                0x7AA03E);
          }
        }
        spot((x, z) => tree(x, z, 'oak'));
        spot((x, z) => tree(x, z, 'pine'));
      case 'swamp':
        // Pools are added by _wildWater; here: dead snags + reeds.
        for (var i = 0; i < 3; i++) {
          spot((x, z) {
            w.boxes.add(_Box('', '', x, z, 0.4, 0.4, 2.6, 0x5E4632,
                detailed: false, shape: 'cylinder'));
            _branchFaces(x, z, w.faces);
          });
        }
        for (var i = 0; i < 14; i++) {
          spot((x, z) {
            w.boxes.add(_Box('', '', x, z, 0.09, 0.09, 1.1 + rnd.nextDouble(),
                0x4E7A3E, detailed: false, solid: false));
          });
        }
      case 'mountain':
        for (var i = 0; i < 7; i++) {
          spot((x, z) => rock(x, z, 0.9 + rnd.nextDouble() * 1.4));
        }
        for (var i = 0; i < 5; i++) {
          spot((x, z) => tree(x, z, 'pine'));
        }
        spot((x, z) => hill(x, z, 7 + rnd.nextDouble() * 3,
            2.2 + rnd.nextDouble() * 1.2, 0x6E7E62, snow: true));
        spot((x, z) => hill(x, z, 5 + rnd.nextDouble() * 2,
            1.6 + rnd.nextDouble(), 0x7A8B6A, snow: true));
      case 'hill':
        for (var i = 0; i < 3; i++) {
          spot((x, z) => tree(x, z, kinds[rnd.nextInt(kinds.length)]));
        }
        for (var i = 0; i < 3; i++) {
          spot((x, z) => hill(x, z, 5 + rnd.nextDouble() * 3,
              1.2 + rnd.nextDouble() * 1.0, 0x5E9A50));
        }
        spot((x, z) => rock(x, z, 0.7 + rnd.nextDouble() * 0.8));
      case 'river':
        // Stepping stones across the channel + bank reeds.
        for (var i = 0; i < 5; i++) {
          final sx = w.ox - 12 + i * 6.0;
          final sz = w.oz + (rnd.nextDouble() - 0.5) * 8;
          _quadFace(w.faces, sx, sz, 1.4, 1.0, 0x9A958A, y: 0.06);
        }
        for (var i = 0; i < 10; i++) {
          spot((x, z) {
            w.boxes.add(_Box('', '', x, z, 0.09, 0.09,
                0.9 + rnd.nextDouble() * 0.5, 0x4E7A3E,
                detailed: false, solid: false));
          });
        }
      case 'desert':
        for (var i = 0; i < 5; i++) {
          spot((x, z) {
            w.boxes.add(_Box('', '', x, z, 0.55, 0.55,
                1.6 + rnd.nextDouble() * 0.9, 0x3E8E4E, detailed: false));
            w.boxes.add(_Box('', '', x + 0.5, z, 0.4, 0.4, 0.9, 0x3E8E4E,
                detailed: false));
          });
        }
        for (var i = 0; i < 6; i++) {
          spot((x, z) => hill(x, z, 3.5 + rnd.nextDouble() * 2.5,
              0.5 + rnd.nextDouble() * 0.4, 0xE8CC8A));
        }
        spot((x, z) => rock(x, z, 0.8 + rnd.nextDouble()));
      default: // meadow
        for (var i = 0; i < 6; i++) {
          spot((x, z) => tree(x, z, kinds[rnd.nextInt(kinds.length)]));
        }
        spot((x, z) => hill(x, z, 5 + rnd.nextDouble() * 3,
            0.9 + rnd.nextDouble() * 0.7, 0x4E8F43));
    }

    // Resource-node dressing: each kind reads as a place, not scattered
    // props — fenced fields with crop rows, terraced quarry cuts, a
    // headframe over the adit, a woodlot of stumps and felled trunks.
    final node = _nodes['${w.gx},${w.gy}'];
    if (node != null) {
      switch (node['kind']) {
        case 'grain':
          _farmScene(w, rnd, hill);
        case 'fiber':
          _fiberScene(w, rnd);
        case 'stone':
          _quarryScene(w, rnd, spot, rock, hill, adit: false);
        case 'ore':
          _quarryScene(w, rnd, spot, rock, hill, adit: true);
        default: // lumber
          _woodlotScene(w, rnd, spot);
      }
    }
  }

  /// Bounded field scene centred on the tile: tilled soil, crop rows,
  /// a post-and-rail fence, a scarecrow and a haystack. Crops and fence
  /// are non-solid — you can walk the rows like a farmer.
  void _farmScene(_Wild w, math.Random rnd,
      void Function(double, double, double, double, int) hill) {
    const fx = 15.0, fz = 13.0; // field half-extents
    final cx = w.ox + (rnd.nextDouble() - 0.5) * 4;
    final cz = w.oz + (rnd.nextDouble() - 0.5) * 4;
    _quadFace(w.faces, cx, cz, fx * 2, fz * 2, 0x4E3B28, y: 0.06);
    // Crop rows running the long way — wheat gold and young green.
    for (var r = -5; r <= 5; r++) {
      w.boxes.add(_Box('', '', cx, cz + r * (fz * 2 - 4) / 10, fx * 2 - 2,
          0.9, 0.55, r.isEven ? 0xC8A83A : 0x7A9A3A,
          detailed: false, solid: false));
    }
    // Post-and-rail fence around the field edge.
    for (var x = -fx; x <= fx; x += 3.75) {
      for (final sz in [-fz, fz]) {
        w.boxes.add(_Box('', '', cx + x, cz + sz, 0.16, 0.16, 1.0,
            0x6B4A2A, detailed: false, solid: false));
      }
    }
    for (var z = -fz + 3.75; z < fz; z += 3.75) {
      for (final sx in [-fx, fx]) {
        w.boxes.add(_Box('', '', cx + sx, cz + z, 0.16, 0.16, 1.0,
            0x6B4A2A, detailed: false, solid: false));
      }
    }
    // Scarecrow in the rows + haystack by the fence.
    w.boxes.add(_Box('', '', cx - fx + 2, cz - fz + 3, 0.14, 0.14, 2.1,
        0x6B4A2A, detailed: false, solid: false));
    w.boxes.add(_Box('', '', cx - fx + 2, cz - fz + 3, 1.6, 0.12, 0.12,
        0x6B4A2A, detailed: false, solid: false, y0: 1.7));
    w.boxes.add(_Box('', '', cx - fx + 2, cz - fz + 3, 0.3, 0.3, 0.3,
        0xD8B84A, detailed: false, solid: false, y0: 2.0));
    hill(cx + fx - 2, cz + fz - 3, 1.5, 1.7, 0xD8B84A);
  }

  /// Fibre field — same tilled plot as a farm but planted with tall
  /// flax/reed rows in blue-green instead of grain.
  void _fiberScene(_Wild w, math.Random rnd) {
    const fx = 14.0, fz = 12.0;
    final cx = w.ox + (rnd.nextDouble() - 0.5) * 4;
    final cz = w.oz + (rnd.nextDouble() - 0.5) * 4;
    _quadFace(w.faces, cx, cz, fx * 2, fz * 2, 0x46543A, y: 0.06);
    for (var r = -5; r <= 5; r++) {
      w.boxes.add(_Box('', '', cx, cz + r * (fz * 2 - 4) / 10, fx * 2 - 2,
          0.5, 2.2 + (r % 3).abs() * 0.3, 0x6A8A9A,
          detailed: false, solid: false));
    }
  }

  /// Worked stone/ore cut: stepped rock walls terraced into the tile,
  /// rubble at the foot, a dirt floor and a haul track. [adit] adds a
  /// headframe and dark shaft mouths for ore.
  void _quarryScene(_Wild w, math.Random rnd,
      void Function(void Function(double, double)) spot,
      void Function(double, double, double) rock,
      void Function(double, double, double, double, int) hill,
      {required bool adit}) {
    // Terraced cut faces stepping down toward the pit floor.
    final tones = [0x7A7E86, 0x8A8E96, 0x6E727A];
    for (var i = 0; i < 3; i++) {
      final wx = w.ox - 14 + i * 5 + rnd.nextDouble() * 2;
      final wz = w.oz - 14 + i * 5;
      w.boxes.add(_Box('', '', wx, wz, 30 - i * 4, 2.4 + i * 0.5, 1.5,
          tones[i], detailed: false));
    }
    // Pit floor + spoil heap.
    _quadFace(w.faces, w.ox, w.oz + 8, 26, 12, 0x6E6250, y: 0.06);
    hill(w.ox + 12, w.oz + 12, 3.2, 2.2, 0x7A7E86);
    // Rubble scattered by the walls.
    for (var i = 0; i < 7; i++) {
      spot((x, z) => rock(x, z, 0.4 + rnd.nextDouble() * 0.7));
    }
    if (adit) {
      // Headframe over the adit — four legs and a top house.
      final hx = w.ox - 4, hz = w.oz - 12;
      for (final (dx, dz) in [(-1.2, -1.2), (1.2, -1.2), (-1.2, 1.2), (1.2, 1.2)]) {
        w.boxes.add(_Box('', '', hx + dx, hz + dz, 0.28, 0.28, 4.2,
            0x5A4632, detailed: false));
      }
      w.boxes.add(_Box('', '', hx, hz, 3.4, 0.4, 3.4, 0x6E5238,
          detailed: false, y0: 4.2));
      // Ore cart beside the headframe.
      w.boxes.add(_Box('', '', hx + 3, hz + 1, 1.4, 0.9, 0.8, 0x4E5258,
          detailed: false));
      w.boxes.add(_Box('', '', hx + 3, hz + 1.6, 1.4, 0.15, 0.15, 0x2E3238,
          detailed: false, y0: 0.4));
      // Dark adit mouths in the cut face.
      for (final ax in [-8.0, 2.0]) {
        w.boxes.add(_Box('', '', w.ox + ax, w.oz - 15, 1.3, 0.5, 1.6,
            0x2E3238, detailed: false));
      }
    }
  }

  /// Woodlot: felling stumps, stacked logs, felled trunks and a plank
  /// pile — a working woodlot rather than a random copse.
  void _woodlotScene(_Wild w, math.Random rnd,
      void Function(void Function(double, double)) spot) {
    for (var i = 0; i < 6; i++) {
      spot((x, z) {
        w.boxes.add(_Box('', '', x, z, 0.85, 0.85, 0.55, 0x6B4A2A,
            detailed: false));
        _quadFace(w.faces, x, z, 0.9, 0.9, 0xC8A068, y: 0.57);
      });
    }
    // Log piles — three rounds side by side on a skid.
    for (var p = 0; p < 2; p++) {
      spot((x, z) {
        w.boxes.add(_Box('', '', x, z, 3.4, 0.7, 0.55, 0x8A6238,
            detailed: false));
        for (var l = 0; l < 3; l++) {
          w.boxes.add(_Box('', '', x, z - 0.7 + l * 0.7, 3.0, 0.55, 0.4,
              0xA8793F, detailed: false, y0: 0.35 + (l % 2) * 0.25));
        }
      });
    }
    // Felled trunks — long cylinders-ish boxes with branch stubs.
    for (var i = 0; i < 2; i++) {
      spot((x, z) {
        w.boxes.add(_Box('', '', x, z, 4.2, 0.55, 0.55, 0x7A5230,
            detailed: false, y0: 0.28));
        w.boxes.add(_Box('', '', x + 1.2, z, 0.5, 0.4, 1.4, 0x6B4A2A,
            detailed: false));
      });
    }
  }

  /// Water features: swamp pools everywhere it applies, plus a
  /// meandering stream crossing meadow/forest/farm tiles. Every feature
  /// is also recorded on [w] so pathing and movement treat water as
  /// unwalkable.
  void _wildWater(_Wild w, math.Random rnd) {
    if (w.biome == 'river') {
      // Sunlit channel down the middle of the water tile.
      _quadFace(w.faces, w.ox, w.oz, 40, 3.2, 0x7FB4CC, y: 0.04);
      w.channels.add((w.ox - 20, w.oz, w.ox + 20, w.oz, 1.7));
      return;
    }
    if (w.biome == 'swamp') {
      for (var i = 0; i < 3; i++) {
        final px = w.ox + (rnd.nextDouble() - 0.5) * 26;
        final pz = w.oz + (rnd.nextDouble() - 0.5) * 26;
        final pw = 5 + rnd.nextDouble() * 4;
        final pd = 3.5 + rnd.nextDouble() * 3;
        _quadFace(w.faces, px, pz, pw, pd, 0x4E7E8E);
        // Cover the quad's corners — a max-side radius leaves the
        // rectangle's corners walkable water.
        w.pools.add((px, pz, 0.5 * math.sqrt(pw * pw + pd * pd)));
      }
      return;
    }
    if (w.biome != 'meadow' && w.biome != 'forest' && w.biome != 'farm') {
      return;
    }
    if (rnd.nextDouble() > 0.45) return; // not every tile has a stream
    // Meander edge → edge with perpendicular jitter.
    final horizontal = rnd.nextBool();
    final sx = w.ox + (rnd.nextDouble() - 0.5) * 30;
    final sz = w.oz + (rnd.nextDouble() - 0.5) * 30;
    final ex = horizontal
        ? w.ox + (rnd.nextBool() ? 21.0 : -21.0)
        : w.ox + (rnd.nextDouble() - 0.5) * 20;
    final ez = horizontal
        ? w.oz + (rnd.nextDouble() - 0.5) * 20
        : w.oz + (rnd.nextBool() ? 21.0 : -21.0);
    (double, double)? prev;
    for (var i = 1; i <= 8; i++) {
      final f = i / 8;
      final nx = sx + (ex - sx) * f + (rnd.nextDouble() - 0.5) * 5;
      final nz = sz + (ez - sz) * f + (rnd.nextDouble() - 0.5) * 5;
      if (prev != null) {
        _streamSeg(w.faces, prev.$1, prev.$2, nx, nz);
        w.channels.add((prev.$1, prev.$2, nx, nz, 0.85));
      }
      prev = (nx, nz);
    }
    final last = prev ?? (sx, sz);
    _streamSeg(w.faces, last.$1, last.$2, ex, ez);
    w.channels.add((last.$1, last.$2, ex, ez, 0.85));
  }

  /// True when world point [x]/[z] sits in [w]'s recorded water —
  /// pools (circles) or channels (segments with a half-width).
  bool _wildWaterAt(_Wild w, double x, double z) {
    for (final p in w.pools) {
      final dx = x - p.$1, dz = z - p.$2;
      final r = p.$3 + 0.3;
      if (dx * dx + dz * dz < r * r) return true;
    }
    for (final c in w.channels) {
      if (_segDistToPoint(c.$1, c.$2, c.$3, c.$4, x, z) < c.$5 + 0.3) {
        return true;
      }
    }
    return false;
  }

  /// True when world point [x]/[z] is in any known wild tile's water.
  /// Quick-rejects tiles whose 44-unit footprint can't contain it.
  bool _inWater(double x, double z) {
    for (final w in _wild) {
      if ((x - w.ox).abs() > 23 || (z - w.oz).abs() > 23) continue;
      if (_wildWaterAt(w, x, z)) return true;
    }
    return false;
  }

  /// One stream segment as a flat quad, [width] across the flow.
  void _streamSeg(List<_Face> out, double x1, double z1, double x2,
      double z2,
      {double width = 1.3}) {
    final dx = x2 - x1, dz = z2 - z1;
    final l = math.sqrt(dx * dx + dz * dz);
    if (l < 0.01) return;
    final ox = -dz / l * width / 2, oz = dx / l * width / 2;
    out.add(_Face([
      [x1 + ox, 0.045, z1 + oz],
      [x1 - ox, 0.045, z1 - oz],
      [x2 - ox, 0.045, z2 - oz],
      [x2 + ox, 0.045, z2 + oz],
    ], 0x6FA8C8));
  }

  /// Axis-aligned flat quad on the ground plane (fields, pools).
  void _quadFace(List<_Face> out, double cx, double cz, double w,
      double d, int rgb,
      {double y = 0.03}) {
    out.add(_Face([
      [cx - w / 2, y, cz - d / 2],
      [cx + w / 2, y, cz - d / 2],
      [cx + w / 2, y, cz + d / 2],
      [cx - w / 2, y, cz + d / 2],
    ], rgb));
  }

  /// Per-village street-grid direction — seeded so each settlement's
  /// main street runs a different bearing.
  double _pathAngle(_Tile t) => (wildHash(t.gx, t.gy, 53) % 6283) / 1000.0;

  /// Cache key covering everything the street plan depends on: atlas
  /// position, population (domiciles + civic unlocks) and the home
  /// village's housing/construction state (cottages + pending sites).
  String _layoutKey(_Tile t) =>
      '${t.gx},${t.gy}:${t.members}:${t.market > 0 ? 1 : 0}:'
      '${t.self ? '$_cottageCount:${_constructionSig}' : ''}';

  /// Estimated building count used to decide whether the cross street
  /// has been warranted yet — domiciles + unlocked civic tiers + NPC
  /// cottages/sites. Deliberately does NOT call [_civicFor]/
  /// [_domicilesFor] (they consume [_streetSlots], which consumes the
  /// plan — calling them here would recurse).
  int _estBuildingCount(_Tile t) {
    var n = math.min(t.members, 10); // domiciles
    for (final tier in _civicTiers) {
      if (t.members >= tier.$1
          || (tier.$2 == 'market' && t.market > 0)
          || (tier.$2 == 'storehouse' &&
              t.self &&
              (_constructionProgress['storehouse'] ?? 0.0) > 0.0)) {
        n++;
      }
    }
    if (t.self) {
      n += _cottageCount;
      for (final id in _constructionProgress.keys) {
        if (id.replaceAll(RegExp(r'-\d+$'), '') == 'cottage' &&
            (_constructionProgress[id] ?? 1.0) < 1.0) {
          n++;
        }
      }
    }
    return n;
  }

  final Map<String, List<List<(double, double)>>> _planCache = {};

  /// A village's street plan as tile-local polylines. Every village
  /// starts with a single main street — a seeded curve that winds
  /// through the plaza (and the well beside it) edge to edge. Once the
  /// settlement has more than eight buildings a second street joins,
  /// roughly perpendicular, so the lane network grows with the town.
  List<List<(double, double)>> _streetPlan(_Tile t) {
    return _planCache.putIfAbsent(_layoutKey(t), () {
      final streets = <List<(double, double)>>[
        _streetCurve(t.gx, t.gy, 61, _pathAngle(t)),
      ];
      if (_estBuildingCount(t) > 8) {
        // Cross street — perpendicular bearing with a seeded skew so
        // it crosses the main lane at the plaza at a village-specific
        // angle rather than always a perfect grid.
        final skew = _pathAngle(t) +
            math.pi / 2 +
            ((wildHash(t.gx, t.gy, 67) % 628) / 1000.0 - 0.314);
        streets.add(_streetCurve(t.gx, t.gy, 67, skew));
      }
      return streets;
    });
  }

  /// One curving street: a smooth harmonic bow along bearing [ang],
  /// sampled edge to edge. All bows vanish at the tile center so the
  /// lane always crosses the town square instead of missing it.
  List<(double, double)> _streetCurve(
      int gx, int gy, int salt, double ang) {
    final ux = math.cos(ang), uz = math.sin(ang);
    final vx = -uz, vz = ux;
    final b1 = ((wildHash(gx, gy, salt) % 2000) / 1000.0 - 1.0) * 4.6;
    final b2 = ((wildHash(gx, gy, salt + 1) % 2000) / 1000.0 - 1.0) * 2.2;
    final b3 = ((wildHash(gx, gy, salt + 2) % 2000) / 1000.0 - 1.0) * 1.1;
    const l = 30.0;
    final pts = <(double, double)>[];
    for (var i = 0; i <= 12; i++) {
      final f = -1.0 + 2.0 * i / 12; // -1..1 along the street
      final off = b1 * math.sin(f * math.pi) +
          b2 * math.sin(f * 2 * math.pi) +
          b3 * math.sin(f * 3 * math.pi);
      pts.add((ux * f * l + vx * off, uz * f * l + vz * off));
    }
    return pts;
  }

  /// Deterministic street-frontage slots sampled along the village's
  /// street plan — stations every ~3 units on both sides of each lane.
  /// Each record is a point ON the lane plus the unit normal pointing
  /// to that side; [_frontagePos] turns it into a building centre so
  /// walls sit against the road instead of floating in a field.
  /// Ordered shuffled — callers take the first slots that fit.
  List<_Frontage> _streetSlots(_Tile t, math.Random rnd) {
    final out = <_Frontage>[];
    for (final line in _streetPlan(t)) {
      var dist = 0.0;
      var px = line.first.$1, pz = line.first.$2;
      var side = 1.0;
      for (var i = 1; i < line.length; i++) {
        final q = line[i];
        final dx = q.$1 - px, dz = q.$2 - pz;
        final l = math.sqrt(dx * dx + dz * dz);
        if (l < 0.01) {
          px = q.$1;
          pz = q.$2;
          continue;
        }
        final tx = dx / l, tz = dz / l;
        final nx = -tz, nz = tx;
        var d = 3.0 - (dist % 3.0);
        while (d <= l) {
          final sx = px + tx * d, sz = pz + tz * d;
          // Station bound keeps the frontage offset inside the tile.
          if (sx.abs() <= 16.5 && sz.abs() <= 16.5) {
            for (final s in [side, -side]) {
              out.add((sx: sx, sz: sz, nx: nx * s, nz: nz * s));
            }
          }
          side = -side;
          d += 3.0;
        }
        dist += l;
        px = q.$1;
        pz = q.$2;
      }
    }
    out.shuffle(rnd);
    return out;
  }

  /// Dirt lane half-width and wall setback — buildings front the
  /// street with their face ~[_frontGap] off the lane edge.
  static const double _laneHalf = 1.6;
  static const double _frontGap = 0.3;

  /// Tile-local centre for a building of depth [d] on frontage record
  /// [s]: the street face lands just off the lane edge, with a little
  /// along-street jitter so rows don't form a ruler edge.
  (double, double) _frontagePos(_Frontage s, double d, math.Random rnd) {
    final dist = _laneHalf +
        _frontGap +
        d / 2 +
        (rnd.nextDouble() - 0.5) * 0.3;
    // Tangent along the street = the frontage normal rotated -90°.
    final tx = s.nz, tz = -s.nx;
    final j = (rnd.nextDouble() - 0.5) * 1.1;
    return (s.sx + s.nx * dist + tx * j, s.sz + s.nz * dist + tz * j);
  }

  /// Distance from a tile-local point to the nearest street segment —
  /// used to keep ground scatter off the lanes.
  double _distToStreets(_Tile t, double lx, double lz) {
    var best = double.infinity;
    for (final line in _streetPlan(t)) {
      for (var i = 1; i < line.length; i++) {
        final d = _segDistToPoint(
            line[i - 1].$1, line[i - 1].$2, line[i].$1, line[i].$2, lx, lz);
        if (d < best) best = d;
      }
    }
    return best;
  }

  /// Domicile cottages grown per village member — deterministic
  /// street-frontage slots so cottages line the lanes. Villages
  /// visibly grow as members join.
  final Map<String, List<_Box>> _domCache = {};

  List<_Box> _domicilesFor(_Tile t) {
    return _domCache.putIfAbsent(_layoutKey(t), () {
      final out = <_Box>[];
      if (t.members <= 0) return out;
      final rnd = math.Random(wildHash(t.gx, t.gy, 29));
      const palette = [
        0xC8A06A, 0xB8895A, 0xA8B088, 0xC8B090, 0x9A8AB8, 0xB08A6A,
      ];
      for (final s in _streetSlots(t, rnd)) {
        if (out.length >= math.min(t.members, 10)) break;
        final w = 1.9 + rnd.nextDouble() * 0.7;
        final d = 1.7 + rnd.nextDouble() * 0.5;
        final h = 1.6 + rnd.nextDouble() * 0.5;
        final (x, z) = _frontagePos(s, d, rnd);
        var bad = false;
        for (final b in _boxes) {
          if (b.solid &&
              b.y0 <= 1.2 &&
              (x - b.x).abs() < b.w / 2 + 1.1 &&
              (z - b.z).abs() < b.d / 2 + 1.1) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        for (final tr in _trees) {
          final dx = x - tr.$1, dz = z - tr.$2;
          if (dx * dx + dz * dz < 5.5) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        for (final d in out) {
          if ((x - d.x).abs() < 3.4 && (z - d.z).abs() < 3.4) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        final i = out.length;
        out.add(_Box('domicile_$i', 'Cottage', x, z, w, d, h,
            palette[i % palette.length],
            shape: 'gable', roofScale: 0.7,
            lot: _lotId(t.gx, t.gy, x, z)));
      }
      return out;
    });
  }

  /// NPC cottages — homes for the founding roster (tavern pair,
  /// workers, explorer) plus worker-raised cottages for newcomers.
  /// Count comes from the vitals poll; slots are deterministic
  /// street frontage seeded apart from member domiciles. Only the
  /// home village reports vitals, so peer tiles show none.
  final Map<String, List<_Box>> _npcHomeCache = {};

  List<_Box> _npcCottagesFor(_Tile t, List<_Box> avoid) {
    if (!t.self) return const [];
    final n = _cottageCount;
    return _npcHomeCache.putIfAbsent('${_layoutKey(t)}:$n', () {
      final out = <_Box>[];
      final rnd = math.Random(wildHash(t.gx, t.gy, 53));
      const palette = [
        0xB08A5A, 0xA89070, 0xC0A080, 0x98886A, 0xB89A68, 0xA89878,
      ];
      for (final s in _streetSlots(t, rnd)) {
        if (out.length >= n) break;
        final w = 1.8 + rnd.nextDouble() * 0.6;
        final d = 1.6 + rnd.nextDouble() * 0.5;
        final h = 1.5 + rnd.nextDouble() * 0.4;
        final (x, z) = _frontagePos(s, d, rnd);
        var bad = false;
        for (final b in _boxes) {
          if (b.solid &&
              b.y0 <= 1.2 &&
              (x - b.x).abs() < b.w / 2 + 1.1 &&
              (z - b.z).abs() < b.d / 2 + 1.1) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        for (final tr in _trees) {
          final dx = x - tr.$1, dz = z - tr.$2;
          if (dx * dx + dz * dz < 5.5) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        for (final d in avoid) {
          if ((x - d.x).abs() < d.w / 2 + 1.2 &&
              (z - d.z).abs() < d.d / 2 + 1.2) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        for (final d in out) {
          if ((x - d.x).abs() < 3.4 && (z - d.z).abs() < 3.4) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        final i = out.length;
        out.add(_Box('npc_home_$i', 'Cottage', x, z, w, d, h,
            palette[i % palette.length],
            shape: 'gable', roofScale: 0.65,
            lot: _lotId(t.gx, t.gy, x, z)));
      }
      return out;
    });
  }

  /// Cottage sites the worker crew is raising — construction-map
  /// entries whose id is a cottage variant and not yet done. They
  /// keep their backend ids so progress lookups line up.
  List<_Box> _pendingCottageSites(_Tile t, List<_Box> avoid) {
    if (!t.self || !_constructionLoaded) return const [];
    final ids = _constructionProgress.keys
        .where((id) =>
            id.replaceAll(RegExp(r'-\d+$'), '') == 'cottage' &&
            (_constructionProgress[id] ?? 1.0) < 1.0)
        .toList()
      ..sort();
    if (ids.isEmpty) return const [];
    final rnd = math.Random(wildHash(t.gx, t.gy, 59));
    final slots = _streetSlots(t, rnd);
    final out = <_Box>[];
    var si = 0;
    for (final id in ids) {
      var placed = false;
      while (si < slots.length && !placed) {
        final s = slots[si++];
        final (x, z) = _frontagePos(s, 1.8, rnd);
        var bad = false;
        for (final b in _boxes) {
          if (b.solid &&
              (x - b.x).abs() < b.w / 2 + 1.2 &&
              (z - b.z).abs() < b.d / 2 + 1.2) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        for (final d in avoid) {
          if ((x - d.x).abs() < d.w / 2 + 1.3 &&
              (z - d.z).abs() < d.d / 2 + 1.3) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        for (final d in out) {
          if ((x - d.x).abs() < 3.4 && (z - d.z).abs() < 3.4) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        out.add(_Box(id, 'Cottage', x, z, 2.0, 1.8, 1.5, 0x9A7B58,
            shape: 'gable', roofScale: 0.65,
            lot: _lotId(t.gx, t.gy, x, z)));
        placed = true;
      }
      if (!placed) break;
    }
    return out;
  }

  /// Civic buildings unlocked as a village grows — deterministic seeded
  /// ring slots like domiciles, appearing at member thresholds so the
  /// settlement visibly develops. Each tier employs a worker NPC who
  /// patrols the doorstep. Same coords on every client.
  ///
  /// Tuple: (minMembers, id, label, w, d, h, color, shape, roofScale,
  /// workerName).
  static const _civicTiers = [
    // The tavern is the village's front door — always present, staffed
    // by the barkeep, even before the first member signs.
    (0, 'tavern', 'The Gilded Tankard', 3.6, 2.8, 2.6, 0xC87A4A, 'gable',
        1.0, 'Barkeep Mae'),
    (2, 'smithy', 'Smithy', 2.6, 2.2, 2.0, 0x6B4A35, 'gable', 0.8,
        'Smith Bram'),
    (3, 'mill', 'Windmill', 2.4, 2.4, 3.6, 0x9A8A6A, 'spire', 1.0,
        'Miller Tom'),
    (4, 'school', 'Schoolhouse', 2.8, 2.4, 2.6, 0xE8D8A0, 'gable', 0.9,
        'Teacher Ivy'),
    (5, 'market', 'Market', 3.4, 2.6, 2.3, 0x8A6F4D, 'hip', 0.7,
        'Grocer Fen'),
    (6, 'shop', 'Shop', 2.6, 2.2, 2.4, 0x7A9AB8, 'gable', 0.9,
        'Shopkeeper Pell'),
    (8, 'watchtower', 'Watchtower', 1.9, 1.9, 4.8, 0x7A6A55, 'spire', 1.2,
        'Watchman Holt'),
    (10, 'chapel', 'Chapel', 3.0, 3.6, 3.4, 0xB8A88A, 'gable', 1.1,
        'Caretaker Sage'),
    // The storehouse is not member-gated — the server queues it once
    // stockpiles fill, and _civicFor admits it via construction state.
    (999, 'storehouse', 'Storehouse', 3.0, 2.8, 2.7, 0x9A7B58, 'gable',
        0.9, 'Steward Oss'),
  ];

  /// Workplace accessory props rendered at each civic building —
  /// forge, mill sails, bell, awning, stall, etc. Non-solid dressing.
  static List<_Box> _civicProps(_Box b) => switch (b.id) {
        'tavern' => [
            _Box('', '', b.x + b.w / 2 + 0.5, b.z - b.d / 4, 0.55, 0.55,
                0.7, 0x8A6A45,
                detailed: false, solid: false),
            _Box('', '', b.x - b.w / 2 - 0.35, b.z + b.d / 4, 0.12, 0.12,
                1.5, 0x6B4A2A,
                detailed: false, solid: false),
            _Box('', '', b.x - b.w / 2 - 0.35, b.z + b.d / 4, 1.0, 0.07,
                0.34, 0xE8C86A,
                detailed: false, solid: false, y0: 1.05),
          ],
        'smithy' => [
            _Box('', '', b.x + b.w / 2 + 0.45, b.z + b.d / 2 - 0.3, 0.6,
                0.45, 0.5, 0x4A4A52,
                detailed: false, solid: false),
            _Box('', '', b.x, b.z, 0.6, 0.6, 1.1, 0xA0522D,
                detailed: false, solid: false, y0: b.h),
          ],
        'mill' => [
            _Box('', '', b.x + b.w / 2 + 0.15, b.z, 0.1, 0.1, 1.6, 0x6B4A2A,
                detailed: false, solid: false, y0: b.h * 0.55),
            _Box('', '', b.x + b.w / 2 + 0.15, b.z, 1.5, 0.08, 0.28,
                0xE8D8A0,
                detailed: false, solid: false, y0: b.h * 0.62),
            _Box('', '', b.x + b.w / 2 + 0.15, b.z, 0.28, 0.08, 1.5,
                0xE8D8A0,
                detailed: false, solid: false, y0: b.h * 0.62),
          ],
        'school' => [
            _Box('', '', b.x - b.w / 2 - 0.3, b.z - b.d / 4, 0.12, 0.12,
                1.6, 0x6B4A2A,
                detailed: false, solid: false),
            _Box('', '', b.x - b.w / 2 - 0.3, b.z - b.d / 4, 0.8, 0.06,
                0.4, 0xC84A4A,
                detailed: false, solid: false, y0: 1.35),
          ],
        'shop' => [
            _Box('', '', b.x + b.w / 4, b.z + b.d / 2 + 0.3, 0.8, 0.5,
                0.55, 0xA87848,
                detailed: false, solid: false),
            _Box('', '', b.x - b.w / 4, b.z + b.d / 2 + 0.3, 0.8, 0.5,
                0.55, 0x8A9AB8,
                detailed: false, solid: false),
          ],
        'market' => [
            _Box('', '', b.x - b.w / 4, b.z + b.d / 2 + 0.35, 1.4, 0.6,
                0.6, 0x8A6F4D,
                detailed: false, solid: false),
            _Box('', '', b.x + b.w / 4, b.z + b.d / 2 + 0.35, 1.4, 0.6,
                0.6, 0x8A6F4D,
                detailed: false, solid: false),
          ],
        'watchtower' => [
            _Box('', '', b.x + b.w / 2 + 0.3, b.z, 0.1, b.d * 0.8, 0.08,
                0x6B4A2A,
                detailed: false, solid: false, y0: b.h * 0.8),
            _Box('', '', b.x - b.w / 2 - 0.3, b.z, 0.1, b.d * 0.8, 0.08,
                0x6B4A2A,
                detailed: false, solid: false, y0: b.h * 0.8),
          ],
        'chapel' => [
            _Box('', '', b.x - b.w / 2 - 0.3, b.z + b.d / 4, 0.4, 0.4,
                0.9, 0xD8C890,
                detailed: false, solid: false),
            _Box('', '', b.x + b.w / 2 + 0.3, b.z - b.d / 4, 0.4, 0.4,
                0.9, 0xD8C890,
                detailed: false, solid: false),
          ],
        'storehouse' => [
            // Supply crates and barrels stacked by the door.
            _Box('', '', b.x + b.w / 2 + 0.45, b.z + b.d / 4, 0.7, 0.7,
                0.7, 0x8A6238,
                detailed: false, solid: false),
            _Box('', '', b.x + b.w / 2 + 0.5, b.z + b.d / 4 + 0.75, 0.55,
                0.55, 0.55, 0xA8793F,
                detailed: false, solid: false),
            _Box('', '', b.x - b.w / 2 - 0.4, b.z - b.d / 4, 0.45, 0.45,
                0.8, 0x6B4A2A,
                detailed: false, solid: false),
            _Box('', '', b.x - b.w / 2 - 0.4, b.z - b.d / 4 + 0.6, 0.45,
                0.45, 0.8, 0x7A5230,
                detailed: false, solid: false),
          ],
        _ => const [],
      };

  final Map<String, List<_Box>> _civicCache = {};

  List<_Box> _civicFor(_Tile t) {
    return _civicCache.putIfAbsent(_layoutKey(t), () {
      final out = <_Box>[];
      final doms = _domicilesFor(t);
      final rnd = math.Random(wildHash(t.gx, t.gy, 41));
      final slots = _streetSlots(t, rnd);
      for (final tier in _civicTiers) {
        if (t.members < tier.$1
            && !(tier.$2 == 'market' && t.market > 0)
            && !(tier.$2 == 'storehouse' &&
                t.self &&
                (_constructionProgress['storehouse'] ?? 0.0) > 0.0)) {
          continue;
        }
        var placed = false;
        for (final s in slots) {
          if (placed) break;
          final (x, z) = _frontagePos(s, tier.$5, rnd);
          var bad = false;
          bool near(double bx, double bz, double bw, double bd,
              double pad) {
            return (x - bx).abs() < bw / 2 + pad &&
                (z - bz).abs() < bd / 2 + pad;
          }
          for (final b in _boxes) {
            if (b.solid && near(b.x, b.z, b.w, b.d, 1.2)) {
              bad = true;
              break;
            }
          }
          if (bad) continue;
          for (final tr in _trees) {
            final dx = x - tr.$1, dz = z - tr.$2;
            if (dx * dx + dz * dz < 6.0) {
              bad = true;
              break;
            }
          }
          if (bad) continue;
          for (final d in doms) {
            if (near(d.x, d.z, d.w, d.d, 1.4)) {
              bad = true;
              break;
            }
          }
          if (bad) continue;
          for (final c in out) {
            if (near(c.x, c.z, c.w, c.d, 1.6)) {
              bad = true;
              break;
            }
          }
          if (bad) continue;
          out.add(_Box(tier.$2, tier.$3, x, z, tier.$4, tier.$5, tier.$6,
              tier.$7,
              shape: tier.$8, roofScale: tier.$9,
              lot: _lotId(t.gx, t.gy, x, z)));
          placed = true;
        }
      }
      return out;
    });
  }

  /// Tile containing world position [x]/[z], or null off-atlas.
  _Tile? _tileAt(double x, double z) {
    final gx = ((x + _tileHalf) / _tilePitch).floor();
    final gz = ((z + _tileHalf) / _tilePitch).floor();
    for (final t in _tiles) {
      if (t.gx == gx && t.gy == gz) return t;
    }
    return null;
  }

  /// Atlas bounds (minX, maxX, minZ, maxZ) across known tiles.
  (double, double, double, double) get _atlasBounds {
    var minX = double.infinity, maxX = double.negativeInfinity;
    var minZ = double.infinity, maxZ = double.negativeInfinity;
    for (final t in _tiles) {
      minX = math.min(minX, t.ox - _tileHalf);
      maxX = math.max(maxX, t.ox + _tileHalf);
      minZ = math.min(minZ, t.oz - _tileHalf);
      maxZ = math.max(maxZ, t.oz + _tileHalf);
    }
    for (final wld in _wild) {
      minX = math.min(minX, wld.ox - _tileHalf);
      maxX = math.max(maxX, wld.ox + _tileHalf);
      minZ = math.min(minZ, wld.oz - _tileHalf);
      maxZ = math.max(maxZ, wld.oz + _tileHalf);
    }
    return (minX, maxX, minZ, maxZ);
  }

  void _move(double dt) {
    if (_wander) {
      _wanderStep(dt);
      return;
    }
    final sinY = math.sin(_yaw), cosY = math.cos(_yaw);
    // Camera forward on the ground plane (yaw only): (sinY, 0, -cosY).
    // Right vector: (cosY, 0, sinY).
    var mx = 0.0, mz = 0.0;
    if (_keys.contains('w') || _keys.contains('arrowup')) {
      mx += sinY;
      mz += -cosY;
    }
    if (_keys.contains('s') || _keys.contains('arrowdown')) {
      mx -= sinY;
      mz += cosY;
    }
    if (_keys.contains('a')) {
      mx += -cosY;
      mz += -sinY;
    }
    if (_keys.contains('d')) {
      mx += cosY;
      mz += -sinY;
    }
    if (_keys.contains('arrowleft')) _yaw -= _turnSpeed * dt;
    if (_keys.contains('arrowright')) _yaw += _turnSpeed * dt;
    if (_keys.contains('q')) _yaw -= _turnSpeed * dt;

    final len = math.sqrt(mx * mx + mz * mz);
    _moving = len > 0;
    if (_moving) {
      final dx = (mx / len) * _moveSpeed * dt;
      final dz = (mz / len) * _moveSpeed * dt;
      // Axis-separated collision: slide along walls instead of sticking.
      // Before the atlas loads the bounds are infinite — skip the
      // clamp entirely rather than feeding clamp() an inverted range
      // (which threw every frame and froze the renderer).
      final b = _atlasBounds;
      final bounded = b.$1.isFinite && b.$2.isFinite;
      final nx =
          bounded ? (_x + dx).clamp(b.$1 + 0.4, b.$2 - 0.4) : _x + dx;
      if (!_collides(nx, _z)) _x = nx;
      final nz =
          bounded ? (_z + dz).clamp(b.$3 + 0.4, b.$4 - 0.4) : _z + dz;
      if (!_collides(_x, nz)) _z = nz;
      _bob += dt * 9;
    }
  }

  /// Toggle wander mode — persisted via VillagePrefs so the dashboard
  /// toggle and this button stay in sync.
  void _toggleWander() {
    _wander = !_wander;
    final prefs = VillagePrefs.load();
    VillagePrefs.withBehaviour(prefs, 'wander', _wander);
    _sleepwalk =
        (prefs['behaviour'] as Map?)?['sleepwalk'] == true;
    _wanderIdx = 0;
    _wanderWait = 0;
    _legPath = const [];
    _legIdx = 0;
    _legWait = 0;
    _exploreExhausted = false;
    _syncWanderUi();
  }

  void _syncWanderUi() {
    _wanderBtn.textContent = _wander ? 'Wander: on' : 'Wander';
    _wanderBtn.classList.toggle('active', _wander);
    _hint.textContent = _wander
        ? 'Wandering — drag to look · V or button to take over'
        : 'Drag to look · WASD to walk · arrows turn · E enters · V wander';
  }

  /// Reveals the account button when the viewer can't act as a
  /// villager yet: strangers get "Sign in" (account → petition),
  /// signed-in non-members get "Join" (elder/reeve petition).
  Future<void> _checkMembership() async {
    try {
      if (!_joinBtn.isConnected) return;
      if (!api.isAuthenticated) {
        _joinBtn.removeAttribute('hidden');
        _joinBtn.textContent = 'Sign in';
        return;
      }
      final me = await api.getJson('/village/me');
      if (!_joinBtn.isConnected) return;
      final member = me['member'];
      if (member == null) {
        _joinBtn.removeAttribute('hidden');
        _joinBtn.textContent = 'Join';
        _myRole = me['petition'] != null ? 'Petitioner' : 'Stranger';
      } else {
        _myRole = '${member['role'] ?? 'member'}';
      }
      _renderSatchel();
    } catch (_) {}
  }

  /// Join tap: strangers get the sign-in modal first (petitions need
  /// an account); signed-in non-members file a petition.
  void _onJoinTap() {
    if (!api.isAuthenticated) {
      showPortalSignIn();
      return;
    }
    unawaited(_requestJoin());
  }

  /// Files a join petition with the home village.
  Future<void> _requestJoin() async {
    _joinBtn.disabled = true;
    _joinBtn.textContent = 'Petition sent';
    try {
      await api.post('/village/join');
    } catch (_) {
      _joinBtn.disabled = false;
      _joinBtn.textContent = 'Join';
    }
  }

  // ------------------------------------------------------------------
  // Avatar settings — the domicile's in-world avatar editor. Mirrors
  // the dashboard widget's controls; saves locally and posts the
  // canonical sections to /village/prefs so presence picks them up.
  // ------------------------------------------------------------------

  void _toggleAvatarPanel() {
    final open = _avatarPanel.classList.toggle('open');
    _avatarBtn.classList.toggle('active', open);
  }

  // ------------------------------------------------------------------
  // RPG HUD — satchel (character sheet) + village vitals bars.
  // ------------------------------------------------------------------

  void _toggleSatchel() {
    _satchelOpen = !_satchelOpen;
    _satchelPanel.classList.toggle('open', _satchelOpen);
    _satchelBtn.classList.toggle('active', _satchelOpen);
    if (_satchelOpen) _renderSatchel();
  }

  /// Pages menu — the chromeless public face still needs a way back
  /// to the site's other pages. Rebuilt on each open so the member
  /// link appears once /village/me resolves.
  void _togglePages() {
    final open = _pagesPanel.classList.toggle('open');
    _pagesBtn.classList.toggle('active', open);
    if (!open) return;
    _pagesPanel.textContent = '';
    _pagesPanel.appendChild(document.createElement('div') as HTMLDivElement
      ..className = 'village-subhead'
      ..textContent = 'Village pages');
    void link(String label, String href) {
      final a = document.createElement('a') as HTMLAnchorElement
        ..className = 'village-fp-page-link'
        ..href = href
        ..textContent = label;
      _pagesPanel.appendChild(a);
    }
    link('The Atlas — world map', '/map');
    link('Village Journal — news & notices', '/journal');
    link('The Village — walkthrough view', '/village');
    if (api.isAuthenticated) {
      link('Dashboard — account & widgets', '/dashboard');
    }
  }

  /// Character-sheet panel: who you are, what you've charted, who's
  /// here, and the village's condition. Re-rendered on open, on the
  /// 2s HUD tick while open, and when membership resolves.
  void _renderSatchel() {
    if (!_satchelPanel.isConnected) return;
    final prefs = VillagePrefs.load();
    final name = prefs['name']?.toString();
    final nowS = DateTime.now().millisecondsSinceEpoch / 1000.0;
    final hereOthers = _avatarTracks.entries
        .where((e) =>
            e.key != _myKey && nowS - e.value.lastSeen < 15)
        .length;
    final loc = _tileAt(_x, _z);
    final rows = <String>[
      '<div class="village-fp-satchel-name">'
          '${name != null && name.isNotEmpty ? name : 'Wanderer'}</div>',
      '<div class="village-fp-satchel-role">$_myRole</div>',
      '<div class="village-fp-satchel-row">'
          'Charted ${VillagePrefs.exploredCount()} cells</div>',
      '<div class="village-fp-satchel-row">'
          'Field notes ${_finds.length}</div>',
      '<div class="village-fp-satchel-row">'
          '${hereOthers > 0 ? '$hereOthers villager${hereOthers == 1 ? '' : 's'} here now' : 'No one else about'}</div>',
      '<div class="village-fp-satchel-row">'
          'Location: ${loc?.name ?? 'the wilds'}</div>',
    ];
    if (_vitals.isNotEmpty) {
      rows.add('<div class="village-fp-satchel-vitals">'
          'Village — food ${_vitals['food']?.round() ?? '—'} · '
          'water ${_vitals['water']?.round() ?? '—'} · '
          'coin ${_vitals['coin']?.round() ?? '—'} · '
          'morale ${_vitals['morale']?.round() ?? '—'}</div>');
    }
    _satchelPanel.innerHTML = rows.join().toJS;
  }

  /// Vitals bars — village wellbeing as RPG status meters. Values are
  /// 0–100 from the throttled vitals poll; dashes until it lands.
  void _updateStatus() {
    if (!_status.isConnected) return;
    _statusName.textContent =
        '${VillagePrefs.avatarName(theme.id)} · $_myRole';
    _statusFills.forEach((key, el) {
      final v = (_vitals[key] as num?)?.toDouble();
      final pct = v == null ? 0 : v.clamp(0, 100).round();
      el.style.width = '$pct%';
      el.classList.toggle('low', v != null && v < 30);
    });
    if (_satchelOpen) _renderSatchel();
  }

  /// Persist avatar prefs locally + to the node, then nudge presence
  /// so other clients see the new look/name on the next heartbeat.
  Future<void> _saveAvatarPrefs() async {
    final prefs = VillagePrefs.load();
    try {
      await api.post('/village/prefs$_qs', body: {
        'name': prefs['name']?.toString() ?? '',
        'appearance': prefs['appearance'],
        'behaviour': prefs['behaviour'],
      });
    } catch (_) {}
    unawaited(_sendPresence());
  }

  void _buildAvatarPanel() {
    final box = _avatarPanel;
    box.textContent = '';
    box.append(document.createElement('div') as HTMLDivElement
      ..className = 'village-subhead'
      ..textContent = 'Your avatar');
    final prefs = VillagePrefs.load();
    final appearance =
        (prefs['appearance'] as Map?)?.cast<String, dynamic>() ?? {};
    final behaviour =
        (prefs['behaviour'] as Map?)?.cast<String, dynamic>() ?? {};

    // Name — blank falls back to the theme random name.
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
      ..value = prefs['name']?.toString() ?? '';
    nameInput.onChange.listen((_) async {
      VillagePrefs.withName(VillagePrefs.load(), nameInput.value);
      await _saveAvatarPrefs();
    });
    nameRow.append(nameInput);
    final dice = document.createElement('button') as HTMLButtonElement
      ..className = 'village-btn'
      ..type = 'button'
      ..textContent = '⚄';
    dice.title = 'Random name';
    dice.onClick.listen((_) async {
      var p = VillagePrefs.load();
      p = VillagePrefs.withName(p, '');
      p = VillagePrefs.withName(p, VillagePrefs.avatarName(theme.id));
      nameInput.value = p['name']?.toString() ?? '';
      await _saveAvatarPrefs();
    });
    nameRow.append(dice);
    box.append(nameRow);

    // Coat swatches.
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
        final p = VillagePrefs.load();
        final app = (p['appearance'] as Map?)?.cast<String, dynamic>() ?? {};
        VillagePrefs.withAppearance(
            p, color, app['body']?.toString() ?? 'average');
        _buildAvatarPanel();
        await _saveAvatarPrefs();
      });
      coatRow.append(swatch);
    }
    box.append(coatRow);

    // Body type.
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
      final p = VillagePrefs.load();
      final app = (p['appearance'] as Map?)?.cast<String, dynamic>() ?? {};
      VillagePrefs.withAppearance(
          p,
          app['coat']?.toString() ?? VillagePrefs.coatColors.first,
          select.value);
      await _saveAvatarPrefs();
    });
    bodyRow.append(select);
    box.append(bodyRow);

    // Behaviour toggles — same prefs the wander button and dashboard
    // widget write, so all three stay in sync.
    for (final (key, label) in [
      ('wander', 'Wander while away'),
      ('sleepwalk', 'Sleepwalk mode'),
    ]) {
      final row = document.createElement('label') as HTMLLabelElement
        ..className = 'village-toggle';
      final cb = document.createElement('input') as HTMLInputElement
        ..type = 'checkbox'
        ..checked = behaviour[key] == true;
      cb.onChange.listen((_) async {
        VillagePrefs.withBehaviour(VillagePrefs.load(), key, cb.checked);
        if (key == 'wander') {
          _wander = cb.checked;
          _syncWanderUi();
        }
        await _saveAvatarPrefs();
      });
      row.append(cb);
      row.append(document.createElement('span') as HTMLSpanElement
        ..textContent = ' $label');
      box.append(row);
    }
  }

  /// Wander tour cache — rebuilt when the atlas loads.
  List<({double x, double z, double pause, (int, int)? visit})>?
      _wanderRouteCache;
  (int, int)? _wanderIgnore;
  double _wanderLastD = double.infinity;
  double _wanderStuckT = 0;
  // Consecutive unreachable waypoints — enough of them means the
  // avatar is trapped, so it respawns at a safe point in its village.
  int _wanderSkips = 0;

  // Directed exploration — unexplored atlas cells become wander
  // targets, frontier (road-adjacent) first then wilderness in
  // lawnmower order; each leg is A*-routed so walks prefer lanes.
  final Set<String> _exploreDone = {};
  List<(double, double)> _legPath = const [];
  int _legIdx = 0;
  double _legWait = 0;
  bool _exploreExhausted = false;
  int _exploreExhaustedAt = 0;

  /// Grand tour: each atlas tile's plaza ring + building visits
  /// (approach → door → inside → out), so the avatar commutes between
  /// villages and ducks into houses along the way.
  List<({double x, double z, double pause, (int, int)? visit})>
      get _wanderRoute {
    final cached = _wanderRouteCache;
    if (cached != null) return cached;
    const loop = [
      (-6.0, -3.0), (6.0, -3.0), (6.0, 3.0),
      (-6.0, 3.0), (-6.0, 0.0), (0.0, 0.0), (6.0, 0.0),
    ];
    final stops =
        <({double x, double z, double pause, (int, int)? visit})>[];
    for (var ti = 0; ti < _tiles.length; ti++) {
      final t = _tiles[ti];
      for (final p in loop) {
        stops.add((x: t.ox + p.$1, z: t.oz + p.$2, pause: 1.6, visit: null));
      }
      for (var bi = 0; bi < _boxes.length; bi++) {
        final b = _boxes[bi];
        if (!_enterable.contains(b.id) || _coreHidden(t, b.id)) continue;
        final wx = b.x + t.ox, wz = b.z + t.oz;
        final doorX = wx, doorZ = wz + b.d / 2 + 1.3;
        final inX = wx, inZ = wz;
        // Gate approach: buildings sit outside the plaza fence, so route
        // through the nearest gate gap first.
        double gx, gz;
        if ((wx - t.ox).abs() > (wz - t.oz).abs()) {
          gx = wx < t.ox ? t.ox - 6.9 : t.ox + 6.9;
          gz = t.oz;
        } else {
          gx = t.ox;
          gz = wz < t.oz ? t.oz - 6.9 : t.oz + 6.9;
        }
        final v = (ti, bi);
        stops.add((x: gx, z: gz, pause: 0.8, visit: v));
        stops.add((x: doorX, z: doorZ, pause: 1.4, visit: v));
        stops.add((x: inX, z: inZ, pause: 4.0, visit: v));
        stops.add((x: doorX, z: doorZ, pause: 1.2, visit: v));
        stops.add((x: gx, z: gz, pause: 0.6, visit: v));
      }
    }
    // Don't cache an empty route — the atlas may still be loading.
    if (stops.isEmpty) return const [];
    return _wanderRouteCache = stops;
  }

  void _wanderStep(double dt) {
    // Directed exploration gets first claim on wander mode; once every
    // reachable cell is known it falls back to the sightseeing tour.
    // The exhausted flag re-arms every minute so a layout reset (which
    // fogs the explored map) re-engages exploration.
    if (_exploreExhausted) {
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - _exploreExhaustedAt > 60000) {
        _exploreExhausted = false;
        _exploreDone.clear();
      }
    }
    if (!_exploreExhausted || _legPath.isNotEmpty || _legWait > 0) {
      _exploreStep(dt);
      return;
    }
    _tourStep(dt);
  }

  /// Follow the current exploration leg, or start the next one.
  void _exploreStep(double dt) {
    _wanderIgnore = null;
    if (_legWait > 0) {
      _legWait -= dt;
      _moving = false;
      return;
    }
    if (_legIdx >= _legPath.length) {
      _startNextLeg();
      if (_legPath.isEmpty) {
        if (_exploreExhausted) {
          _tourStep(dt);
        } else {
          _exploreExhausted = true;
          _exploreExhaustedAt =
              DateTime.now().millisecondsSinceEpoch;
          _tourStep(dt);
        }
        return;
      }
    }
    final p = _legPath[_legIdx];
    final dx = p.$1 - _x, dz = p.$2 - _z;
    final d = math.sqrt(dx * dx + dz * dz);
    if (d < 0.6) {
      _legIdx++;
      _wanderLastD = double.infinity;
      _wanderStuckT = 0;
      // Reached the target cell — pause to look around, then move on.
      if (_legIdx >= _legPath.length) _legWait = 2.5;
      return;
    }
    if (d < _wanderLastD - 0.005) {
      _wanderStuckT = 0;
    } else {
      _wanderStuckT += dt;
      if (_wanderStuckT > 4) {
        // Unreachable leg — abandon it and try the next target.
        _legPath = const [];
        _legIdx = 0;
        _wanderStuckT = 0;
        _wanderLastD = double.infinity;
        if (++_wanderSkips >= 4) {
          _wanderRespawn();
          return;
        }
      }
    }
    _wanderLastD = d;
    final want = math.atan2(dx, -dz);
    var diff = want - _yaw;
    while (diff > math.pi) diff -= 2 * math.pi;
    while (diff < -math.pi) diff += 2 * math.pi;
    _yaw += diff * math.min(1.0, dt * 4);
    final step = (_sleepwalk ? 0.8 : 1.7) * dt;
    final b = _atlasBounds;
    final bounded = b.$1.isFinite && b.$2.isFinite;
    final nx = bounded
        ? (_x + dx / d * step).clamp(b.$1 + 0.4, b.$2 - 0.4)
        : _x + dx / d * step;
    if (!_wanderCollides(nx, _z)) _x = nx;
    final nz = bounded
        ? (_z + dz / d * step).clamp(b.$3 + 0.4, b.$4 - 0.4)
        : _z + dz / d * step;
    if (!_wanderCollides(_x, nz)) _z = nz;
    _moving = true;
    _bob += dt * 9;
  }

  /// Pick the next unexplored atlas cell and route to it. Frontier
  /// cells (touching known ground) sort road-first then nearest;
  /// deeper wilderness follows in boustrophedon (lawnmower) order.
  void _startNextLeg() {
    _legPath = const [];
    _legIdx = 0;
    final raw = VillagePrefs.load()['explored'];
    final explored = <String>{
      if (raw is Map) for (final e in raw.entries) '${e.key}',
    };
    final villageCells = {for (final t in _tiles) '${t.gx},${t.gy}'};
    bool known(int gx, int gy) =>
        explored.contains('v:$gx,$gy') ||
        explored.contains('w:$gx,$gy') ||
        villageCells.contains('$gx,$gy');

    final frontier =
        <({String key, int gx, int gy, double x, double z})>[];
    final deep =
        <({String key, int gx, int gy, double x, double z})>[];
    void consider(String key, int gx, int gy, double x, double z) {
      if (explored.contains(key) || _exploreDone.contains(key)) return;
      var adj = false;
      for (var dy = -1; dy <= 1 && !adj; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          if (known(gx + dx, gy + dy)) {
            adj = true;
            break;
          }
        }
      }
      (adj ? frontier : deep).add(
          (key: key, gx: gx, gy: gy, x: x, z: z));
    }

    for (final t in _tiles) {
      consider('v:${t.gx},${t.gy}', t.gx, t.gy, t.ox, t.oz);
    }
    for (final w in _wild) {
      consider('w:${w.gx},${w.gy}', w.gx, w.gy, w.ox, w.oz);
    }
    if (frontier.isEmpty && deep.isEmpty) {
      _exploreExhausted = true;
      _exploreExhaustedAt = DateTime.now().millisecondsSinceEpoch;
      return;
    }

    int roadRank(
            ({String key, int gx, int gy, double x, double z}) c) =>
        _roadCells.contains(_roadCellKey(c.x, c.z)) ? 0 : 1;
    double dist2(
            ({String key, int gx, int gy, double x, double z}) c) =>
        math.pow(c.x - _x, 2).toDouble() +
        math.pow(c.z - _z, 2).toDouble();

    frontier.sort((a, b) {
      final r = roadRank(a).compareTo(roadRank(b));
      return r != 0 ? r : dist2(a).compareTo(dist2(b));
    });
    // Boustrophedon: row by row, alternating direction — the same
    // organised sweep the explorer NPCs use.
    deep.sort((a, b) {
      if (a.gy != b.gy) return a.gy.compareTo(b.gy);
      final dir = a.gy.isEven ? 1 : -1;
      return dir * a.gx.compareTo(b.gx);
    });

    final pick = frontier.isNotEmpty ? frontier.first : deep.first;
    _exploreDone.add(pick.key);
    final path = _findPathWorld(_x, _z, pick.x, pick.z);
    // Thin the A* polyline to ~4-unit legs — the final point is the
    // cell centre where _recordExplored marks the cell known.
    final pts = <(double, double)>[];
    var acc = 0.0, lx = _x, lz = _z;
    for (var i = 1; i < path.length; i++) {
      final p = path[i];
      acc += math.sqrt(math.pow(p.$1 - lx, 2) + math.pow(p.$2 - lz, 2));
      lx = p.$1;
      lz = p.$2;
      if (acc >= 4.0 || i == path.length - 1) {
        pts.add(p);
        acc = 0;
      }
    }
    if (pts.isEmpty) pts.add((pick.x, pick.z));
    _legPath = pts;
  }

  void _tourStep(double dt) {
    final route = _wanderRoute;
    if (route.isEmpty) return;
    final stop = route[_wanderIdx % route.length];
    _wanderIgnore = stop.visit;
    final dx = stop.x - _x, dz = stop.z - _z;
    final d = math.sqrt(dx * dx + dz * dz);
    if (d < 0.7) {
      _moving = false;
      _wanderWait -= dt;
      if (_wanderWait <= 0) {
        _wanderIdx++;
        _wanderWait = stop.pause;
        _wanderLastD = double.infinity;
        _wanderStuckT = 0;
        _wanderSkips = 0;
      }
      return;
    }
    // Stuck recovery: if we aren't getting closer for ~4s, skip ahead.
    if (d < _wanderLastD - 0.005) {
      _wanderStuckT = 0;
    } else {
      _wanderStuckT += dt;
      if (_wanderStuckT > 4) {
        _wanderIdx++;
        _wanderStuckT = 0;
        _wanderLastD = double.infinity;
        // Repeated unreachable legs = trapped. Respawn somewhere safe.
        if (++_wanderSkips >= 4) {
          _wanderRespawn();
          return;
        }
      }
    }
    _wanderLastD = d;
    // Smoothly face the direction of travel (forward = (sin yaw, -cos yaw)).
    final want = math.atan2(dx, -dz);
    var diff = want - _yaw;
    while (diff > math.pi) diff -= 2 * math.pi;
    while (diff < -math.pi) diff += 2 * math.pi;
    _yaw += diff * math.min(1.0, dt * 4);
    final step = (_sleepwalk ? 0.8 : 1.7) * dt;
    final b = _atlasBounds;
    final bounded = b.$1.isFinite && b.$2.isFinite;
    final nx = bounded
        ? (_x + dx / d * step).clamp(b.$1 + 0.4, b.$2 - 0.4)
        : _x + dx / d * step;
    if (!_wanderCollides(nx, _z)) _x = nx;
    final nz = bounded
        ? (_z + dz / d * step).clamp(b.$3 + 0.4, b.$4 - 0.4)
        : _z + dz / d * step;
    if (!_wanderCollides(_x, nz)) _z = nz;
    _moving = true;
    _bob += dt * 9;
  }

  /// Trapped in wander/sleepwalk: teleport back to a safe open point
  /// in the home village (plaza south of the well, then fallbacks) and
  /// restart the tour. Reports a world gap so bad geometry gets fixed.
  void _wanderRespawn() {
    final home = _tiles.firstWhere((t) => t.self, orElse: () => _tiles.first);
    const candidates = [
      (0.0, 10.0), (0.0, -10.0), (8.0, 10.0), (-8.0, 10.0), (0.0, 0.0),
    ];
    for (final c in candidates) {
      final sx = home.ox + c.$1, sz = home.oz + c.$2;
      if (!_collides(sx, sz)) {
        _x = sx;
        _z = sz;
        break;
      }
    }
    _wanderIdx = 0;
    _wanderWait = 0;
    _wanderStuckT = 0;
    _wanderLastD = double.infinity;
    _wanderSkips = 0;
    _wanderIgnore = null;
    _moving = false;
    _reportGap('wanderer trapped — respawned in ${home.name}',
        finder: 'Wanderer');
  }

  /// Known-maps: record the atlas cell under the player into avatar
  /// prefs — each avatar accumulates the places it has explored.
  double _exploreAcc = 0;
  String? _lastExploreKey;

  /// Node cells already foraged this session — prevents re-debiting
  /// the same resource node on every cell re-entry.
  final Set<String> _exploreHarvested = {};

  /// Home village slug from /village/nodes — sent with forage harvests
  /// so the server credits the right stockpile.
  String? _villageSlug;

  void _recordExplored() {
    String? key;
    String label = '';
    final t = _tileAt(_x, _z);
    if (t != null) {
      key = 'v:${t.gx},${t.gy}';
      label = t.name;
    } else {
      final gx = ((_x + _tileHalf) / _tilePitch).floor();
      final gz = ((_z + _tileHalf) / _tilePitch).floor();
      for (final w in _wild) {
        if (w.gx == gx && w.gy == gz) {
          key = 'w:$gx,$gz';
          label = wildLabel(w.biome);
          break;
        }
      }
    }
    if (key == null || key == _lastExploreKey) return;
    _lastExploreKey = key;
    // Genuinely new ground earns a field-note line in the Journal.
    final raw = VillagePrefs.load()['explored'];
    final isNew = !(raw is Map && raw.containsKey(key));
    VillagePrefs.recordExplored(key, label);
    if (isNew && label.isNotEmpty) {
      _noteFind('Discovered $label');
    }
    // Resource nodes: charting a cell with a harvestable node gathers
    // a modest take into the village stockpiles — explorers forage as
    // they go. Once per cell per session; node stock regrows over
    // time so later visits can draw again.
    final node = _nodes[key.substring(2)];
    if (node != null && _exploreHarvested.add(key.substring(2))) {
      final kind = '${node['kind'] ?? 'goods'}';
      unawaited(api
          .post('/village/nodes/harvest', body: {
            'debits': [
              {'cell': key.substring(2), 'kind': kind, 'amount': 5.0}
            ],
            if (_villageSlug != null) 'village': _villageSlug,
          })
          .then((_) {
        _noteFind('Gathered ${node['name'] ?? kind} while exploring');
      }).catchError((_) {}));
    }
  }

  /// Nudge the player to the nearest collision-free point when the
  /// spawn lands inside geometry (reported as a world gap otherwise).
  void _ensureSpawnClear() {
    if (!_collides(_x, _z)) return;
    for (var ring = 1; ring <= 12; ring++) {
      for (var dz = -ring; dz <= ring; dz++) {
        for (var dx = -ring; dx <= ring; dx++) {
          if (dx.abs() != ring && dz.abs() != ring) continue;
          final cx = _x + dx * 0.8, cz = _z + dz * 0.8;
          if (!_collides(cx, cz)) {
            _x = cx;
            _z = cz;
            return;
          }
        }
      }
    }
  }

  /// Wander-aware collision: identical to [_collides] but skips the
  /// building the avatar is currently visiting (door → inside → out).
  bool _wanderCollides(double x, double z) {
    final ignore = _wanderIgnore;
    const r = 0.35;
    // Nobody wanders into water — villagers give streams and pools
    // a wide berth when routing.
    if (_inWater(x, z)) return true;
    for (var ti = 0; ti < _tiles.length; ti++) {
      final t = _tiles[ti];
      for (var bi = 0; bi < _boxes.length; bi++) {
        if (ignore != null && ti == ignore.$1 && bi == ignore.$2) {
          continue;
        }
        final b = _boxes[bi];
        if (_coreHidden(t, b.id)) continue;
        if (!b.solid || b.y0 > 1.2) continue;
        if ((x - (b.x + t.ox)).abs() < b.w / 2 + r &&
            (z - (b.z + t.oz)).abs() < b.d / 2 + r) {
          return true;
        }
      }
      for (final d in [..._domicilesFor(t), ..._civicFor(t)]) {
        if ((x - (d.x + t.ox)).abs() < d.w / 2 + r &&
            (z - (d.z + t.oz)).abs() < d.d / 2 + r) {
          return true;
        }
      }
    }
    for (final wld in _wild) {
      for (final b in wld.boxes) {
        if (!b.solid || b.y0 > 1.2) continue;
        if ((x - b.x).abs() < b.w / 2 + r &&
            (z - b.z).abs() < b.d / 2 + r) {
          return true;
        }
      }
      for (final o in wld.obstacles) {
        final dx = x - o.$1, dz = z - o.$2;
        final orad = o.$3 + r;
        if (dx * dx + dz * dz < orad * orad) return true;
      }
    }
    return false;
  }

  /// True when [x]/[z] sits inside a solid obstacle's footprint (plus a
  /// small player radius). Only geometry reaching body height blocks —
  /// roofs and sign boards pass over the player.
  bool _collides(double x, double z) {
    const r = 0.35;
    if (_inWater(x, z)) return true;
    for (final t in _tiles) {
      for (final b in _boxes) {
        if (_coreHidden(t, b.id)) continue;
        if (!b.solid || b.y0 > 1.2) continue;
        if ((x - (b.x + t.ox)).abs() < b.w / 2 + r &&
            (z - (b.z + t.oz)).abs() < b.d / 2 + r) {
          return true;
        }
      }
      for (final d in [..._domicilesFor(t), ..._civicFor(t)]) {
        if ((x - (d.x + t.ox)).abs() < d.w / 2 + r &&
            (z - (d.z + t.oz)).abs() < d.d / 2 + r) {
          return true;
        }
      }
    }
    for (final wld in _wild) {
      for (final b in wld.boxes) {
        if (!b.solid || b.y0 > 1.2) continue;
        if ((x - b.x).abs() < b.w / 2 + r &&
            (z - b.z).abs() < b.d / 2 + r) {
          return true;
        }
      }
      for (final o in wld.obstacles) {
        final dx = x - o.$1, dz = z - o.$2;
        final orad = o.$3 + r;
        if (dx * dx + dz * dz < orad * orad) return true;
      }
    }
    return false;
  }

  /// Eye height with a subtle head-bob while walking.
  double get _eye => _eyeHeight + (_moving ? math.sin(_bob) * 0.05 : 0);

  // ------------------------------------------------------------------
  // Render
  // ------------------------------------------------------------------

  void _frame() {
    final ctx = _ctx;
    if (ctx == null) return;
    final t = DateTime.now().millisecondsSinceEpoch / 1000.0;
    final dt = _lastT == 0 ? 0.033 : (t - _lastT).clamp(0.0, 0.1);
    _lastT = t;
    _resize();
    _move(dt);
    final compassDeg = _yaw * 180 / math.pi;
    if ((compassDeg - _lastCompassDeg).abs() > 0.4) {
      _lastCompassDeg = compassDeg;
      _compassNeedle.style.transform = 'rotate(${compassDeg}deg)';
    }
    _poseNpcs(t);
    _poseSquirrels(t);
    _poseWanderers(t);
    _exploreAcc += dt;
    if (_exploreAcc > 0.6) {
      _exploreAcc = 0;
      _recordExplored();
    }

    final w = _canvas.width.toDouble();
    final h = _canvas.height.toDouble();
    if (w <= 0 || h <= 0) return;

    // Camera basis vectors (stored on the instance for the projection
    // helpers): forward (with pitch), right, up = right × forward.
    final cosP = math.cos(_pitch), sinP = math.sin(_pitch);
    final sinY = math.sin(_yaw), cosY = math.cos(_yaw);
    _fx = sinY * cosP;
    _fy = sinP;
    _fz = -cosY * cosP;
    _rx = cosY;
    _rz = sinY;
    _ux = -_rz * _fy;
    _uy = _rz * _fx - _rx * _fz;
    _uz = _rx * _fy;

    // Sky + ground take on the theme of the tile the viewer is standing
    // in — crossing a boundary shifts the light, not just the buildings.
    final viewTheme = _tileAt(_x, _z)?.style ?? theme;
    final horizon =
        (h / 2 + (h / _fov) * math.tan(_pitch)).clamp(h * 0.15, h * 0.9);

    // Aerial-perspective haze: sky-bottom lifted toward pale blue-white.
    final skyBottomRgb = parseHexColor(viewTheme.skyBottom) ?? 0xBFD8E8;
    _hazeRgb = blendRgb(skyBottomRgb, 0xEAF2F8, 0.3);
    _sunWarmRgb = viewTheme.sunWarm;
    _sunCoolRgb = viewTheme.sunCool;
    _sunGlowRgb = viewTheme.sunGlowRgb;

    // Sky gradient + sun.
    final sky = ctx.createLinearGradient(0, 0, 0, horizon);
    sky.addColorStop(0, viewTheme.skyTop);
    sky.addColorStop(1, viewTheme.skyBottom);
    ctx.fillStyle = sky;
    ctx.fillRect(0, 0, w, horizon);
    _drawClouds(ctx, w, h, t, horizon);
    _drawBirds(ctx, w, h, t, horizon);
    // Sun: soft radial glow + hot core, fixed near the horizon.
    final sunX = w * 0.78, sunY = horizon * 0.45;
    final glowR = (h * 0.22).clamp(40.0, 180.0);
    final sunGlow = ctx.createRadialGradient(sunX, sunY, 0, sunX, sunY,
        glowR);
    sunGlow.addColorStop(0, _cssA(_sunGlowRgb, 1.0, 0.55));
    sunGlow.addColorStop(0.35, _cssA(_sunGlowRgb, 1.0, 0.22));
    sunGlow.addColorStop(1, _cssA(_sunGlowRgb, 1.0, 0.0));
    ctx.fillStyle = sunGlow;
    ctx.fillRect(sunX - glowR, sunY - glowR, glowR * 2, glowR * 2);
    _circle(ctx, sunX, sunY, (h * 0.045).clamp(10.0, 42.0),
        _css(_sunGlowRgb));

    // Ground fill + haze toward the horizon.
    final ground = ctx.createLinearGradient(0, horizon, 0, h);
    ground.addColorStop(0, viewTheme.groundTop);
    ground.addColorStop(1, viewTheme.groundBottom);
    ctx.fillStyle = ground;
    ctx.fillRect(0, horizon, w, h - horizon);

    // Horizon haze band — melts the sky/ground seam like real air.
    final haze = ctx.createLinearGradient(
        0, horizon - h * 0.09, 0, horizon + h * 0.12);
    haze.addColorStop(0, _cssA(_hazeRgb, 1.0, 0.0));
    haze.addColorStop(0.55, _cssA(_hazeRgb, 1.0, 0.30));
    haze.addColorStop(1, _cssA(_hazeRgb, 1.0, 0.0));
    ctx.fillStyle = haze;
    ctx.fillRect(0, horizon - h * 0.09, w, h * 0.21);

    // Rural ground fills first so grid lines and dirt tracks paint on top.
    _drawWildGround(ctx, w, h);
    _drawVillageGround(ctx, w, h);
    // Perspective ground grid + dirt paths — grounds the buildings.
    _drawGround(ctx, w, h);
    _drawGroundDetails(ctx, w, h);

    // Build + depth-sort faces (painter's algorithm, far → near). Detail
    // quads (doors/windows) join the same sorted list — drawing them in a
    // separate pass let far buildings' doors paint over nearer walls.
    // Every atlas tile renders the shared village layout, translated to
    // its grid position — walking off one map enters the next village.
    final faces = <_Face>[];
    for (final tile in _tiles) {
      if ((tile.ox - _x).abs() > 140 || (tile.oz - _z).abs() > 140) continue;
      faces.addAll(_facesFor(tile));
    }
    for (final wld in _wild) {
      if ((wld.ox - _x).abs() > 140 || (wld.oz - _z).abs() > 140) continue;
      faces.addAll(wld.faces);
    }
    for (final f in faces) {
      f.depth = _faceDepth(f);
    }
    faces.removeWhere((f) => f.depth < 0.2);
    faces.sort((a, b) => b.depth.compareTo(a.depth));

    for (final f in faces) {
      final pts = <(double, double)>[];
      var ok = true;
      for (final v in f.verts) {
        final p = _project(v, w, h);
        if (p == null) {
          ok = false;
          break;
        }
        pts.add(p);
      }
      if (!ok) continue;
      // Aerial perspective — distant faces dissolve into the haze.
      final fog = _fogFor(f.depth);
      final col = fog > 0.004 ? blendRgb(f.color, _hazeRgb, fog) : f.color;
      if (f.alpha < 0.999) {
        _polyA(ctx, pts, col, f.alpha);
      } else {
        _poly(ctx, pts, col);
      }
      if (f.tex != null) _drawTex(ctx, pts, f.tex, col);
    }

    _drawSmoke(ctx, w, h, t);
    _drawNpcs(ctx, w, h, t);
    _drawWanderers(ctx, w, h, t);
    _drawAvatars(ctx, w, h, t);
    _drawSquirrels(ctx, w, h);
    _drawForageBirds(ctx, w, h);
    _drawGroundObjects(ctx, w, h);
    _drawPerchedBirds(ctx, w, h, t);
    for (final tile in _tiles) {
      if (tile.style.fairyProps) _drawFairyProps(ctx, w, h, t, tile);
    }
    _drawVignette(ctx, w, h);
    _updateHint();
  }

  double _faceDepth(_Face f) {
    var sum = 0.0;
    for (final v in f.verts) {
      final dx = v[0] - _x, dy = v[1] - _eye, dz = v[2] - _z;
      sum += dx * _fx + dy * _fy + dz * _fz;
    }
    return sum / f.verts.length;
  }

  /// Project a world point to screen coords; null when behind the camera.
  (double, double)? _project(List<double> v, double w, double h) {
    final dx = v[0] - _x, dy = v[1] - _eye, dz = v[2] - _z;
    final depth = dx * _fx + dy * _fy + dz * _fz;
    if (depth < 0.15) return null;
    final cx = dx * _rx + dz * _rz;
    final cy = dx * _ux + dy * _uy + dz * _uz;
    final scale = (h / _fov) / depth;
    return (w / 2 + cx * scale, h / 2 - cy * scale);
  }

  /// Draw the ground plane details: a perspective grid plus two dirt
  /// paths crossing at the plaza. Segments are clipped at the near plane.
  void _drawGround(CanvasRenderingContext2D ctx, double w, double h) {
    final b = _atlasBounds;
    // Grid every 4 units across the whole atlas; alpha fades with depth.
    for (var g = b.$1; g <= b.$2; g += 4) {
      _groundSeg(ctx, g, b.$3, g, b.$4, theme.gridRgb, 0.30, w, h, 1);
      _groundSeg(ctx, b.$1, g, b.$2, g, theme.gridRgb, 0.30, w, h, 1);
    }
    // Dirt streets along each village's plan — a single curving main
    // lane through the plaza, plus a cross street once the settlement
    // has outgrown eight buildings. Each tile uses its own theme's
    // path color; lanes run past the tile edge into the countryside.
    for (final t in _tiles) {
      final prgb = t.style.pathRgb;
      for (final line in _streetPlan(t)) {
        for (var i = 1; i < line.length; i++) {
          _groundSeg(ctx, t.ox + line[i - 1].$1, t.oz + line[i - 1].$2,
              t.ox + line[i].$1, t.oz + line[i].$2, prgb, 0.45, w, h, 7);
        }
      }
      // Rural tracks on neighboring wild tiles share the same dirt.
      for (final wld in _wild) {
        for (final p in wld.paths) {
          _groundSeg(ctx, p.$1, p.$2, p.$3, p.$4, prgb, 0.4, w, h, 7);
        }
      }
    }
    // Inter-village trade roads — winding curves between atlas cells.
    // The built prefix reads solid; the unbuilt remainder stays faint
    // so a road under construction shows where it's heading.
    for (final road in _roads) {
      final curve = _roadCurve(road);
      if (curve.length < 2) continue;
      final prog =
          ((road['progress'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0);
      final doneIdx = (prog * (curve.length - 1)).round();
      for (var i = 1; i < curve.length; i++) {
        final ax = curve[i - 1].$1, az = curve[i - 1].$2;
        final bx = curve[i].$1, bz = curve[i].$2;
        final built = i <= doneIdx;
        // Bridge decks: where the route crosses water the road rides
        // a wooden span — wider plank deck plus two rail lines.
        final wet = _roadCellWater((ax + bx) / 2, (az + bz) / 2);
        if (wet) {
          final alpha = built ? 0.6 : 0.15;
          _groundSeg(ctx, ax, az, bx, bz, 0x8A6238, alpha, w, h, 8.5);
          final dx = bx - ax, dz = bz - az;
          final len = math.sqrt(dx * dx + dz * dz);
          if (len > 0.01) {
            final nx = -dz / len * 1.6, nz = dx / len * 1.6;
            _groundSeg(ctx, ax + nx, az + nz, bx + nx, bz + nz,
                0x5E4028, alpha * 0.9, w, h, 0.9);
            _groundSeg(ctx, ax - nx, az - nz, bx - nx, bz - nz,
                0x5E4028, alpha * 0.9, w, h, 0.9);
          }
        }
        _groundSeg(ctx, ax, az, bx, bz, theme.pathRgb,
            built ? 0.5 : 0.13, w, h, 6);
      }
    }
    _drawSteppingStones(ctx, w, h);
  }

  /// Ground-fill quads for rural tiles — biome-colored terrain that
  /// replaces the flat gradient wherever countryside is visible.
  void _drawWildGround(
      CanvasRenderingContext2D ctx, double w, double h) {
    const n = _wildSubN;
    const half = 22.0, step = 44.0 / n;
    for (final wld in _wild) {
      if ((wld.ox - _x).abs() > 160 || (wld.oz - _z).abs() > 160) continue;
      // 3×3 sub-cell plots — glades, thickets and tint jitter break
      // the flat biome fill into readable terrain patches.
      for (var sz = 0; sz < n; sz++) {
        for (var sx = 0; sx < n; sx++) {
          final x0 = wld.ox - half + sx * step;
          final z0 = wld.oz - half + sz * step;
          final pts = <(double, double)>[];
          var ok = true;
          for (final v in [
            [x0, 0.02, z0],
            [x0 + step, 0.02, z0],
            [x0 + step, 0.02, z0 + step],
            [x0, 0.02, z0 + step],
          ]) {
            final p = _project(v, w, h);
            if (p == null) {
              ok = false;
              break;
            }
            pts.add(p);
          }
          if (ok) {
            var col = _wildSubColor(wld, sx, sz);
            final fog = _fogFor(_depthAt(
                x0 + step / 2, 0.02, z0 + step / 2));
            if (fog > 0.004) col = blendRgb(col, _hazeRgb, fog);
            _poly(ctx, pts, col);
          }
        }
      }
    }
  }

  /// Village-tile ground quads — each settlement's themed ground lifted
  /// toward the hub terrain/biome color under it, with a radial feather
  /// at the rim so villages sit in the landscape rather than floating
  /// on a flat themed fill.
  void _drawVillageGround(
      CanvasRenderingContext2D ctx, double w, double h) {
    final occupied = {for (final t in _tiles) '${t.gx},${t.gy}'};
    for (final t in _tiles) {
      if ((t.ox - _x).abs() > 160 || (t.oz - _z).abs() > 160) continue;
      // Underlying terrain biome for this cell — hub terrain wins,
      // seeded local biome is the fallback (same rule as /map).
      final terr = _terrain['${t.gx},${t.gy}'];
      final bio = terr != null
          ? (terrainToBiome(terr) ?? wildBiomeAt(t.gx, t.gy, occupied))
          : wildBiomeAt(t.gx, t.gy, occupied);
      final edge = bio == null ? null : wildGroundColor(bio);
      final pts = <(double, double)>[];
      var ok = true;
      for (final v in [
        [t.ox - 22.0, 0.02, t.oz - 22.0],
        [t.ox + 22.0, 0.02, t.oz - 22.0],
        [t.ox + 22.0, 0.02, t.oz + 22.0],
        [t.ox - 22.0, 0.02, t.oz + 22.0],
      ]) {
        final p = _project(v, w, h);
        if (p == null) {
          ok = false;
          break;
        }
        pts.add(p);
      }
      if (!ok) continue;
      // Flat base: theme ground lifted 35% toward the terrain color.
      var base = parseHexColor(t.style.groundTop) ?? t.style.gridRgb;
      if (edge != null) base = blendRgb(base, edge, 0.35);
      // Hunger dulls the village green toward dust — visible want on
      // any tile whose reported vitals are running low.
      final stress = _tileStress(t);
      if (stress > 0) base = blendRgb(base, 0x8A7F6A, stress * 0.45);
      // 3×3 sub-cell plots — packed-earth plaza at the center, yard
      // tint jitter in the surrounding plots (same scheme as wilds).
      const n = _wildSubN;
      const half = 22.0, step = 44.0 / n;
      for (var sz = 0; sz < n; sz++) {
        for (var sx = 0; sx < n; sx++) {
          final x0 = t.ox - half + sx * step;
          final z0 = t.oz - half + sz * step;
          final spts = <(double, double)>[];
          var sok = true;
          for (final v in [
            [x0, 0.02, z0],
            [x0 + step, 0.02, z0],
            [x0 + step, 0.02, z0 + step],
            [x0, 0.02, z0 + step],
          ]) {
            final p = _project(v, w, h);
            if (p == null) {
              sok = false;
              break;
            }
            spts.add(p);
          }
          if (sok) {
            var col = _tileSubColor(t, base, sx, sz);
            final fog = _fogFor(
                _depthAt(x0 + step / 2, 0.02, z0 + step / 2));
            if (fog > 0.004) col = blendRgb(col, _hazeRgb, fog);
            _poly(ctx, spts, col);
          }
        }
      }
      if (edge == null) continue;
      // Feather: clip to the quad and radial-gradient the rim into the
      // terrain color, matching the /map cell-edge blend.
      var minX = pts[0].$1, maxX = pts[0].$1;
      var minY = pts[0].$2, maxY = pts[0].$2;
      var cx = 0.0, cy = 0.0, rad = 0.0;
      for (final p in pts) {
        cx += p.$1;
        cy += p.$2;
        if (p.$1 < minX) minX = p.$1;
        if (p.$1 > maxX) maxX = p.$1;
        if (p.$2 < minY) minY = p.$2;
        if (p.$2 > maxY) maxY = p.$2;
      }
      cx /= pts.length;
      cy /= pts.length;
      for (final p in pts) {
        final d =
            math.sqrt(math.pow(p.$1 - cx, 2) + math.pow(p.$2 - cy, 2));
        if (d > rad) rad = d;
      }
      ctx.save();
      ctx.beginPath();
      ctx.moveTo(pts[0].$1, pts[0].$2);
      for (var i = 1; i < pts.length; i++) {
        ctx.lineTo(pts[i].$1, pts[i].$2);
      }
      ctx.closePath();
      ctx.clip();
      final g = ctx.createRadialGradient(cx, cy, rad * 0.3, cx, cy,
          rad * 1.05);
      g.addColorStop(0, _cssA(edge, 1.0, 0.0));
      g.addColorStop(1, _cssA(edge, 1.0, 0.55));
      ctx.fillStyle = g;
      ctx.fillRect(minX, minY, maxX - minX, maxY - minY);
      ctx.restore();
    }
  }

  /// Flat stones spaced along the street-plan lanes — sells the
  /// walkway. Follows each street's curve, alternating sides.
  void _drawSteppingStones(CanvasRenderingContext2D ctx, double w, double h) {
    for (final t in _tiles) {
      for (final line in _streetPlan(t)) {
        var dist = 0.0, nextStone = 1.6;
        var side = 1.0;
        var px = line.first.$1, pz = line.first.$2;
        for (var i = 1; i < line.length; i++) {
          final q = line[i];
          final dx = q.$1 - px, dz = q.$2 - pz;
          final l = math.sqrt(dx * dx + dz * dz);
          if (l < 0.01) {
            px = q.$1;
            pz = q.$2;
            continue;
          }
          final tx = dx / l, tz = dz / l;
          while (dist + l >= nextStone) {
            final f = (nextStone - dist) / l;
            final sx = px + dx * f, sz = pz + dz * f;
            _stone(ctx, t.ox + sx - tz * side * 0.9,
                t.oz + sz + tx * side * 0.9, w, h, t.style);
            side = -side;
            nextStone += 3.3;
          }
          dist += l;
          px = q.$1;
          pz = q.$2;
        }
      }
    }
  }

  /// World-space polyline for an inter-village trade road: a cubic
  /// curve between the two atlas-cell centers with seeded perpendicular
  /// bows, so roads wind across the countryside instead of ruling
  /// straight lines. Cached per endpoint pair — deterministic on
  /// every client.
  final Map<String, List<(double, double)>> _roadCurveCache = {};

  List<(double, double)> _roadCurve(Map<String, dynamic> road) {
    final ra = (road['a'] as Map?)?.cast<String, dynamic>() ?? {};
    final rb = (road['b'] as Map?)?.cast<String, dynamic>() ?? {};
    final ax = (ra['x'] as num?)?.toInt(), ay = (ra['y'] as num?)?.toInt();
    final bx = (rb['x'] as num?)?.toInt(), by = (rb['y'] as num?)?.toInt();
    if (ax == null || ay == null || bx == null || by == null) {
      return const [];
    }
    return _roadCurveCache.putIfAbsent('$ax,$ay>$bx,$by', () {
      final x1 = ax * _tilePitch, z1 = ay * _tilePitch;
      final x2 = bx * _tilePitch, z2 = by * _tilePitch;
      final dx = x2 - x1, dz = z2 - z1;
      final dist = math.sqrt(dx * dx + dz * dz);
      if (dist < 1) return [(x1, z1)];
      final ux = dx / dist, uz = dz / dist;
      final vx = -uz, vz = ux;
      final bow = math.min(15.0, dist * 0.2);
      final rsalt = (bx * 31 + by) * 100;
      final o1 =
          (((wildHash(ax, ay, rsalt + 71) % 2000) / 1000.0) - 1.0) * bow;
      final o2 =
          (((wildHash(ax, ay, rsalt + 72) % 2000) / 1000.0) - 1.0) * bow;
      // Cubic bezier: P0 → C1 → C2 → P3, controls pushed off the
      // straight line on alternating sides for a lazy S-wind.
      final c1x = x1 + ux * dist / 3 + vx * o1;
      final c1z = z1 + uz * dist / 3 + vz * o1;
      final c2x = x2 - ux * dist / 3 + vx * o2;
      final c2z = z2 - uz * dist / 3 + vz * o2;
      final pts = <(double, double)>[];
      for (var i = 0; i <= 14; i++) {
        final s = i / 14.0, m = 1 - s;
        pts.add((
          m * m * m * x1 +
              3 * m * m * s * c1x +
              3 * m * s * s * c2x +
              s * s * s * x2,
          m * m * m * z1 +
              3 * m * m * s * c1z +
              3 * m * s * s * c2z +
              s * s * s * z2,
        ));
      }
      return pts;
    });
  }

  void _stone(CanvasRenderingContext2D ctx, double x, double z, double w,
      double h, VillageTheme th) {
    final p = _project([x, 0.04, z], w, h);
    if (p == null) return;
    final dx = x - _x, dz = z - _z;
    final depth = math.sqrt(dx * dx + dz * dz).clamp(0.5, 60);
    final fade = (1.0 - depth / 70.0).clamp(0.0, 1.0);
    if (fade <= 0.05) return;
    final r = ((h / _fov) / depth * 0.32).clamp(1.5, 7.0);
    _ellipse(ctx, p.$1, p.$2, r * 1.3, r * 0.5,
        _cssA(th.stoneRgb, 1.0, 0.75 * fade));
  }

  /// Project a ground-plane (y=0) segment with near-plane clipping.
  /// [rgb] is 0xRRGGBB; [alpha] fades toward the horizon.
  /// House-level lot address for a building at tile-local [x],[z]:
  /// the atlas cell plus an 8×8 sub-cell index (5.5 world units per
  /// lot — about a cottage footprint). Stable across clients because
  /// placement is deterministic.
  static String _lotId(int gx, int gy, double x, double z) {
    int lot(double v) => (((v + 22) / 5.5).floor()).clamp(0, 7);
    return '$gx,$gy.${lot(x)}.${lot(z)}';
  }

  /// Whether a world position sits on water terrain — hub terrain
  /// wins, wild-tile biome is the fallback (same rule as terrain
  /// rendering). Used to lay bridge decks along trade roads.
  bool _roadCellWater(double x, double z) {
    final gx = ((x + 22) / _tilePitch).floor();
    final gz = ((z + 22) / _tilePitch).floor();
    final terr = _terrain['$gx,$gz'];
    if (terr != null) return terr == 'river' || terr == 'marsh';
    for (final wld in _wild) {
      if (wld.gx == gx && wld.gy == gz) {
        return wld.biome == 'river' || wld.biome == 'swamp';
      }
    }
    return false;
  }

  void _groundSeg(CanvasRenderingContext2D ctx, double ax, double az,
      double bx, double bz, int rgb, double alpha, double w, double h,
      double width) {
    // View-space coords for each endpoint.
    (double, double, double) view(double x, double z) {
      final dx = x - _x, dy = -_eye, dz = z - _z;
      return (
        dx * _rx + dz * _rz, // cx
        dx * _ux + dy * _uy + dz * _uz, // cy
        dx * _fx + dy * _fy + dz * _fz, // depth
      );
    }

    var a = view(ax, az);
    var b = view(bx, bz);
    if (a.$3 < 0.15 && b.$3 < 0.15) return;
    if (a.$3 < 0.15 || b.$3 < 0.15) {
      // Clip the segment at the near plane — the crossing point is the
      // same regardless of which endpoint is behind.
      final t = (0.15 - a.$3) / (b.$3 - a.$3);
      final clip = (
        a.$1 + (b.$1 - a.$1) * t,
        a.$2 + (b.$2 - a.$2) * t,
        0.15,
      );
      if (a.$3 < 0.15) {
        a = clip;
      } else {
        b = clip;
      }
    }

    (double, double) project((double, double, double) v) {
      final scale = (h / _fov) / v.$3;
      return (w / 2 + v.$1 * scale, h / 2 - v.$2 * scale);
    }

    final pa = project(a);
    final pb = project(b);
    // Fade with distance so the grid melts into the horizon haze.
    final depth = (a.$3 + b.$3) / 2;
    final fade = (1.0 - depth / 70.0).clamp(0.0, 1.0);
    if (fade <= 0.01) return;
    final cr = (rgb >> 16) & 0xff, cg = (rgb >> 8) & 0xff, cb = rgb & 0xff;
    ctx.beginPath();
    ctx.moveTo(pa.$1, pa.$2);
    ctx.lineTo(pb.$1, pb.$2);
    ctx.strokeStyle = 'rgba($cr,$cg,$cb,${(alpha * fade).toStringAsFixed(2)})'.toJS;
    ctx.lineWidth = width;
    ctx.stroke();
  }

  /// Construction-site dressing for a civic building whose workers
  /// haven't finished it: a concrete pad, scaffold poles at the
  /// corners, and material piles. Non-solid — the building's own
  /// footprint still blocks movement via [_civicFor].
  /// Construction site rendered in stages as worker progress climbs:
  /// 0–0.4 bare site (pad, poles, materials, crew tent), 0.4–0.75
  /// timber frame with walls rising, 0.75+ full walls and roof.
  void _siteFaces(_Box b, List<_Face> out, List<_Face> details,
      VillageTheme th, double progress) {
    void prop(String id, double x, double z, double w, double d,
        double h, int color,
        {double y0 = 0.0}) {
      _boxFaces(
          _Box(id, '', x, z, w, d, h, color,
              detailed: false, solid: false, y0: y0),
          out,
          details,
          th);
    }

    // Poured foundation slightly larger than the footprint.
    prop('site_pad', b.x, b.z, b.w + 0.7, b.d + 0.7, 0.16, 0x9C978C);
    // Scaffold poles at the corners.
    final px = b.w / 2 - 0.15, pz = b.d / 2 - 0.15;
    for (final sx in [-1.0, 1.0]) {
      for (final sz in [-1.0, 1.0]) {
        prop('site_pole', b.x + sx * px, b.z + sz * pz, 0.16, 0.16,
            2.3, 0x7A5C3E);
      }
    }
    // Material piles: lumber, stone, and a crate stack — deterministic
    // offsets inside the pad.
    prop('site_lumber', b.x - b.w * 0.22, b.z + b.d * 0.18, 1.1, 0.5,
        0.45, 0xB08A5A);
    prop('site_stone', b.x + b.w * 0.24, b.z + b.d * 0.16, 0.7, 0.6,
        0.35, 0x8E8E96);
    prop('site_crate', b.x + b.w * 0.05, b.z - b.d * 0.26, 0.55, 0.55,
        0.55, 0x8A6A45);
    // Crew tent pitched beside the pad — builders camp on site until
    // the village has cottages to house them.
    _coneFaces(b.x - b.w / 2 - 1.2, b.z + b.d / 4, 0, 1.5, 1.0,
        0xC8B08A, out,
        sides: 3);

    final p = progress.clamp(0.0, 1.0);
    if (p < 0.4) return;

    // Stage 1+: timber frame — plate beams tie the poles at wall top.
    const plateY = 2.2;
    prop('site_beam_s', b.x, b.z + pz, b.w + 0.3, 0.18, 0.18,
        0x8A6A45, y0: plateY);
    prop('site_beam_n', b.x, b.z - pz, b.w + 0.3, 0.18, 0.18,
        0x8A6A45, y0: plateY);
    prop('site_beam_e', b.x + px, b.z, 0.18, b.d + 0.3, 0.18,
        0x8A6A45, y0: plateY);
    prop('site_beam_w', b.x - px, b.z, 0.18, b.d + 0.3, 0.18,
        0x8A6A45, y0: plateY);

    // Walls rise through 0.4→0.75, then stand full height.
    final wallMax = math.min(b.h * 0.72, 2.4);
    final wallH =
        wallMax * ((p - 0.4) / 0.35).clamp(0.0, 1.0);
    if (wallH <= 0.05) return;
    const plaster = 0xD9CDB8;
    const wt = 0.14;
    prop('site_wall_s', b.x, b.z + b.d / 2 - wt / 2, b.w, wt,
        wallH, plaster);
    prop('site_wall_n', b.x, b.z - b.d / 2 + wt / 2, b.w, wt,
        wallH, plaster);
    prop('site_wall_e', b.x + b.w / 2 - wt / 2, b.z, wt, b.d,
        wallH, plaster);
    prop('site_wall_w', b.x - b.w / 2 + wt / 2, b.z, wt, b.d,
        wallH, plaster);
    // Corner studs.
    for (final sx in [-1.0, 1.0]) {
      for (final sz in [-1.0, 1.0]) {
        prop('site_stud',
            b.x + sx * (b.w / 2 - wt / 2 - 0.06),
            b.z + sz * (b.d / 2 - wt / 2 - 0.06),
            0.12, 0.12, wallH, 0x7A5C3E);
      }
    }
    if (p < 0.75) return;

    // Stage 2+: roof goes on — hip cone matching the finished
    // building's silhouette, growing in over the last stretch.
    final base = th.buildings[b.id] ?? b.color;
    final roof = _shade(base, 1.45);
    final grow = ((p - 0.75) / 0.25).clamp(0.3, 1.0);
    _coneFaces(
        b.x, b.z, wallMax + 0.05,
        wallMax + 0.05 + math.min(1.2, b.h * 0.4) * grow,
        math.max(b.w, b.d) * 0.62 * (0.6 + 0.4 * grow), roof, out,
        sides: 4, tex: 'shingle');
  }

  void _boxFaces(_Box b, List<_Face> out, List<_Face> details,
      VillageTheme th) {
    final x0 = b.x - b.w / 2, x1 = b.x + b.w / 2;
    final z0 = b.z - b.d / 2, z1 = b.z + b.d / 2;
    final y0 = b.y0;
    final y1 = b.y0 + b.h;
    final base = th.buildings[b.id] ?? b.color;
    if (b.shape == 'cylinder') {
      _cylinderFaces(b.x, b.z, y0, y1, math.min(b.w, b.d) / 2, base, out,
          tex: 'wood');
      return;
    }
    // Texture per structure: brick chimney, stone well, wood fences and
    // trunks, plaster+timber on inhabited buildings.
    final String? wallTex = switch (b.id) {
      'chimney' => 'brick',
      'well' => 'stone',
      _ when b.id.startsWith('fence') => 'wood',
      _ when b.id.startsWith('tree') => 'wood',
      _ when b.id.endsWith('_b') => 'sign',
      _ when b.detailed => 'plaster',
      _ => null,
    };
    // Contact shadow — a soft skirt cast opposite the sun grounds the
    // building on its lot. Only finished buildings cast one.
    if (b.detailed && b.y0 <= 0.01) {
      final len = (b.h * 0.3).clamp(0.5, 2.0);
      final hl = math.sqrt(_sunX * _sunX + _sunZ * _sunZ);
      final ox = -_sunX / hl * len, oz = -_sunZ / hl * len;
      const sy = 0.015;
      for (final e in [
        [x0, z0, x1, z0],
        [x1, z0, x1, z1],
        [x1, z1, x0, z1],
        [x0, z1, x0, z0],
      ]) {
        out.add(_Face([
          [e[0], sy, e[1]],
          [e[2], sy, e[3]],
          [e[2] + ox, sy, e[3] + oz],
          [e[0] + ox, sy, e[1] + oz],
        ], 0x14181C, alpha: 0.16));
      }
    }
    out.add(_Face([
      [x0, y0, z0], [x1, y0, z0], [x1, y1, z0], [x0, y1, z0]
    ], _lit(base, 0, 0, -1), tex: wallTex)); // north
    out.add(_Face([
      [x1, y0, z0], [x1, y0, z1], [x1, y1, z1], [x1, y1, z0]
    ], _lit(base, 1, 0, 0), tex: wallTex)); // east
    out.add(_Face([
      [x1, y0, z1], [x0, y0, z1], [x0, y1, z1], [x1, y1, z1]
    ], _lit(base, 0, 0, 1), tex: wallTex)); // south
    out.add(_Face([
      [x0, y0, z1], [x0, y0, z0], [x0, y1, z0], [x0, y1, z1]
    ], _lit(base, -1, 0, 0), tex: wallTex)); // west

    if (!b.detailed) return;

    // Stone foundation — a masonry skirting around the base of every
    // inhabited building, proud of the plaster walls.
    const foundH = 0.42;
    final stoneBase = _shade(0x9A9484, 0.9);
    for (final e in [
      [x0 - 0.04, z0 - 0.04, x1 + 0.04, z0 - 0.04], // north
      [x1 + 0.04, z0 - 0.04, x1 + 0.04, z1 + 0.04], // east
      [x1 + 0.04, z1 + 0.04, x0 - 0.04, z1 + 0.04], // south
      [x0 - 0.04, z1 + 0.04, x0 - 0.04, z0 - 0.04], // west
    ]) {
      out.add(_Face([
        [e[0], y0, e[1]],
        [e[2], y0, e[3]],
        [e[2], y0 + foundH, e[3]],
        [e[0], y0 + foundH, e[1]],
      ], stoneBase, tex: 'stone'));
    }

    final roof = _shade(base, 1.55);
    // Crystal-spire villages roof every detailed building as a spire.
    final shape = th.crystalSpires ? 'spire' : b.shape;
    if (shape == 'hip') {
      // Pyramid roof with an eave skirt — the flared base reads as
      // the roof's overhang shadow line.
      _coneFaces(b.x, b.z, y1, y1 + 0.22, math.max(b.w, b.d) * 0.62 + 0.42,
          _shade(roof, 0.62), out, sides: 4, tex: 'shingle');
      _coneFaces(b.x, b.z, y1 + 0.2, y1 + math.min(1.3, b.h * 0.5) * b.roofScale,
          math.max(b.w, b.d) * 0.62, roof, out,
          sides: 4, tex: 'shingle');
    } else if (shape == 'spire') {
      // Tall cone — guild hall tower silhouette, same eave skirt.
      _coneFaces(b.x, b.z, y1, y1 + 0.24, math.min(b.w, b.d) * 0.55 + 0.4,
          _shade(roof, 0.6), out, tex: 'shingle');
      _coneFaces(b.x, b.z, y1 + 0.22, y1 + math.min(2.4, b.h * 0.7) * b.roofScale,
          math.min(b.w, b.d) * 0.55, roof, out, tex: 'shingle');
    } else {
      _gableRoof(b, x0, x1, z0, z1, y1, (z0 + z1) / 2, roof, out);
    }

    // Door on the south wall + windows on east/west walls. Detail quads
    // sit a hair proud of the wall so they read as applied surfaces.
    const eps = 0.03;
    final doorW = math.min(0.9, b.w * 0.3);
    final doorH = math.min(1.7, y1 * 0.7);
    // Door frame — two posts and a lintel in dark timber around the
    // plank door, plus a brass knob.
    final frameC = 0x5A3E22;
    for (final fx in [b.x - doorW / 2 - 0.09, b.x + doorW / 2 + 0.01]) {
      details.add(_Face([
        [fx, 0, z1 + eps],
        [fx + 0.08, 0, z1 + eps],
        [fx + 0.08, doorH + 0.12, z1 + eps],
        [fx, doorH + 0.12, z1 + eps],
      ], frameC, tex: 'wood'));
    }
    details.add(_Face([
      [b.x - doorW / 2 - 0.1, doorH + 0.04, z1 + eps],
      [b.x + doorW / 2 + 0.1, doorH + 0.04, z1 + eps],
      [b.x + doorW / 2 + 0.1, doorH + 0.14, z1 + eps],
      [b.x - doorW / 2 - 0.1, doorH + 0.14, z1 + eps],
    ], frameC, tex: 'wood'));
    details.add(_Face([
      [b.x - doorW / 2, 0, z1 + eps],
      [b.x + doorW / 2, 0, z1 + eps],
      [b.x + doorW / 2, doorH, z1 + eps],
      [b.x - doorW / 2, doorH, z1 + eps],
    ], 0x4A2E1A, tex: 'plank'));
    // Door knob.
    details.add(_Face([
      [b.x + doorW / 2 - 0.12, doorH * 0.48, z1 + eps + 0.02],
      [b.x + doorW / 2 - 0.04, doorH * 0.48, z1 + eps + 0.02],
      [b.x + doorW / 2 - 0.04, doorH * 0.56, z1 + eps + 0.02],
      [b.x + doorW / 2 - 0.12, doorH * 0.56, z1 + eps + 0.02],
    ], 0xC8A83A));
    // Stone step at the door threshold.
    final stepW = doorW + 0.35;
    out.add(_Face([
      [b.x - stepW / 2, 0.12, z1 + 0.02],
      [b.x + stepW / 2, 0.12, z1 + 0.02],
      [b.x + stepW / 2, 0.12, z1 + 0.34],
      [b.x - stepW / 2, 0.12, z1 + 0.34],
    ], 0xB8AC8C, tex: 'stone'));
    out.add(_Face([
      [b.x - stepW / 2, 0, z1 + 0.34],
      [b.x + stepW / 2, 0, z1 + 0.34],
      [b.x + stepW / 2, 0.12, z1 + 0.34],
      [b.x - stepW / 2, 0.12, z1 + 0.34],
    ], _shade(0xB8AC8C, 0.75)));
    final winY = y1 * 0.55;
    final winS = math.min(0.7, b.h * 0.25);
    for (final wx in [x0 - eps, x1 + eps]) {
      details.add(_Face([
        [wx, winY - winS / 2, z0 + b.d * 0.2],
        [wx, winY - winS / 2, z1 - b.d * 0.2],
        [wx, winY + winS / 2, z1 - b.d * 0.2],
        [wx, winY + winS / 2, z0 + b.d * 0.2],
      ], 0xBFE3F5, tex: 'window'));
      // Sill ledge under the window — protrudes off the wall and
      // runs wider than the glass.
      final outDir = wx == x0 - eps ? -0.09 : 0.09;
      final sillY = winY - winS / 2 - 0.08;
      details.add(_Face([
        [wx + outDir, sillY, z0 + b.d * 0.14],
        [wx + outDir, sillY, z1 - b.d * 0.14],
        [wx, sillY + 0.07, z1 - b.d * 0.14],
        [wx, sillY + 0.07, z0 + b.d * 0.14],
      ], 0xE8E0CC, tex: 'stone'));
      // Flower box tucked under the sill.
      final boxY = winY - winS / 2 - 0.28;
      details.add(_Face([
        [wx, boxY, z0 + b.d * 0.15],
        [wx, boxY, z1 - b.d * 0.15],
        [wx, boxY + 0.26, z1 - b.d * 0.15],
        [wx, boxY + 0.26, z0 + b.d * 0.15],
      ], 0xE88AB0, tex: 'flowers'));
    }
  }

  /// Gable roof: two sloped quads + triangular gables at each end,
  /// with eave overhang, fascia boards and a ridge cap. Face normals
  /// feed [_lit] so the slopes respond to the sun.
  void _gableRoof(_Box b, double x0, double x1, double z0, double z1,
      double y1, double zm, int roof, List<_Face> out) {
    // Overhang — eaves project past the walls on all sides.
    const ov = 0.34;
    final ex0 = x0 - ov, ex1 = x1 + ov;
    final ez0 = z0 - ov, ez1 = z1 + ov;
    final yr = y1 + math.min(1.4, b.h * 0.45) * b.roofScale;
    final rise = yr - y1;
    // Slope normals: (0, ±run, ±rise) normalized — run is half-depth.
    final runS = ez1 - zm, runN = zm - ez0;
    final slS = math.sqrt(runS * runS + rise * rise);
    final slN = math.sqrt(runN * runN + rise * rise);
    out.add(_Face([
      [ex0, y1, ez1], [ex1, y1, ez1], [ex1, yr, zm], [ex0, yr, zm]
    ], _lit(roof, 0, runS / slS, rise / slS), tex: 'shingle')); // south
    out.add(_Face([
      [ex1, y1, ez0], [ex0, y1, ez0], [ex0, yr, zm], [ex1, yr, zm]
    ], _lit(roof, 0, runN / slN, -rise / slN), tex: 'shingle')); // north
    out.add(_Face([
      [ex0, y1, ez0], [ex0, y1, ez1], [ex0, yr, zm]
    ], _lit(roof, -1, 0, 0), tex: 'shingle')); // west gable
    out.add(_Face([
      [ex1, y1, ez1], [ex1, y1, ez0], [ex1, yr, zm]
    ], _lit(roof, 1, 0, 0), tex: 'shingle')); // east gable

    // Fascia — the vertical board closing each eave edge.
    final fascia = _shade(roof, 0.55);
    for (final ez in [ez0, ez1]) {
      final yEdge = y1 + 0.02;
      out.add(_Face([
        [ex0, yEdge - 0.22, ez], [ex1, yEdge - 0.22, ez],
        [ex1, yEdge, ez], [ex0, yEdge, ez],
      ], fascia));
    }
    // Ridge cap — a rounded-ish cap along the peak.
    final cap = _shade(roof, 0.45);
    out.add(_Face([
      [ex0, yr + 0.02, zm - 0.1], [ex1, yr + 0.02, zm - 0.1],
      [ex1, yr + 0.02, zm + 0.1], [ex0, yr + 0.02, zm + 0.1],
    ], cap));
    out.add(_Face([
      [ex0, yr + 0.1, zm - 0.1], [ex0, yr + 0.1, zm + 0.1],
      [ex0, yr + 0.02, zm + 0.1], [ex0, yr + 0.02, zm - 0.1],
    ], _shade(cap, 0.8)));
    out.add(_Face([
      [ex1, yr + 0.1, zm + 0.1], [ex1, yr + 0.1, zm - 0.1],
      [ex1, yr + 0.02, zm - 0.1], [ex1, yr + 0.02, zm + 0.1],
    ], _shade(cap, 0.8)));
    // Bargeboards — thin trim along the gable-end rake edges.
    final trim = _shade(roof, 0.7);
    for (final ex in [ex0, ex1]) {
      for (final zs in [ez0 < zm ? ez0 : ez1, ez0 < zm ? ez1 : ez0]) {
        // Sloped rake from eave to ridge at each gable end.
        final ze = zs, zr = zm;
        final yE = y1, yR = yr;
        out.add(_Face([
          [ex, yE, ze], [ex + (ex == ex0 ? -0.05 : 0.05), yE, ze],
          [ex + (ex == ex0 ? -0.05 : 0.05), yR, zr],
          [ex, yR, zr],
        ], trim));
      }
    }
  }

  /// Fairy tree species — distinct silhouettes per kind.
  void _treeFaces(String kind, double cx, double cz, int leaf,
      List<_Face> out) {
    switch (kind) {
      case 'spruce':
        // Three tight tiers, darkest at the bottom. First tier dips
        // below the trunk top so the skirt edge meets the trunk.
        _coneFaces(cx, cz, 2.2, 3.7, 1.35, _shade(leaf, 0.75), out);
        _coneFaces(cx, cz, 3.2, 4.5, 1.0, _shade(leaf, 0.9), out);
        _coneFaces(cx, cz, 3.9, 5.3, 0.65, leaf, out);
      case 'maple':
        // Broad flat dome — two overlapping canopies, base sunk into
        // the trunk top so nothing floats.
        _coneFaces(cx, cz, 2.2, 3.9, 1.8, leaf, out, sides: 7);
        _coneFaces(cx + 0.4, cz - 0.3, 2.9, 4.2, 1.1, _shade(leaf, 1.1),
            out, sides: 7);
      case 'oak':
        // Big rounded crown with a side lobe, likewise grounded.
        _coneFaces(cx, cz, 2.2, 4.3, 1.9, leaf, out, sides: 7);
        _coneFaces(cx - 0.5, cz + 0.4, 3.0, 4.4, 1.2, _shade(leaf, 1.1),
            out, sides: 7);
      case 'fern':
        // Low flat frond fan.
        _coneFaces(cx, cz, 0.4, 1.4, 1.5, _shade(leaf, 1.15), out,
            sides: 7);
      case 'spiral':
        // Shrub stacked in a spiral — each tier offset around center.
        // First tier starts inside the stubby shrub trunk.
        _coneFaces(cx, cz, 0.9, 1.8, 0.85, leaf, out);
        _coneFaces(cx + 0.35, cz, 1.6, 2.5, 0.7, _shade(leaf, 1.1), out);
        _coneFaces(cx - 0.3, cz + 0.25, 2.3, 3.1, 0.55, _shade(leaf, 0.9),
            out);
      default: // 'pine'
        _coneFaces(cx, cz, 2.2, 4.0, 1.4, leaf, out);
        _coneFaces(cx, cz, 3.4, 5.0, 0.9, _shade(leaf, 1.15), out);
    }
    // Leader pole: cones are open shells, so without a core the canopy
    // reads as a skirt hovering over the trunk. A thin pole up into the
    // foliage ties trunk to crown.
    if (kind != 'fern' && kind != 'spiral') {
      _cylinderFaces(cx, cz, 1.6, 3.5, 0.16, 0x6B4A2A, out, sides: 5);
    }
  }

  /// Thin branch quads reaching from the trunk into the canopy — gives
  /// the trees readable structure instead of floating foliage.
  void _branchFaces(double cx, double cz, List<_Face> out) {
    const wood = 0x6B4A2A;
    // (angle, attach height, reach) — deterministic per tree index is
    // unnecessary; all trees share the same branch layout.
    const specs = [
      (0.6, 2.0, 0.9),
      (2.5, 2.3, 1.1),
      (4.4, 2.1, 0.8),
    ];
    for (final s in specs) {
      final a = s.$1, y = s.$2, len = s.$3;
      final dx = math.cos(a) * len, dz = math.sin(a) * len;
      final px = -math.sin(a) * 0.07, pz = math.cos(a) * 0.07;
      final yTip = y + 0.45;
      out.add(_Face([
        [cx + px, y, cz + pz],
        [cx - px, y, cz - pz],
        [cx + dx - px * 0.4, yTip, cz + dz - pz * 0.4],
        [cx + dx + px * 0.4, yTip, cz + dz + pz * 0.4],
      ], _shade(wood, 0.85)));
      // Twig stub at the tip.
      out.add(_Face([
        [cx + dx - px * 0.4, yTip, cz + dz - pz * 0.4],
        [cx + dx + px * 0.4, yTip, cz + dz + pz * 0.4],
        [cx + dx * 1.15, yTip + 0.25, cz + dz * 1.15],
      ], _shade(wood, 0.7)));
    }
  }

  /// Tapered cylinder: N-sided prism from [y0] to [y1], radius [r] at
  /// the base narrowing to 80% at the top, with a cap so the trunk
  /// doesn't read as a hollow shell. Used for tree trunks and leader
  /// poles inside canopies.
  void _cylinderFaces(double cx, double cz, double y0, double y1, double r,
      int rgb, List<_Face> out,
      {int sides = 8, String? tex}) {
    final n = sides;
    final rt = r * 0.8;
    final ring0 = <List<double>>[];
    final ring1 = <List<double>>[];
    for (var i = 0; i < n; i++) {
      final a = i * 2 * math.pi / n;
      final ca = math.cos(a), sa = math.sin(a);
      ring0.add([cx + r * ca, y0, cz + r * sa]);
      ring1.add([cx + rt * ca, y1, cz + rt * sa]);
    }
    for (var i = 0; i < n; i++) {
      final j = (i + 1) % n;
      final a = (i + 0.5) * 2 * math.pi / n;
      final nx = math.cos(a), nz = math.sin(a);
      out.add(_Face([ring0[i], ring0[j], ring1[j], ring1[i]],
          _lit(rgb, nx, 0, nz), tex: tex));
    }
    // Top cap — slight dome-ish center point reads as a cut trunk.
    final capY = y1 + 0.02;
    for (var i = 0; i < n; i++) {
      final j = (i + 1) % n;
      out.add(_Face([
        [cx, capY, cz],
        [ring1[j][0], y1, ring1[j][2]],
        [ring1[i][0], y1, ring1[i][2]],
      ], _shade(rgb, 1.15)));
    }
  }

  /// Pine-tree foliage: an N-sided cone from base ring to apex.
  void _coneFaces(double cx, double cz, double y0, double y1, double r,
      int rgb, List<_Face> out,
      {int sides = 6, String? tex}) {
    final n = sides;
    final base = <List<double>>[];
    for (var i = 0; i < n; i++) {
      final a = i * 2 * math.pi / n;
      base.add([cx + r * math.cos(a), y0, cz + r * math.sin(a)]);
    }
    final apex = [cx, y1, cz];
    for (var i = 0; i < n; i++) {
      final j = (i + 1) % n;
      // Geometric normal per facet → sun-consistent lighting instead
      // of the old alternating parity shade.
      final e1x = base[j][0] - apex[0],
          e1y = base[j][1] - apex[1],
          e1z = base[j][2] - apex[2];
      final e2x = base[i][0] - apex[0],
          e2y = base[i][1] - apex[1],
          e2z = base[i][2] - apex[2];
      var nx = e1y * e2z - e1z * e2y;
      var ny = e1z * e2x - e1x * e2z;
      var nz = e1x * e2y - e1y * e2x;
      // Outward = away from the cone axis.
      final mx = (base[i][0] + base[j][0]) / 2 - cx;
      final mz = (base[i][2] + base[j][2]) / 2 - cz;
      if (nx * mx + nz * mz < 0) {
        nx = -nx;
        ny = -ny;
        nz = -nz;
      }
      final nl = math.sqrt(nx * nx + ny * ny + nz * nz);
      if (nl < 1e-9) continue;
      out.add(_Face([apex, base[j], base[i]],
          _lit(rgb, nx / nl, ny / nl, nz / nl), tex: tex));
    }
  }

  /// Procedural texture pass: clip to the projected polygon and draw
  /// pattern lines in screen space. Cheap "textures" for the software
  /// renderer — shingles, plaster half-timbering, brick, stone, wood
  /// grain, door planks, window mullions, sign borders.
  void _drawTex(CanvasRenderingContext2D ctx, List<(double, double)> pts,
      String? tex, int rgb) {
    if (tex == null || pts.length < 3) return;
    var minX = pts.first.$1, maxX = minX, minY = pts.first.$2, maxY = minY;
    for (final p in pts) {
      if (p.$1 < minX) minX = p.$1;
      if (p.$1 > maxX) maxX = p.$1;
      if (p.$2 < minY) minY = p.$2;
      if (p.$2 > maxY) maxY = p.$2;
    }
    final bw = maxX - minX, bh = maxY - minY;
    if (bw < 3 || bh < 3) return;

    ctx.save();
    ctx.beginPath();
    ctx.moveTo(pts.first.$1, pts.first.$2);
    for (var i = 1; i < pts.length; i++) {
      ctx.lineTo(pts[i].$1, pts[i].$2);
    }
    ctx.closePath();
    ctx.clip();

    void hline(double y, double alpha, [double width = 1]) {
      ctx.beginPath();
      ctx.moveTo(minX - 1, y);
      ctx.lineTo(maxX + 1, y);
      ctx.strokeStyle = _cssA(rgb, 0.55, alpha).toJS;
      ctx.lineWidth = width;
      ctx.stroke();
    }

    void vline(double x, double alpha, [double width = 1]) {
      ctx.beginPath();
      ctx.moveTo(x, minY - 1);
      ctx.lineTo(x, maxY + 1);
      ctx.strokeStyle = _cssA(rgb, 0.55, alpha).toJS;
      ctx.lineWidth = width;
      ctx.stroke();
    }

    switch (tex) {
      case 'shingle':
        // Horizontal shingle courses, denser on taller faces.
        final step = (bh / 5).clamp(5.0, 11.0);
        for (var y = minY + step; y < maxY; y += step) {
          hline(y, 0.5);
        }
      case 'plaster':
        // Half-timbered hint: top/bottom rails + corner posts.
        hline(minY + bh * 0.12, 0.4);
        hline(minY + bh * 0.88, 0.4);
        vline(minX + bw * 0.08, 0.4);
        vline(maxX - bw * 0.08, 0.4);
      case 'brick':
        final step = (bh / 6).clamp(4.0, 8.0);
        for (var y = minY + step; y < maxY; y += step) {
          hline(y, 0.55);
        }
        for (var x = minX + bw * 0.25; x < maxX; x += bw * 0.25) {
          vline(x, 0.3);
        }
      case 'stone':
        final step = (bh / 4).clamp(6.0, 12.0);
        for (var y = minY + step; y < maxY; y += step) {
          hline(y, 0.5);
        }
        for (var x = minX + bw * 0.33; x < maxX; x += bw * 0.33) {
          vline(x, 0.4);
        }
      case 'wood':
        // Vertical grain.
        for (var x = minX + bw * 0.2; x < maxX; x += bw * 0.25) {
          vline(x, 0.35);
        }
      case 'plank':
        // Door planks + top/bottom rails.
        for (var x = minX + bw / 5; x < maxX; x += bw / 5) {
          vline(x, 0.55);
        }
        hline(minY + bh * 0.15, 0.4);
        hline(maxY - bh * 0.15, 0.4);
      case 'window':
        // Frame cross mullions.
        final cx = (minX + maxX) / 2, cy = (minY + maxY) / 2;
        ctx.beginPath();
        ctx.moveTo(cx, minY);
        ctx.lineTo(cx, maxY);
        ctx.moveTo(minX, cy);
        ctx.lineTo(maxX, cy);
        ctx.strokeStyle = 'rgba(70,95,110,0.85)'.toJS;
        ctx.lineWidth = (bh * 0.06).clamp(1.0, 3.0);
        ctx.stroke();
      case 'sign':
        // Painted board border.
        ctx.strokeStyle = _cssA(rgb, 0.5, 0.7).toJS;
        ctx.lineWidth = 1.5;
        ctx.strokeRect(minX + 2, minY + 2, bw - 4, bh - 4);
      case 'flowers':
        // Stem strokes suggesting blooms along the box.
        for (var x = minX + bw * 0.15; x < maxX; x += bw * 0.22) {
          ctx.beginPath();
          ctx.moveTo(x, maxY);
          ctx.lineTo(x, minY + bh * 0.3);
          ctx.strokeStyle = _cssA(0x4A7A3A, 1.0, 0.7).toJS;
          ctx.lineWidth = 1;
          ctx.stroke();
        }
    }
    ctx.restore();
  }

  /// Drifting cartoon clouds: clusters of soft ellipses in the sky band.
  void _drawClouds(CanvasRenderingContext2D ctx, double w, double h, double t,
      double horizon) {
    const clouds = [
      (0.15, 0.16, 0.055, 14.0),
      (0.55, 0.10, 0.042, 10.0),
      (0.85, 0.22, 0.062, 17.0),
    ];
    for (var i = 0; i < clouds.length; i++) {
      final c = clouds[i];
      // Wrap horizontally; each cloud drifts at its own speed.
      final span = w + 260;
      final cx = ((c.$1 * span + t * c.$4 * 2.4) % span) - 130;
      final cy = horizon * c.$2 + math.sin(t * 0.05 + i) * 3;
      final r = c.$3 * h;
      for (var j = 0; j < 4; j++) {
        final ox = (j - 1.5) * r * 1.5;
        final oy = (j.isEven ? -0.25 : 0.1) * r;
        final rr = r * (1.0 - (j - 1.5).abs() * 0.18);
        _ellipse(ctx, cx + ox, cy + oy, rr * 1.6, rr * 0.55,
            'rgba(255,255,255,0.75)');
      }
    }
  }

  /// Grass tufts and wildflowers scattered on the ground plane.
  /// Deterministic per-index hash keeps the layout stable between frames.
  void _drawGroundDetails(CanvasRenderingContext2D ctx, double w, double h) {
    for (final tile in _tiles) {
      final th = tile.style;
      final flowerColors = th.flowerColors;
      for (var i = 0; i < 70; i++) {
      // Cheap deterministic hash → position in [-15, 15] local to tile.
      var hx = i * 2654435761 & 0x7fffffff;
      var hz = (i * 40503 + 12345) & 0x7fffffff;
      final lx = (hx % 3000) / 100 - 15;
      final lz = (hz % 3000) / 100 - 15;
      final gx = lx + tile.ox, gz = lz + tile.oz;
      hx = (hx * 1103515245 + 12345) & 0x7fffffff;
      // Keep clear of the street lanes and building footprints.
      if (_distToStreets(tile, lx, lz) < 1.3) continue;
      var blocked = false;
      for (final b in _boxes) {
        if (_coreHidden(tile, b.id)) continue;
        if ((lx - b.x).abs() < b.w / 2 + 0.4 &&
            (lz - b.z).abs() < b.d / 2 + 0.4) {
          blocked = true;
          break;
        }
      }
      if (blocked) continue;
      final p = _project([gx, 0.05, gz], w, h);
      if (p == null) continue;
      final dx = gx - _x, dz = gz - _z;
      final depth = math.sqrt(dx * dx + dz * dz);
      final s = ((h / _fov) / depth.clamp(0.5, 60) * 0.16).clamp(1.0, 5.0);
      if (hx % 6 == 0) {
        // Occasional wider grass patch for ground texture variation.
        _ellipse(ctx, p.$1, p.$2, s * 3.2, s * 1.4, th.patchCss);
        continue;
      }
      final isFlower = hx % 5 == 0;
      _ellipse(
          ctx,
          p.$1,
          p.$2,
          s,
          s * 0.45,
          isFlower
              ? flowerColors[hx % flowerColors.length]
              : th.grassCss);
      }
    }
  }

  /// Pose each NPC as a pure function of wall-clock time: walk the
  /// Patrol grid for NPC pathfinding: covers the home tile's walkable
  /// area in [_pathCell] steps. Deterministic — every client computes
  /// identical routes.
  static const double _pathMin = -20, _pathCell = 0.5;
  static const int _pathN = 80; // cells per axis over [-20, 20]

  static double _cellX(int i) => _pathMin + (i + 0.5) * _pathCell;
  static double _cellZ(int i) => _pathMin + (i + 0.5) * _pathCell;

  /// Home-tile walkability for pathfinding: solid low boxes (same rule
  /// as [_collides]) plus tree canopy radii so patrols stay out of
  /// foliage. Coordinates are tile-local.
  bool _walkableLocal(double x, double z) {
    const r = 0.32;
    final home = _tiles.firstWhere((t) => t.self,
        orElse: () => _tiles.isEmpty ? _Tile(0, 0, '', true) : _tiles.first);
    for (final b in _boxes) {
      if (_coreHidden(home, b.id)) continue;
      if (!b.solid || b.y0 > 1.2) continue;
      if ((x - b.x).abs() < b.w / 2 + r && (z - b.z).abs() < b.d / 2 + r) {
        return false;
      }
    }
    for (final tr in _trees) {
      final rr = (_kindRadius[tr.$3] ?? 1.4) * 0.72;
      final dx = x - tr.$1, dz = z - tr.$2;
      if (dx * dx + dz * dz < rr * rr) return false;
    }
    // Grown domiciles on the home tile also block patrols.
    for (final d in [..._domicilesFor(home), ..._civicFor(home)]) {
      if ((x - d.x).abs() < d.w / 2 + r && (z - d.z).abs() < d.d / 2 + r) {
        return false;
      }
    }
    return true;
  }

  /// Snap a world point to the nearest walkable grid cell (spiral
  /// search); returns the unwalkable cell as a last resort so the audit
  /// still reports genuinely bad waypoints.
  (int, int) _snapCell(double x, double z) {
    var cx =
        ((x - _pathMin) / _pathCell).round().clamp(0, _pathN - 1).toInt();
    var cz =
        ((z - _pathMin) / _pathCell).round().clamp(0, _pathN - 1).toInt();
    if (_walkableLocal(_cellX(cx), _cellZ(cz))) return (cx, cz);
    for (var ring = 1; ring <= 12; ring++) {
      for (var dz = -ring; dz <= ring; dz++) {
        for (var dx = -ring; dx <= ring; dx++) {
          if (dx.abs() != ring && dz.abs() != ring) continue;
          final nx = cx + dx, nz = cz + dz;
          if (nx < 0 || nz < 0 || nx >= _pathN || nz >= _pathN) continue;
          if (_walkableLocal(_cellX(nx), _cellZ(nz))) return (nx, nz);
        }
      }
    }
    return (cx, cz);
  }

  bool _segWalkable(double ax, double az, double bx, double bz) {
    final len = math.sqrt(math.pow(bx - ax, 2) + math.pow(bz - az, 2));
    final steps = (len / 0.35).ceil().clamp(1, 200);
    for (var i = 0; i <= steps; i++) {
      final f = i / steps;
      if (!_walkableLocal(ax + (bx - ax) * f, az + (bz - az) * f)) {
        return false;
      }
    }
    return true;
  }

  /// A* over the patrol grid between two tile-local points, then a
  /// greedy line-of-sight smoothing pass. Falls back to the straight
  /// segment when no route exists (the audit reports it as a gap).
  List<(double, double)> _findPath(
      double ax, double az, double bx, double bz) {
    final start = _snapCell(ax, az), goal = _snapCell(bx, bz);
    final startId = start.$1 + start.$2 * _pathN;
    final goalId = goal.$1 + goal.$2 * _pathN;
    if (startId == goalId ||
        _segWalkable(ax, az, bx, bz)) {
      return [(ax, az), (bx, bz)];
    }
    final n = _pathN * _pathN;
    final g = List<double>.filled(n, double.infinity);
    final from = List<int>.filled(n, -1);
    final closed = List<bool>.filled(n, false);
    final open = <int>[startId];
    g[startId] = 0;
    const diag = 1.41421356;
    const dirs = [
      (1, 0), (-1, 0), (0, 1), (0, -1),
      (1, 1), (1, -1), (-1, 1), (-1, -1),
    ];
    var found = false;
    while (open.isNotEmpty && !found) {
      var bi = 0;
      var bf = double.infinity;
      for (var i = 0; i < open.length; i++) {
        final id = open[i];
        final cx = id % _pathN, cz = id ~/ _pathN;
        final dx = (cx - goal.$1).abs(), dz = (cz - goal.$2).abs();
        final h = dx > dz ? dx + dz * diag : dz + dx * diag;
        final f = g[id] + h;
        if (f < bf) {
          bf = f;
          bi = i;
        }
      }
      final cur = open.removeAt(bi);
      if (cur == goalId) {
        found = true;
        break;
      }
      if (closed[cur]) continue;
      closed[cur] = true;
      final cx = cur % _pathN, cz = cur ~/ _pathN;
      for (final d in dirs) {
        final nx = cx + d.$1, nz = cz + d.$2;
        if (nx < 0 || nz < 0 || nx >= _pathN || nz >= _pathN) continue;
        if (!_walkableLocal(_cellX(nx), _cellZ(nz))) continue;
        if (d.$1 != 0 &&
            d.$2 != 0 &&
            (!_walkableLocal(_cellX(cx + d.$1), _cellZ(cz)) ||
                !_walkableLocal(_cellX(cx), _cellZ(cz + d.$2)))) {
          continue;
        }
        final nid = nx + nz * _pathN;
        if (closed[nid]) continue;
        final ng =
            g[cur] + math.sqrt(d.$1 * d.$1 + d.$2 * d.$2);
        if (ng < g[nid]) {
          g[nid] = ng;
          from[nid] = cur;
          if (!open.contains(nid)) open.add(nid);
        }
      }
    }
    if (!found) return [(ax, az), (bx, bz)];
    final cells = <int>[];
    var cur = goalId;
    while (cur != -1) {
      cells.add(cur);
      if (cur == startId) break;
      cur = from[cur];
    }
    if (cells.isEmpty || cells.last != startId) {
      return [(ax, az), (bx, bz)];
    }
    final pts = <(double, double)>[(ax, az)];
    for (final id in cells.reversed) {
      pts.add((_cellX(id % _pathN), _cellZ(id ~/ _pathN)));
    }
    pts.add((bx, bz));
    // Greedy smoothing: keep only points that can't see a later one.
    final out = <(double, double)>[pts.first];
    var i = 0;
    while (i < pts.length - 1) {
      var j = pts.length - 1;
      while (j > i + 1 &&
          !_segWalkable(pts[i].$1, pts[i].$2, pts[j].$1, pts[j].$2)) {
        j--;
      }
      out.add(pts[j]);
      i = j;
    }
    return out;
  }

  /// World-space A* for cross-tile wanderers: grid covers the endpoints
  /// plus margin, walkability is [_wanderCollides] (all tiles' solid
  /// boxes, domiciles, civic buildings, wild props). Deterministic —
  /// identical routes on every client.
  List<(double, double)> _findPathWorld(
      double ax, double az, double bx, double bz) {
    const cell = 0.7, margin = 8.0, maxN = 140;
    final minX = math.min(ax, bx) - margin;
    final minZ = math.min(az, bz) - margin;
    final maxX = math.max(ax, bx) + margin;
    final maxZ = math.max(az, bz) + margin;
    var nx = ((maxX - minX) / cell).ceil();
    var nz = ((maxZ - minZ) / cell).ceil();
    if (nx > maxN || nz > maxN) return [(ax, az), (bx, bz)];
    double wx(int i) => minX + (i + 0.5) * cell;
    double wz(int i) => minZ + (i + 0.5) * cell;
    bool walk(int i, int j) =>
        i >= 0 && j >= 0 && i < nx && j < nz &&
        !_wanderCollides(wx(i), wz(j));

    int snap(double x, double z) {
      var cx = ((x - minX) / cell).round().clamp(0, nx - 1).toInt();
      var cz = ((z - minZ) / cell).round().clamp(0, nz - 1).toInt();
      if (walk(cx, cz)) return cx + cz * nx;
      for (var ring = 1; ring <= 15; ring++) {
        for (var dz = -ring; dz <= ring; dz++) {
          for (var dx = -ring; dx <= ring; dx++) {
            if (dx.abs() != ring && dz.abs() != ring) continue;
            final ex = cx + dx, ez = cz + dz;
            if (walk(ex, ez)) return ex + ez * nx;
          }
        }
      }
      return cx + cz * nx;
    }

    // Cheap straight-line check first.
    final dist = math.sqrt(math.pow(bx - ax, 2) + math.pow(bz - az, 2));
    final steps = (dist / 0.5).ceil().clamp(1, 300);
    var clear = true;
    for (var i = 0; i <= steps; i++) {
      final f = i / steps;
      if (_wanderCollides(ax + (bx - ax) * f, az + (bz - az) * f)) {
        clear = false;
        break;
      }
    }
    if (clear) return [(ax, az), (bx, bz)];

    final start = snap(ax, az), goal = snap(bx, bz);
    final total = nx * nz;
    final g = List<double>.filled(total, double.infinity);
    final from = List<int>.filled(total, -1);
    final closed = List<bool>.filled(total, false);
    final open = <int>[start];
    g[start] = 0;
    const diag = 1.41421356;
    const dirs = [
      (1, 0), (-1, 0), (0, 1), (0, -1),
      (1, 1), (1, -1), (-1, 1), (-1, -1),
    ];
    var found = false;
    while (open.isNotEmpty && !found) {
      var bi = 0;
      var bf = double.infinity;
      final gx = goal % nx, gz = goal ~/ nx;
      for (var i = 0; i < open.length; i++) {
        final id = open[i];
        final cx = id % nx, cz = id ~/ nx;
        final dx = (cx - gx).abs(), dz = (cz - gz).abs();
        final h = dx > dz ? dx + dz * diag : dz + dx * diag;
        final f = g[id] + h;
        if (f < bf) {
          bf = f;
          bi = i;
        }
      }
      final cur = open.removeAt(bi);
      if (cur == goal) {
        found = true;
        break;
      }
      if (closed[cur]) continue;
      closed[cur] = true;
      final cx = cur % nx, cz = cur ~/ nx;
      for (final d in dirs) {
        final ex = cx + d.$1, ez = cz + d.$2;
        if (!walk(ex, ez)) continue;
        if (d.$1 != 0 &&
            d.$2 != 0 &&
            (!walk(cx + d.$1, cz) || !walk(cx, cz + d.$2))) {
          continue;
        }
        final nid = ex + ez * nx;
        if (closed[nid]) continue;
        // Off-road cells cost ~80% more — routes prefer lanes, tracks
        // and trade roads when one runs near the way.
        final stepLen = math.sqrt(d.$1 * d.$1 + d.$2 * d.$2);
        final onRoad = _roadCells.contains(_roadCellKey(wx(ex), wz(ez)));
        final ng = g[cur] + stepLen * (onRoad ? 1.0 : 1.8);
        if (ng < g[nid]) {
          g[nid] = ng;
          from[nid] = cur;
          if (!open.contains(nid)) open.add(nid);
        }
      }
    }
    if (!found) return [(ax, az), (bx, bz)];
    final cells = <int>[];
    var cur = goal;
    while (cur != -1) {
      cells.add(cur);
      if (cur == start) break;
      cur = from[cur];
    }
    if (cells.isEmpty || cells.last != start) return [(ax, az), (bx, bz)];
    final pts = <(double, double)>[(ax, az)];
    for (final id in cells.reversed) {
      pts.add((wx(id % nx), wz(id ~/ nx)));
    }
    pts.add((bx, bz));
    // Greedy line-of-sight smoothing.
    final out = <(double, double)>[pts.first];
    var i = 0;
    while (i < pts.length - 1) {
      var j = pts.length - 1;
      while (j > i + 1) {
        var clear2 = true;
        final dd = math.sqrt(math.pow(pts[j].$1 - pts[i].$1, 2) +
            math.pow(pts[j].$2 - pts[i].$2, 2));
        final st = (dd / 0.5).ceil().clamp(1, 300);
        for (var k = 0; k <= st; k++) {
          final f = k / st;
          if (_wanderCollides(
              pts[i].$1 + (pts[j].$1 - pts[i].$1) * f,
              pts[i].$2 + (pts[j].$2 - pts[i].$2) * f)) {
            clear2 = false;
            break;
          }
        }
        if (clear2) break;
        j--;
      }
      out.add(pts[j]);
      i = j;
    }
    return out;
  }

  /// Point at arc distance [dist] along a path polyline.
  (double, double) _pointAlong(List<(double, double)> path, double dist) {
    var rem = dist;
    for (var i = 1; i < path.length; i++) {
      final a = path[i - 1], b = path[i];
      final l =
          math.sqrt(math.pow(b.$1 - a.$1, 2) + math.pow(b.$2 - a.$2, 2));
      if (rem <= l) {
        final f = l == 0 ? 0.0 : rem / l;
        return (a.$1 + (b.$1 - a.$1) * f, a.$2 + (b.$2 - a.$2) * f);
      }
      rem -= l;
    }
    return path.last;
  }

  /// Signature of the obstacle set the paths were built against —
  /// member counts change when villages grow, forcing a rebuild.
  int _pathsSig = -1;

  /// Precompute every NPC's collision-free leg routes. Routes are pure
  /// functions of the world layout, so all clients agree; rebuilt when
  /// the atlas reports a different village population.
  void _ensureNpcPaths() {
    final sig = _tiles.fold<int>(
        _tiles.length, (a, t) => a + t.members);
    if (sig == _pathsSig) return;
    _pathsSig = sig;
    _seedLooseObjects();
    for (final n in [..._npcs, ..._forageBirds]) {
      if (n.explorer) {
        // Frontier coverage: regenerate the sweep route against the
        // current obstacle set, then let the normal leg machinery
        // path and audit every leg.
        n.loop = _explorerLoop(n);
        n.waits = _Npc.waitsFor(n.name, n.loop.length, n.waitScale);
        n.inspects.clear();
        n.objects.clear();
        n.reportedInspects.clear();
        if (n.loop.isEmpty) {
          _reportGap('${n.name} found no explorable ground',
              finder: n.name);
          continue;
        }
        // Seed inspectable ground objects beside the sweep — roughly
        // one per dozen waypoints — and stretch those nodes' pauses
        // into inspect beats.
        final stride = (n.loop.length / 8).ceil();
        for (var i = 0; i < n.loop.length; i += stride) {
          final obj = _groundObjectFor(n, i);
          if (obj == null) continue;
          n.inspects[i] = obj;
          n.objects.add(obj);
          n.waits[i] = 3.2 + ((i * 37) % 10) / 5.0;
        }
      }
      if (n.loop.isEmpty) continue;
      n.paths = [];
      n.legLens = [];
      var total = 0.0;
      for (var i = 0; i < n.loop.length; i++) {
        total += n.waits[i];
        final a = n.loop[i], b = n.loop[(i + 1) % n.loop.length];
        final p = _findPath(a.$1, a.$2, b.$1, b.$2);
        var l = 0.0;
        for (var j = 1; j < p.length; j++) {
          l += math.sqrt(math.pow(p[j].$1 - p[j - 1].$1, 2) +
              math.pow(p[j].$2 - p[j - 1].$2, 2));
        }
        n.paths.add(p);
        n.legLens.add(l);
        total += l / n.speed;
      }
      n.cycle = total;
    }
  }

  /// Frontier coverage route for an explorer NPC: a sparse waypoint
  /// loop sweeping its half of the patrol grid — spiral rings for the
  /// pathfinder, row-by-row lawnmower for the surveyor. Waypoints are
  /// walkable cell centers; consecutive kept cells are orthogonally
  /// adjacent unless walkability forced a jump, which the per-leg A*
  /// in [_ensureNpcPaths] routes around.
  List<(double, double)> _explorerLoop(_Npc n) {
    final iMin = n.explorerWest ? 0 : _pathN ~/ 2;
    final iMax = n.explorerWest ? _pathN ~/ 2 - 1 : _pathN - 1;

    // Ordered grid cells for this explorer's sweep pattern.
    final order =
        explorerSweepOrder(iMin, iMax, _pathN, spiral: n.explorerSpiral);

    // Keep walkable cells, thinned to a sweep-readable stride; cells
    // that aren't adjacent to the previous kept candidate always emit
    // so gaps in the walkable set still get a waypoint.
    final pts = <(double, double)>[];
    var prevI = -1, prevJ = -1, kept = 0;
    for (final c in order) {
      if (!_walkableLocal(_cellX(c.$1), _cellZ(c.$2))) {
        prevI = -1;
        continue;
      }
      final contiguous =
          prevI >= 0 && (c.$1 - prevI).abs() + (c.$2 - prevJ).abs() == 1;
      prevI = c.$1;
      prevJ = c.$2;
      if (contiguous && kept % 5 != 0) continue;
      pts.add((_cellX(c.$1), _cellZ(c.$2)));
      kept++;
    }
    return [
      for (var i = 0; i < pts.length; i++)
        if (i == 0 || pts[i] != pts[i - 1]) pts[i],
    ];
  }

  /// Inspectable ground-object catalogue — shared by explorer sweep
  /// seeds and the ambient set the avatar can pick over.
  static const _groundKinds =
      ['herbs', 'berries', 'crate', 'notice', 'mushrooms'];
  static const _groundLabels = {
    'herbs': 'a patch of moonbell herbs',
    'berries': 'a brambleberry cluster',
    'crate': 'an old supply crate',
    'notice': 'a weathered notice',
    'mushrooms': 'a ring of puffball mushrooms',
  };

  /// Ambient inspectables scattered over the home tile's walkable
  /// ground — seeded deterministically on the same rebuild signature
  /// as NPC paths so every client agrees on what's lying around.
  final List<_GroundObject> _looseObjects = [];

  /// Scatter inspectable ground objects over the home tile's walkable
  /// cells — about one per nine sampled cells, kind and jitter picked
  /// by hash so every client seeds the identical set.
  void _seedLooseObjects() {
    _looseObjects.clear();
    for (var i = 0; i < _pathN; i += 3) {
      for (var j = 0; j < _pathN; j += 3) {
        final h = wildHash(i, j, 991);
        if (h % 9 != 0) continue;
        final ox = _cellX(i) + (((h >> 4) % 5) - 2) * 0.08;
        final oz = _cellZ(j) + (((h >> 9) % 5) - 2) * 0.08;
        if (! _walkableLocal(ox, oz)) continue;
        final kind = _groundKinds[(h >> 12) % _groundKinds.length];
        _looseObjects.add(_GroundObject(ox, oz, kind, _groundLabels[kind]!));
      }
    }
  }

  /// A ground object for explorer node [i] of [n]'s loop: placed just
  /// off the path on whichever side is walkable, kind picked
  /// deterministically from the node index. Null when neither side is
  /// clear (the sweep simply skips that beat).
  _GroundObject? _groundObjectFor(_Npc n, int i) {
    final len = n.loop.length;
    final ax = n.loop[(i - 1 + len) % len].$1;
    final az = n.loop[(i - 1 + len) % len].$2;
    final bx = n.loop[(i + 1) % len].$1;
    final bz = n.loop[(i + 1) % len].$2;
    final dx = bx - ax, dz = bz - az;
    final dl = math.sqrt(dx * dx + dz * dz);
    if (dl < 0.001) return null;
    final ux = -dz / dl, uz = dx / dl; // perpendicular to travel
    final w = n.loop[i];
    for (final side in [1.0, -1.0]) {
      final ox = w.$1 + ux * side * 1.4;
      final oz = w.$2 + uz * side * 1.4;
      if (!_walkableLocal(ox, oz)) continue;
      final kind =
          _groundKinds[(i * 7 + n.name.hashCode.abs()) % _groundKinds.length];
      return _GroundObject(ox, oz, kind, _groundLabels[kind]!);
    }
    return null;
  }

  /// waypoint loop at [speed], pause at each node for a deterministic
  /// interval, repeat. Legs follow precomputed A* routes around
  /// obstacles. Identical on every client — no integration drift.
  void _poseNpcs(double t) {
    _ensureNpcPaths();
    for (final n in [..._npcs, ..._forageBirds]) {
      if (n.cycle <= 0) continue;
      n.sweepProgress = ((t + n.phase) % n.cycle) / n.cycle;
      var tt = (t + n.phase) % n.cycle;
      var placed = false;
      for (var i = 0; i < n.loop.length && !placed; i++) {
        if (tt < n.waits[i]) {
          n.x = n.loop[i].$1;
          n.z = n.loop[i].$2;
          n.moving = false;
          n.bob = 0;
          // Inspect beat: the first pause at an object node reports
          // the find once per mount.
          final obj = n.inspects[i];
          if (obj != null && n.reportedInspects.add(i)) {
            obj.inspected = true;
            _reportFind('${n.name} found ${obj.label}', finder: n.name);
          }
          placed = true;
          break;
        }
        tt -= n.waits[i];
        final leg = n.legLens[i] / n.speed;
        if (tt < leg) {
          final d = tt * n.speed;
          final p = _pointAlong(n.paths[i], d);
          n.x = p.$1;
          n.z = p.$2;
          n.moving = true;
          n.bob = d * 7;
          placed = true;
          break;
        }
        tt -= leg;
      }
      if (!placed) {
        n.x = n.loop.first.$1;
        n.z = n.loop.first.$2;
        n.moving = false;
        n.bob = 0;
      }
    }
  }

  /// Wanderer routes: a closed tour of every village tile in the atlas,
  /// each leg routed by [_findPathWorld] so peddlers walk around
  /// buildings, through countryside gaps and across tile boundaries.
  /// Anchor order rotates per wanderer; rebuilds when atlas/membership
  /// changes (same signature inputs as [_ensureNpcPaths]).
  int _wanderSig = -1;

  /// World cells (1-unit floor grid, offset-keyed) within ~2 units of
  /// any lane, track or trade road — rebuilt with the wanderer routes
  /// so the A* below can prefer roads over open country.
  final Set<int> _roadCells = {};

  static int _roadCellKey(double x, double z) =>
      (x.floor() + 4096) * 8192 + (z.floor() + 4096);

  void _ensureWandererPaths() {
    final openRoads = _roads
        .where((r) =>
            ((r['progress'] as num?)?.toDouble() ?? 1.0) < 1.0)
        .length;
    var sig = _tiles.fold<int>(
        _tiles.length * 131 + _wild.length * 7 +
            _roads.length * 13 + openRoads * 101,
        (a, t) => a + t.members);
    sig = sig * 131 + _constructionBits + _paceBucket * 17;
    if (sig == _wanderSig) return;
    _wanderSig = sig;

    // Rasterize the road network: village street plans, wild-tile dirt
    // tracks and inter-village trade-road curves. Workers and traders
    // then route via the lanes — a farm or cottage beside a road gets
    // visited by the road, not across the fields.
    _roadCells.clear();
    void markLine(List<(double, double)> pts) {
      for (var i = 1; i < pts.length; i++) {
        final ax = pts[i - 1].$1, az = pts[i - 1].$2;
        final bx = pts[i].$1, bz = pts[i].$2;
        final l = math.sqrt(math.pow(bx - ax, 2) + math.pow(bz - az, 2));
        if (l < 0.01) continue;
        final steps = (l / 1.0).ceil();
        for (var s = 0; s <= steps; s++) {
          final f = s / steps;
          final cx = (ax + (bx - ax) * f).floor();
          final cz = (az + (bz - az) * f).floor();
          for (var ox = -1; ox <= 1; ox++) {
            for (var oz = -1; oz <= 1; oz++) {
              _roadCells.add((cx + ox + 4096) * 8192 + (cz + oz + 4096));
            }
          }
        }
      }
    }

    for (final t in _tiles) {
      for (final line in _streetPlan(t)) {
        markLine([
          for (final p in line) (t.ox + p.$1, t.oz + p.$2),
        ]);
      }
    }
    for (final wld in _wild) {
      for (final p in wld.paths) {
        markLine([(p.$1, p.$2), (p.$3, p.$4)]);
      }
    }
    for (final road in _roads) {
      markLine(_roadCurve(road));
    }

    final home = _tiles.firstWhere((t) => t.self,
        orElse: () => _tiles.isEmpty ? _Tile(0, 0, '', true) : _tiles.first);
    final others = _tiles.where((t) => t != home).toList()
      ..sort((a, b) {
        final c = a.gx.compareTo(b.gx);
        return c != 0 ? c : a.gy.compareTo(b.gy);
      });
    final anchors = <(double, double)>[(home.ox, home.oz)];
    for (final t in others) {
      anchors.add((t.ox, t.oz));
    }
    if (others.isEmpty) {
      // Solo village — stroll the outskirts instead of standing still.
      anchors.addAll([
        (home.ox + 10, home.oz + 10),
        (home.ox - 10, home.oz + 10),
        (home.ox - 10, home.oz - 10),
        (home.ox + 10, home.oz - 10),
      ]);
    }

    for (var wi = 0; wi < _wanderers.length; wi++) {
      final w = _wanderers[wi];
      final rot = anchors.length > 1 ? (wi * 2) % anchors.length : 0;
      final order = [
        for (var i = 0; i < anchors.length; i++)
          anchors[(i + rot) % anchors.length]
      ];
      w.legs = [];
      w.legLens = [];
      w.waits = [];
      var total = 0.0;
      for (var i = 0; i < order.length; i++) {
        final a = order[i], b = order[(i + 1) % order.length];
        w.waits.add(5.0);
        total += 5.0;
        final p = _findPathWorld(a.$1, a.$2, b.$1, b.$2);
        var l = 0.0;
        for (var j = 1; j < p.length; j++) {
          l += math.sqrt(math.pow(p[j].$1 - p[j - 1].$1, 2) +
              math.pow(p[j].$2 - p[j - 1].$2, 2));
        }
        w.legs.add(p);
        w.legLens.add(l);
        total += l / (w.speed * _moralePace);
      }
      w.cycle = total;
    }

    // Workers: one NPC per civic building on the home tile, patrolling
    // a doorstep loop routed around the structure itself.
    _workers.clear();
    for (final b in _civicFor(home)) {
      final tier = _civicTiers.where((t) => t.$2 == b.id).firstOrNull;
      if (tier == null) continue;
      // Unfinished buildings get a builder crew instead of their
      // assigned worker — the worker moves in once the build is done.
      final done = _grownDone(home, b);
      final workerName = done
          ? tier.$10
          : 'Builder ${tier.$10.substring(tier.$10.indexOf(' ') + 1)}';
      final wk = _Wanderer(workerName, 0.85,
          wildHash(home.gx, home.gy, b.id.hashCode % 97).toDouble());
      final (wTask, wCoat, wApron) =
          done ? _workKit(b.id) : ('build', '#5A5248', '#8A7A5A');
      wk.task = wTask;
      wk.coat = wCoat;
      wk.apron = wApron;
      final cx = b.x + home.ox, cz = b.z + home.oz;
      final rr = math.max(b.w, b.d) / 2 + 2.6;
      final anchors = [
        (cx + rr, cz),
        (cx, cz + rr),
        (cx - rr, cz),
        (cx, cz - rr),
      ];
      wk.legs = [];
      wk.legLens = [];
      wk.waits = [];
      var total = 0.0;
      for (var i = 0; i < anchors.length; i++) {
        wk.waits.add(3.0);
        total += 3.0;
        final a = anchors[i], bn = anchors[(i + 1) % anchors.length];
        final p = _findPathWorld(a.$1, a.$2, bn.$1, bn.$2);
        var l = 0.0;
        for (var j = 1; j < p.length; j++) {
          l += math.sqrt(math.pow(p[j].$1 - p[j - 1].$1, 2) +
              math.pow(p[j].$2 - p[j - 1].$2, 2));
        }
        wk.legs.add(p);
        wk.legLens.add(l);
        total += l / (wk.speed * _moralePace);
      }
      wk.cycle = total;
      _workers.add(wk);
    }

    // Road crews: one hand per under-construction trade road, walking
    // the route between the two villages until the road is finished.
    // Ping-pong legs form a closed loop through the world-space A*.
    for (var ri = 0; ri < _roads.length; ri++) {
      final road = _roads[ri];
      final prog = (road['progress'] as num?)?.toDouble() ?? 1.0;
      if (prog >= 1.0) continue;
      final ra = (road['a'] as Map?)?.cast<String, dynamic>() ?? {};
      final rb = (road['b'] as Map?)?.cast<String, dynamic>() ?? {};
      final ax = (ra['x'] as num?)?.toDouble(),
          ay = (ra['y'] as num?)?.toDouble();
      final bx = (rb['x'] as num?)?.toDouble(),
          by = (rb['y'] as num?)?.toDouble();
      if (ax == null || ay == null || bx == null || by == null) continue;
      final pa = (ax * _tilePitch, ay * _tilePitch);
      final pb = (bx * _tilePitch, by * _tilePitch);
      final crew = _Wanderer(
          'Road hand', 0.75, (wildHash(ri + 3, 11, 5) % 97) / 97.0);
      crew.task = 'haul';
      crew.coat = '#B89A3A';
      crew.apron = '#3E3A30';
      crew.legs = [
        _findPathWorld(pa.$1, pa.$2, pb.$1, pb.$2),
        _findPathWorld(pb.$1, pb.$2, pa.$1, pa.$2),
      ];
      crew.legLens = [];
      crew.waits = [6.0, 6.0];
      var total = 12.0;
      for (final leg in crew.legs) {
        var l = 0.0;
        for (var j = 1; j < leg.length; j++) {
          l += math.sqrt(math.pow(leg[j].$1 - leg[j - 1].$1, 2) +
              math.pow(leg[j].$2 - leg[j - 1].$2, 2));
        }
        crew.legLens.add(l);
        total += l / (crew.speed * _moralePace);
      }
      crew.cycle = total;
      _workers.add(crew);
    }

    // Traders: once a road links villages, traders walk it. Each
    // road's connected component (the road graph) becomes a tour, so
    // traders range as far as the road network reaches — village to
    // village, around buildings, through the countryside between.
    (String, String)? roadEnds(Map<String, dynamic> road) {
      final ra = (road['a'] as Map?)?.cast<String, dynamic>() ?? {};
      final rb = (road['b'] as Map?)?.cast<String, dynamic>() ?? {};
      final ax = (ra['x'] as num?)?.toInt(), ay = (ra['y'] as num?)?.toInt();
      final bx = (rb['x'] as num?)?.toInt(), by = (rb['y'] as num?)?.toInt();
      if (ax == null || ay == null || bx == null || by == null) return null;
      return ('$ax,$ay', '$bx,$by');
    }

    String worldOf(String cell) {
      final xy = cell.split(',');
      final gx = int.tryParse(xy[0]) ?? 0, gy = int.tryParse(xy[1]) ?? 0;
      return '${gx * _tilePitch},${gy * _tilePitch}';
    }

    // Connected components of the road graph.
    for (var ri = 0; ri < _roads.length; ri++) {
      final ends = roadEnds(_roads[ri]);
      if (ends == null) continue;
      // One trader per road minimum; longer road networks get a
      // second hand so routes don't read as a single file.
      final tradersHere = 1 + (ri % 2);
      // BFS the component containing this road's endpoints.
      final comp = <String>{};
      final queue = [ends.$1];
      while (queue.isNotEmpty) {
        final c = queue.removeLast();
        if (!comp.add(c)) continue;
        // Neighbouring road endpoints share an edge only through an
        // actual road — rebuild adjacency lazily per cell.
        for (var rj = 0; rj < _roads.length; rj++) {
          final e2 = roadEnds(_roads[rj]);
          if (e2 == null) continue;
          if (e2.$1 == c) queue.add(e2.$2);
          if (e2.$2 == c) queue.add(e2.$1);
        }
      }
      if (comp.length < 2 || !comp.contains(ends.$2)) continue;
      // Deterministic tour order: sort cells, rotate by road index.
      final ordered = comp.toList()..sort();
      final rot = ri % ordered.length;
      final tour = [for (var i = 0; i < ordered.length; i++) ordered[(i + rot) % ordered.length]];
      for (var ti = 0; ti < tradersHere; ti++) {
        final tr = _Wanderer('Trader', 1.0,
            (wildHash(ri * 7 + ti, 13, 17) % 89) / 89.0);
        tr.task = 'carry';
        tr.coat = '#7A5C8A';
        tr.apron = '#4A6741';
        tr.legs = [];
        tr.legLens = [];
        tr.waits = [];
        var total = 0.0;
        for (var i = 0; i < tour.length; i++) {
          tr.waits.add(7.0);
          total += 7.0;
          final a = worldOf(tour[i]), b = worldOf(tour[(i + 1) % tour.length]);
          final pa = a.split(',').map(double.parse).toList();
          final pb = b.split(',').map(double.parse).toList();
          // Walk the trade road itself when one links these cells —
          // traders ride the lanes the crews built, winding curve and
          // all. Otherwise fall back to open-country A*.
          List<(double, double)>? roadPts;
          final next = tour[(i + 1) % tour.length];
          for (final road in _roads) {
            final e = roadEnds(road);
            if (e == null) continue;
            final linked = (e.$1 == tour[i] && e.$2 == next) ||
                (e.$1 == next && e.$2 == tour[i]);
            if (!linked) continue;
            final prog =
                (road['progress'] as num?)?.toDouble() ?? 1.0;
            if (prog >= 0.99) roadPts = _roadCurve(road);
            break;
          }
          final p = roadPts ??
              _findPathWorld(pa[0], pa[1], pb[0], pb[1]);
          var l = 0.0;
          for (var j = 1; j < p.length; j++) {
            l += math.sqrt(math.pow(p[j].$1 - p[j - 1].$1, 2) +
                math.pow(p[j].$2 - p[j - 1].$2, 2));
          }
          tr.legs.add(p);
          tr.legLens.add(l);
          total += l / (tr.speed * _moralePace);
        }
        tr.cycle = total;
        _workers.add(tr);
      }
    }

    // Gatherers: one hauler per reachable resource node walking a
    // home↔node loop — woodcutters work the woodlot, quarry hands the
    // rock face. They idle at the node (the work) and at the village
    // (the unload), so labour is visible across the atlas.
    for (final e in _nodes.entries) {
      final parts = e.key.split(',');
      final nx = int.tryParse(parts[0]), ny = int.tryParse(parts[1]);
      if (nx == null || ny == null || _tiles.isEmpty) continue;
      // Home base: nearest village tile centre to the node.
      var best = _tiles.first, bestD = double.infinity;
      for (final t in _tiles) {
        final d = ((t.gx - nx) * (t.gx - nx) +
                (t.gy - ny) * (t.gy - ny))
            .toDouble();
        if (d < bestD) {
          bestD = d;
          best = t;
        }
      }
      final nodeX = nx * _tilePitch, nodeZ = ny * _tilePitch;
      // Jitter the work spot inside the node cell so hands spread out.
      final jx = (wildHash(nx, ny, 31) % 1600) / 100.0 - 8;
      final jz = (wildHash(nx, ny, 32) % 1600) / 100.0 - 8;
      final wx = nodeX + jx, wz = nodeZ + jz;
      final hx = best.ox, hz = best.oz;
      // Each ground type gets its own crew, pose and kit.
      final (title, task, coat, apron) = switch (e.value['kind']) {
        'stone' => ('Quarry hand', 'haul', '#6A6A72', '#5A5A64'),
        'ore' => ('Miner', 'haul', '#4E4A52', '#3E3A44'),
        'fiber' => ('Reed cutter', 'tend', '#5A6E3A', '#48602E'),
        'grain' => ('Farmhand', 'tend', '#8A7A3A', '#6E6030'),
        _ => ('Woodcutter', 'chop', '#6E5636', '#8A5A3A'),
      };
      final g = _Wanderer(title, 0.9,
          (wildHash(nx, ny, 41) % 89) / 89.0);
      g.task = task;
      g.coat = coat;
      g.apron = apron;
      final there = _findPathWorld(hx, hz, wx, wz);
      final back = _findPathWorld(wx, wz, hx, hz);
      if (there.length < 2 || back.length < 2) continue;
      g.legs = [there, back];
      g.legLens = [];
      g.waits = [9.0, 5.0]; // work the node, then unload in the village
      var total = 0.0;
      for (final leg in g.legs) {
        var l = 0.0;
        for (var j = 1; j < leg.length; j++) {
          l += math.sqrt(math.pow(leg[j].$1 - leg[j - 1].$1, 2) +
              math.pow(leg[j].$2 - leg[j - 1].$2, 2));
        }
        g.legLens.add(l);
        total += l / (g.speed * _moralePace);
      }
      total += g.waits.fold<double>(0.0, (a, b) => a + b);
      g.cycle = total;
      _workers.add(g);
    }
  }

  /// Work kit per civic building — (task pose, coat, apron) so each
  /// trade reads visually: smiths hammer, millers tend, keepers serve.
  static (String, String, String) _workKit(String id) => switch (id) {
        'smithy' => ('build', '#4A4038', '#6B5A44'),
        'mill' => ('tend', '#5A6A78', '#D8CFC0'),
        'tavern' || 'market' || 'shop' => ('serve', '#7A4A3A', '#E8E0D0'),
        'school' => ('serve', '#4A6741', '#C8B89A'),
        'chapel' => ('tend', '#6A6A8A', '#E8E4DA'),
        'watchtower' => ('haul', '#4A5A4A', '#8A8A7A'),
        _ => ('tend', '#5A5A64', '#B8A888'),
      };

  /// Pose wanderers analytically from elapsed time, same scheme as
  /// [_poseNpcs] but in world coordinates.
  void _poseWanderers(double t) {
    _ensureWandererPaths();
    for (var i = 0; i < _wanderers.length; i++) {
      final w = _wanderers[i];
      if (_benched(i)) {
        // Hungry/thirsty village — this roamer stays at the plaza
        // instead of ranging the roads.
        w.x = home0 + ((i * 2.1) % 3 - 1) * 1.4;
        w.z = home0z + ((i * 1.7) % 3 - 1) * 1.4;
        w.moving = false;
        w.bob = 0;
        continue;
      }
      _poseOne(w, t);
    }
    for (final w in _workers) {
      _poseOne(w, t);
    }
  }

  /// Deterministic per-roamer bench check: as need stress rises, an
  /// increasing fraction of ambient wanderers stay home. Civic
  /// workers, crews and traders always report — the village still
  /// functions, just with fewer peddlers on the road.
  bool _benched(int i) {
    final s = _needStress;
    if (s <= 0) return false;
    return (_hash('bench:$i') % 1000) / 1000 < s;
  }

  void _poseOne(_Wanderer w, double t) {
    if (w.cycle <= 0) return;
    var tt = (t + w.phase) % w.cycle;
    var placed = false;
    for (var i = 0; i < w.waits.length && !placed; i++) {
      if (tt < w.waits[i]) {
        w.x = w.legs[i].first.$1;
        w.z = w.legs[i].first.$2;
        w.moving = false;
        w.bob = 0;
        placed = true;
        break;
      }
      tt -= w.waits[i];
      final spd = w.speed * _moralePace;
      final leg = w.legLens[i] / spd;
      if (tt < leg) {
        final d = tt * spd;
        final p = _pointAlong(w.legs[i], d);
        w.x = p.$1;
        w.z = p.$2;
        w.moving = true;
        w.bob = d * 7;
        placed = true;
        break;
      }
      tt -= leg;
    }
    if (!placed) {
      w.x = w.legs.isEmpty ? home0 : w.legs.first.first.$1;
      w.z = w.legs.isEmpty ? home0z : w.legs.first.first.$2;
      w.moving = false;
      w.bob = 0;
    }
  }

  double get home0 => _tiles.isEmpty ? 0 : _tiles.first.ox;
  double get home0z => _tiles.isEmpty ? 0 : _tiles.first.oz;

  /// Cross-tile wanderers drawn with the shared figure renderer —
  /// world coords, so they appear in whichever tile the camera sees.
  void _drawWanderers(
      CanvasRenderingContext2D ctx, double w, double h, double t) {
    final all = [..._wanderers, ..._workers];
    for (var i = 0; i < all.length; i++) {
      final n = all[i];
      if (_wanderSig < 0) continue;
      if (_occluded(n.x, n.z)) continue;
      final bobY = n.moving ? math.sin(n.bob) * 0.06 : 0.0;
      final s = _project([n.x, bobY, n.z], w, h);
      if (s == null) continue;
      final dx = n.x - _x, dy = 0.0 - _eye, dz = n.z - _z;
      final depth = dx * _fx + dy * _fy + dz * _fz;
      final r = (0.3 / depth) * (h / _fov);
      final seed = 'wander$i';
      final bw0 = 0.9 + (_hash('$seed:w') % 30) / 100.0;
      final bh0 = 0.9 + (_hash('$seed:h') % 35) / 100.0;
      final species = _tiles
              .firstWhere((t2) => t2.self, orElse: () => _tiles.first)
              .species;
      var bw = bw0, bh = bh0;
      if (species == 'gnome') {
        bw *= 1.2;
        bh *= 0.85;
      }
      _figure(ctx, s.$1, s.$2, r,
          coat: n.coat ??
              (theme.npcPalette.isEmpty
                  ? '#8a8a96'
                  : theme.npcPalette[
                      (i + 3) % theme.npcPalette.length]),
          seed: seed,
          bw: bw,
          bh: bh,
          phase: n.moving ? n.bob : t * 0.8 + i,
          moving: n.moving,
          faceCamera: true,
          hat: _hash('$seed:hat') % 10 < 4
              ? _pick(_hats, '$seed:hatpick')
              : null,
          species: species,
          task: n.task,
          taskPhase: t * 1.4 + i,
          apron: n.apron);
      _text(ctx, n.name, s.$1, s.$2 - r * 4.7);
    }
  }

  /// Squirrel behavior scripts — analytic in elapsed time [t] so all
  /// clients agree: ground scamper → freeze/look → tree climb → branch
  /// sit → roof leap → ridge run → gap inspection (reported) → nut.
  double _sqT = 0;

  void _poseSquirrels(double t) {
    _sqT = t;
    for (final s in _squirrels) {
      if (s.groundLen < 0) s.groundLen = _loopLen(s.ground);
      final u = ((t / s.period) + s.phase) % 1.0;
      if (u < 0.80) s.reported = false;

      if (u < 0.30) {
        // Ground scamper — fast laps with erratic darting.
        final d = (u / 0.30) * s.groundLen * 1.25;
        final p = _loopPoint(s.ground, d);
        final j = math.sin(d * 2.7 + s.idx * 9.0);
        s.x = p.$1 + j * 0.35;
        s.z = p.$2 + math.cos(d * 3.1 + s.idx) * 0.3;
        s.y = 0;
        s.moving = true;
        s.nut = false;
      } else if (u < 0.36) {
        // Freeze and look around.
        final p = _loopPoint(s.ground, s.groundLen * 1.25);
        s.x = p.$1;
        s.z = p.$2;
        s.y = 0;
        s.moving = false;
        s.nut = false;
      } else if (u < 0.44) {
        // Run to the tree base.
        final v = (u - 0.36) / 0.08;
        final p = _loopPoint(s.ground, s.groundLen * 1.25);
        s.x = p.$1 + (s.treeX - p.$1) * v;
        s.z = p.$2 + (s.treeZ - p.$2) * v;
        s.y = 0;
        s.moving = true;
        s.nut = false;
      } else if (u < 0.54) {
        // Climb the trunk to the branch.
        final v = (u - 0.44) / 0.10;
        final e = v * v * (3 - 2 * v);
        s.x = s.treeX + (s.branch.$1 - s.treeX) * e;
        s.z = s.treeZ + (s.branch.$3 - s.treeZ) * e;
        s.y = s.branch.$2 * e;
        s.moving = true;
        s.nut = false;
      } else if (u < 0.64) {
        // Sit on the branch, tail flicking.
        s.x = s.branch.$1 + math.sin(t * 1.7 + s.idx) * 0.08;
        s.z = s.branch.$3 + math.cos(t * 1.3) * 0.08;
        s.y = s.branch.$2;
        s.moving = false;
        s.nut = false;
      } else if (u < 0.70) {
        // Leap from branch to roof edge.
        final v = (u - 0.64) / 0.06;
        s.x = s.branch.$1 + (s.roofA.$1 - s.branch.$1) * v;
        s.z = s.branch.$3 + (s.roofA.$3 - s.branch.$3) * v;
        s.y = s.branch.$2 + (s.roofA.$2 - s.branch.$2) * v +
            math.sin(v * math.pi) * 1.2;
        s.moving = true;
        s.nut = false;
      } else if (u < 0.84) {
        // Run the roof ridge, then drift to the suspect spot.
        final v = u < 0.78
            ? (u - 0.70) / 0.08
            : 1.0 + (u - 0.78) / 0.06;
        final vv = v.clamp(0.0, 1.0);
        final from = u < 0.78 ? s.roofA : s.roofB;
        final to = u < 0.78 ? s.roofB : (s.spot.$1, s.spotY, s.spot.$2);
        s.x = from.$1 + (to.$1 - from.$1) * vv;
        s.z = from.$3 + (to.$3 - from.$3) * vv;
        s.y = s.spotY + math.sin(t * 9 + s.idx) * 0.03;
        s.moving = true;
        s.nut = false;
      } else if (u < 0.88) {
        // Inspect the hole/gap — report it to the hub once per cycle.
        s.x = s.spot.$1;
        s.z = s.spot.$2;
        s.y = s.spotY;
        s.moving = false;
        s.nut = false;
        if (!s.reported) {
          s.reported = true;
          _reportRoofGap(s);
        }
      } else if (u < 0.95) {
        // Leap down to the ground.
        final v = (u - 0.88) / 0.07;
        s.x = s.spot.$1 + (s.descend.$1 - s.spot.$1) * v;
        s.z = s.spot.$2 + (s.descend.$2 - s.spot.$2) * v;
        s.y = s.spotY * (1 - v) + math.sin(v * math.pi) * 0.8;
        s.moving = true;
        s.nut = false;
      } else {
        // Hide a nut — a moment of digging before the next round.
        s.x = s.descend.$1 + math.sin(t * 2.2) * 0.15;
        s.z = s.descend.$2 + math.cos(t * 1.9) * 0.15;
        s.y = 0;
        s.moving = false;
        s.nut = true;
      }
    }
  }

  /// Point at arc distance [d] along a closed local waypoint loop.
  (double, double) _loopPoint(List<(double, double)> loop, double d) {
    var len = 0.0;
    final segs = <double>[];
    for (var i = 0; i < loop.length; i++) {
      final a = loop[i], b = loop[(i + 1) % loop.length];
      final l = math.sqrt(math.pow(b.$1 - a.$1, 2) + math.pow(b.$2 - a.$2, 2));
      segs.add(l);
      len += l;
    }
    var rem = d % len;
    if (rem < 0) rem += len;
    for (var i = 0; i < loop.length; i++) {
      if (rem <= segs[i]) {
        final a = loop[i], b = loop[(i + 1) % loop.length];
        final v = segs[i] == 0 ? 0.0 : rem / segs[i];
        return (a.$1 + (b.$1 - a.$1) * v, a.$2 + (b.$2 - a.$2) * v);
      }
      rem -= segs[i];
    }
    return loop.first;
  }

  /// Total perimeter of a closed local waypoint loop.
  double _loopLen(List<(double, double)> loop) {
    var len = 0.0;
    for (var i = 0; i < loop.length; i++) {
      final a = loop[i], b = loop[(i + 1) % loop.length];
      len += math.sqrt(math.pow(b.$1 - a.$1, 2) + math.pow(b.$2 - a.$2, 2));
    }
    return len;
  }

  /// Mount-time world audit: the NPC patrol routes double as probes —
  /// any leg crossing a solid footprint, waypoint inside an obstacle, or
  /// building door without a clear approach is reported in the gaps panel.
  void _auditWorld() {
    if (_collides(_x, _z)) {
      _reportGap('player spawn inside an obstacle');
    }
    _ensureNpcPaths();
    for (final n in _npcs) {
      for (var i = 0; i < n.loop.length; i++) {
        final path = n.paths[i];
        for (var j = 1; j < path.length; j++) {
          final hit = _segWorldHit(path[j - 1].$1 + _offX,
              path[j - 1].$2 + _offZ, path[j].$1 + _offX,
              path[j].$2 + _offZ);
          if (hit != null) {
            _reportGap('${n.name} patrol clips $hit', finder: n.name);
            break;
          }
        }
        final a = n.loop[i];
        if (_collides(a.$1 + _offX, a.$2 + _offZ)) {
          _reportGap('${n.name} waypoint inside an obstacle', finder: n.name);
        }
      }
    }
    for (final b in _boxes) {
      if (!_enterable.contains(b.id)) continue;
      // Doors face south (+z); probe the approach just in front.
      if (_collides(b.x + _offX, b.z + _offZ + b.d / 2 + 1.0)) {
        _reportGap('no clear approach to ${b.label}');
      }
    }
    _renderGaps();
  }

  /// Field notes — finds reported by searching NPCs, kept separate
  /// from world gaps but flushed through the same report channel.
  final Set<String> _findSet = {};
  final List<String> _finds = [];

  /// Avatar finds stay local — they narrate in Field notes but don't
  /// go to the node's gap-report channel (that's for world defects).
  void _noteFind(String msg) {
    if (_findSet.add(msg)) {
      _finds.add(msg);
      _renderGaps();
    }
  }

  void _reportFind(String msg, {String? finder}) {
    if (finder != null) {
      _finderCounts[finder] = (_finderCounts[finder] ?? 0) + 1;
    }
    if (_findSet.add(msg)) {
      _finds.add(msg);
      _unreported.add(msg);
      _renderGaps();
    }
  }

  void _reportGap(String msg, {String? finder}) {
    if (finder != null) _finderCounts[finder] = (_finderCounts[finder] ?? 0) + 1;
    if (_gapSet.add(msg)) {
      _unreported.add(msg);
      _renderGaps();
    }
  }

  /// Squirrel roof-gap triage: each suspect spot accumulates findings;
  /// severity escalates low → medium → high as squirrels corroborate,
  /// and a spot already named by a non-squirrel gap report is marked as
  /// corroborating rather than inflating severity. Only severity
  /// changes produce a new report, so repeats dedupe naturally.
  void _reportRoofGap(_Squirrel s) {
    final label = s.spotLabel;
    final n = (_squirrelFindings[label] ?? 0) + 1;
    _squirrelFindings[label] = n;
    final corroborated = _gapSet.any((g) =>
        !g.startsWith('squirrel-') &&
        g.toLowerCase().contains(label.toLowerCase()));
    final severity = corroborated
        ? 'low (corroborates known gap)'
        : n >= 3
            ? 'high'
            : n == 2
                ? 'medium'
                : 'low';
    if (_squirrelSeverity[label] == severity) return;
    _squirrelSeverity[label] = severity;
    _reportGap(
        'squirrel-${s.idx} found a hole or gap near $label — '
        'nut cache compromised (roof integrity · $severity)',
        finder: 'squirrel-${s.idx}');
  }

  /// Batch pending gap reports to the node (which forwards to Control).
  Future<void> _flushGaps() async {
    if (_unreported.isEmpty) return;
    final batch = _unreported.toList();
    _unreported.clear();
    try {
      await api.post('/village/gaps$_qs', body: {'reports': batch});
    } catch (_) {
      // Keep them queued for the next flush on failure.
      _unreported.addAll(batch);
    }
  }

  /// Corner "known lands" overlay — the avatar's explored atlas cells
  /// plus every village on the map, with the current cell ringed.
  /// Redrawn every couple of seconds; cheap enough to run always.
  /// Click the corner minimap → full explored-lands atlas overlay.
  /// Only cells the avatar has visited render; villages, roads and
  /// resource nodes the avatar knows about are marked on top.
  bool _atlasOpen = false;
  HTMLDivElement? _atlasOverlay;
  HTMLCanvasElement? _atlasCanvas;

  void _toggleAtlas() {
    if (_atlasOpen) {
      _closeAtlas();
      return;
    }
    final host = _canvas.parentElement as HTMLDivElement?;
    if (host == null) return;
    final overlay = document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-atlas';
    final panel = document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-atlas-panel';
    final title = document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-atlas-title'
      ..textContent = 'Known Lands';
    final close = document.createElement('button') as HTMLButtonElement
      ..className = 'village-fp-atlas-close'
      ..type = 'button'
      ..textContent = '✕';
    close.onClick.listen((_) => _closeAtlas());
    final canvas = document.createElement('canvas') as HTMLCanvasElement
      ..className = 'village-fp-atlas-canvas';
    final w = math.min(720.0, (host.clientWidth - 60).clamp(280.0, 720.0));
    canvas.width = w.round();
    canvas.height = (w * 0.62).round();
    panel.appendChild(title);
    panel.appendChild(close);
    panel.appendChild(canvas);
    overlay.appendChild(panel);
    overlay.onClick.listen((e) {
      if (e.target == overlay) _closeAtlas();
    });
    host.appendChild(overlay);
    _atlasOverlay = overlay;
    _atlasCanvas = canvas;
    _atlasOpen = true;
    _drawAtlas();
  }

  void _closeAtlas() {
    _atlasOverlay?.remove();
    _atlasOverlay = null;
    _atlasCanvas = null;
    _atlasOpen = false;
  }

  void _drawAtlas() {
    final canvas = _atlasCanvas;
    if (canvas == null || !_atlasOpen) return;
    final ctx = canvas.getContext('2d');
    if (ctx is! CanvasRenderingContext2D) return;
    final raw = VillagePrefs.load()['explored'];
    drawKnownLandsMap(
      ctx,
      width: canvas.width.toDouble(),
      height: canvas.height.toDouble(),
      explored: raw is Map ? raw : const <String, dynamic>{},
      villages: [for (final t in _tiles) (gx: t.gx, gz: t.gy, name: t.name)],
      roads: _roads,
      terrain: _terrain,
      nodes: [for (final n in _nodes.values) n],
      heading: _yaw,
      exploredOnly: true,
      current: (
        ((_x + _tileHalf) / _tilePitch).floor(),
        ((_z + _tileHalf) / _tilePitch).floor(),
      ),
    );
  }

  void _drawKnownHud() {
    if (_atlasOpen) _drawAtlas();
    _updateStatus();
    if (!_knownMap.isConnected) return;
    final ctx = _knownMap.getContext('2d');
    if (ctx is! CanvasRenderingContext2D) return;
    final raw = VillagePrefs.load()['explored'];
    final explored =
        raw is Map ? raw : const <String, dynamic>{};
    drawKnownLandsMap(
      ctx,
      width: _knownMap.width.toDouble(),
      height: _knownMap.height.toDouble(),
      explored: explored,
      villages: [
        for (final t in _tiles) (gx: t.gx, gz: t.gy, name: t.name),
      ],
      roads: _roads,
      terrain: _terrain,
      nodes: [for (final n in _nodes.values) n],
      heading: _yaw,
      current: (
        ((_x + _tileHalf) / _tilePitch).floor(),
        ((_z + _tileHalf) / _tilePitch).floor(),
      ),
    );
  }

  /// Journal toggle — the narrative/gap log stays off-screen until
  /// asked for; the button badge counts open items (gaps + finds).
  void _toggleJournal() {
    if (_gaps.hasAttribute('hidden')) {
      _gaps.removeAttribute('hidden');
      _journalBtn.classList.add('active');
    } else {
      _gaps.setAttribute('hidden', '');
      _journalBtn.classList.remove('active');
    }
  }

  String _lastJournalLabel = '';
  String _lastGapsText = '';

  void _renderGaps() {
    final open = _gapSet.length + _finds.length;
    final journalLabel =
        open > 0 ? 'Journal ($open)' : 'Journal';
    if (journalLabel != _lastJournalLabel) {
      _lastJournalLabel = journalLabel;
      _journalBtn.textContent = journalLabel;
    }
    // Per-character coverage: each explorer's progress through its
    // current sweep cycle.
    final survey = [
      for (final n in _npcs)
        if (n.explorer && n.cycle > 0)
          '${n.name} ${n.explorerWest ? 'west' : 'east'} '
              '${(n.sweepProgress * 100).round()}%',
    ];
    final surveyLine =
        survey.isEmpty ? '' : 'Survey: ${survey.join(' · ')}';
    final findsLine = _finds.isEmpty
        ? ''
        : 'Field notes (${_finds.length}):\n'
            '${_finds.reversed.take(4).toList().reversed.join('\n')}';
    final text = _gapSet.isEmpty
        ? [surveyLine, findsLine]
            .where((s) => s.isNotEmpty)
            .join('\n')
        : [
            'World gaps (${_gapSet.length}):'
            '${_finderLine()}\n${_gapSet.join('\n')}',
            surveyLine,
            findsLine,
          ].where((s) => s.isNotEmpty).join('\n');
    // textContent assignment mutates the DOM even when identical —
    // skip the write when the journal content hasn't changed.
    if (text != _lastGapsText) {
      _lastGapsText = text;
      _gaps.textContent = text;
    }
  }

  String _finderLine() {
    final top = _finderCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return top.isEmpty
        ? ''
        : '\nTop finders: ${top.take(3).map((e) => '${e.key} (${e.value})').join(', ')}';
  }

  /// Live probe: every ~400ms check whether any NPC has ended up inside
  /// solid geometry or is overlapping another villager.
  void _npcGapTick() {
    for (final n in _npcs) {
      if (n.loop.isEmpty) continue;
      for (final t in _tiles) {
        for (final b in _boxes) {
          if (!b.solid || b.y0 > 1.2) continue;
          if ((n.x + _offX - (b.x + t.ox)).abs() < b.w / 2 &&
              (n.z + _offZ - (b.z + t.oz)).abs() < b.d / 2) {
            _reportGap('${n.name} inside ${b.id.isEmpty ? 'fence' : b.id}', finder: n.name);
            break;
          }
        }
      }
    }
    for (var i = 0; i < _npcs.length; i++) {
      for (var j = i + 1; j < _npcs.length; j++) {
        final a = _npcs[i], b = _npcs[j];
        if (a.loop.isEmpty || b.loop.isEmpty) continue;
        final d = math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.z - b.z, 2));
        final key = '$i:$j';
        if (d < 0.45) {
          // Brief crossings aren't gaps — only sustained overlap counts.
          final c = (_overlapTicks[key] ?? 0) + 1;
          _overlapTicks[key] = c;
          if (c >= 5) {
            _reportGap('${a.name} overlaps ${b.name}', finder: a.name);
          }
        } else {
          _overlapTicks.remove(key);
        }
      }
    }
    _renderGaps();
  }

  /// Consecutive overlap ticks per NPC pair — crossings that resolve
  /// quickly are normal traffic, not world gaps.
  final Map<String, int> _overlapTicks = {};

  /// First solid box a segment passes through (player-radius margin), or
  /// null. Mirrors [_collides]' height rule.
  String? _segWorldHit(double x1, double z1, double x2, double z2) {
    const r = 0.35;
    for (final tile in _tiles) {
      for (final b in _boxes) {
        if (!b.solid || b.y0 > 1.2) continue;
        if (_segHitsRect(
            x1, z1, x2, z2,
            b.x + tile.ox - b.w / 2 - r, b.z + tile.oz - b.d / 2 - r,
            b.x + tile.ox + b.w / 2 + r, b.z + tile.oz + b.d / 2 + r)) {
          return b.id;
        }
      }
      for (var i = 0; i < _trees.length; i++) {
        final t = _trees[i];
        if (_segDistToPoint(x1, z1, x2, z2, t.$1 + tile.ox, t.$2 + tile.oz) <
            (_kindRadius[t.$3] ?? 1.4) * 0.8 + r) {
          return 'tree${i + 1} (${t.$3}) foliage';
        }
      }
    }
    return null;
  }

  /// True when the camera→[tx]/[tz] sight line passes through a solid
  /// obstacle at body height — used to hide avatars/NPCs behind buildings.
  bool _occluded(double tx, double tz) {
    for (final tile in _tiles) {
      for (final b in _boxes) {
        if (!b.solid) continue;
        // Only geometry overlapping a standing avatar's height (0–2u) occludes.
        if (b.y0 > 2.0 || b.y0 + b.h < 0.1) continue;
        if (_segHitsRect(
            _x, _z, tx, tz,
            b.x + tile.ox - b.w / 2 - 0.05,
            b.z + tile.oz - b.d / 2 - 0.05,
            b.x + tile.ox + b.w / 2 + 0.05,
            b.z + tile.oz + b.d / 2 + 0.05)) {
          return true;
        }
      }
      // Tree foliage approximated as circles around each trunk.
      for (final t in _trees) {
        if (_segDistToPoint(_x, _z, tx, tz, t.$1 + tile.ox, t.$2 + tile.oz) <
            (_kindRadius[t.$3] ?? 1.4) * 0.8) {
          return true;
        }
      }
    }
    return false;
  }

  /// 2D segment vs axis-aligned rect (slab test).
  static bool _segHitsRect(double x1, double z1, double x2, double z2,
      double rx0, double rz0, double rx1, double rz1) {
    final dx = x2 - x1, dz = z2 - z1;
    var t0 = 0.0, t1 = 1.0;
    for (final axis in [
      (x1, dx, rx0, rx1),
      (z1, dz, rz0, rz1),
    ]) {
      if (axis.$2.abs() < 1e-9) {
        if (axis.$1 < axis.$3 || axis.$1 > axis.$4) return false;
      } else {
        var ta = (axis.$3 - axis.$1) / axis.$2;
        var tb = (axis.$4 - axis.$1) / axis.$2;
        if (ta > tb) {
          final tmp = ta;
          ta = tb;
          tb = tmp;
        }
        t0 = math.max(t0, ta);
        t1 = math.min(t1, tb);
        if (t0 > t1) return false;
      }
    }
    return true;
  }

  /// Distance from point (px,pz) to segment (x1,z1)-(x2,z2).
  static double _segDistToPoint(
      double x1, double z1, double x2, double z2, double px, double pz) {
    final dx = x2 - x1, dz = z2 - z1;
    final len2 = dx * dx + dz * dz;
    if (len2 < 1e-9) return math.sqrt(math.pow(px - x1, 2) + math.pow(pz - z1, 2));
    var t = ((px - x1) * dx + (pz - z1) * dz) / len2;
    t = t.clamp(0.0, 1.0);
    final cx = x1 + dx * t, cz = z1 + dz * t;
    return math.sqrt(math.pow(px - cx, 2) + math.pow(pz - cz, 2));
  }

  /// Chimney smoke: a looping column of soft grey puffs rising and
  /// drifting downwind from the hall chimney top.
  void _drawSmoke(CanvasRenderingContext2D ctx, double w, double h, double t) {
    const chimneyTop = 4.6;
    for (var i = 0; i < 8; i++) {
      final phase = (t * 0.22 + i / 8) % 1.0;
      final sx = 1.6 + phase * 1.4 + math.sin(phase * 6 + i) * 0.15 + _offX;
      final sy = chimneyTop + phase * 3.2;
      final sz = -11.7 + phase * 0.5 + _offZ;
      final p = _project([sx, sy, sz], w, h);
      if (p == null) continue;
      final dx = sx - _x, dz = sz - _z;
      final depth = math.sqrt(dx * dx + dz * dz).clamp(0.5, 60);
      final r = ((h / _fov) / depth * (0.18 + phase * 0.4)).clamp(2.0, 14.0);
      _ellipse(ctx, p.$1, p.$2, r, r * 0.8,
          'rgba(200,200,205,${((1 - phase) * 0.4).toStringAsFixed(2)})');
    }
  }

  // ------------------------------------------------------------------
  // Villager figure — shared billboard renderer for avatars + NPCs.
  // Proportions scale with body type; [phase] drives the walk cycle and
  // idle breathing; [faceCamera] hides facial features from behind.
  // ------------------------------------------------------------------

  static const _hats = ['cap', 'hood', 'straw'];

  String _pick(List<String> list, String seed) =>
      list[_hash(seed) % list.length];

  /// Delegates to the shared figure painter (village_figure.dart) so the
  /// tavern interior renders identical people.
  void _figure(
    CanvasRenderingContext2D ctx,
    double sx,
    double sy,
    double r, {
    required String coat,
    required String seed,
    required double bw,
    required double bh,
    required double phase,
    required bool moving,
    required bool faceCamera,
    String? skin,
    String? hair,
    String? hat,
    String? accent,
    String? species,
    String? task,
    double? taskPhase,
    String? apron,
  }) {
    paintVillageFigure(ctx, sx, sy, r,
        coat: coat,
        seed: seed,
        bw: bw,
        bh: bh,
        phase: phase,
        moving: moving,
        faceCamera: faceCamera,
        skin: skin,
        hair: hair,
        hat: hat,
        accent: accent,
        species: species,
        task: task,
        taskPhase: taskPhase,
        apron: apron);
  }
  /// Render position for a track at time [t] — extrapolates along the
  /// smoothed velocity, capped so stale tracks don't run away.
  static (double, double) _trackPos(_AvatarTrack tr, double t) {
    var ex = t - tr.tCur;
    if (ex < 0) ex = 0;
    if (ex > 8) ex = 8;
    return (tr.x + tr.vx * ex, tr.z + tr.vz * ex);
  }

  void _drawAvatars(
      CanvasRenderingContext2D ctx, double w, double h, double t) {
    for (final entry in _avatarTracks.entries) {
      final tr = entry.value;
      final meta = tr.meta;
      if (meta.isEmpty) continue;
      if (t - tr.lastSeen > 12) continue; // ghost expiry
      // Never draw yourself — presence echoes our own position back
      // and "I am it, I am the avatar" means no body in first person.
      // Key match is authoritative; the distance check covers the
      // brief window before the first presence post resolves _myKey.
      if (entry.key == _myKey) continue;
      final (px, pz) = _trackPos(tr, t);
      if (_occluded(px, pz)) continue;
      final selfDist =
          math.sqrt(math.pow(px - _x, 2) + math.pow(pz - _z, 2));
      if (selfDist < 0.5) continue;
      final p = meta;
      final s = _project([px, 0.0, pz], w, h);
      if (s == null) continue;
      final dx = px - _x, dy = 1.0 - _eyeHeight, dz = pz - _z;
      final depth = dx * _fx + dy * _fy + dz * _fz;
      final r = (0.3 / depth) * (h / _fov);
      // Avatar prefs from presence: custom coat colour + body proportions.
      final appearance = (p['appearance'] as Map?)?.cast<String, dynamic>();
      final bodyColor = appearance?['coat']?.toString().isNotEmpty == true
          ? appearance!['coat'].toString()
          : entry.key == _myKey
              ? '#2f6f3f'
              : (theme.avatarPalette.isEmpty
                  ? _avatarColor(entry.key)
                  : theme.avatarPalette[
                      _hash(entry.key) % theme.avatarPalette.length]);
      var (bw, bh) = switch (appearance?['body']?.toString()) {
        'stocky' => (1.25, 0.85),
        'tall' => (0.9, 1.2),
        'lanky' => (0.8, 1.35),
        _ => (1.0, 1.0),
      };
      // Species from the avatar's home-village theme (posted in
      // presence); fall back to the theme of the tile they're standing
      // in, then home. Gnomes get stockier proportions.
      final speciesTheme = meta['theme']?.toString() ??
          _tileAt(px, pz)?.theme ??
          _tiles
              .firstWhere((t) => t.self, orElse: () => _tiles.first)
              .theme;
      final species = speciesTheme == 'fairy' ? 'fairy' : 'gnome';
      if (species == 'gnome') {
        bw *= 1.2;
        bh *= 0.85;
      }
      // Facing: smoothed presence 'ry' vs direction to camera — draw
      // the back of the head (hair) when the avatar faces away.
      var faceCamera = true;
      if (tr.hasRy) {
        final ry = tr.ry;
        final cdx = _x - px, cdz = _z - pz;
        final d = math.sqrt(cdx * cdx + cdz * cdz);
        if (d > 0.01) {
          faceCamera =
              (math.sin(ry) * cdx - math.cos(ry) * cdz) / d > -0.15;
        }
      }
      final speed = tr.speed;
      final phase =
          t * (1.6 + speed * 5.0) + (_hash(entry.key) % 628) / 100.0;
      _figure(ctx, s.$1, s.$2, r,
          coat: bodyColor,
          seed: entry.key,
          bw: bw,
          bh: bh,
          phase: phase,
          moving: speed > 0.12,
          faceCamera: faceCamera,
          skin: appearance?['skin']?.toString(),
          hair: appearance?['hair']?.toString(),
          hat: appearance?['hat']?.toString(),
          accent: appearance?['accent']?.toString(),
          species: species);
      final origin = p['origin']?.toString();
      _text(
          ctx,
          origin == null || origin.isEmpty
              ? (p['name'] ?? '?').toString()
              : '${p['name']} · $origin',
          s.$1,
          s.$2 - r * 4.7);
    }
  }

  /// Small birds crossing the sky — two-stroke 'w' flapping silhouette.
  void _drawBirds(CanvasRenderingContext2D ctx, double w, double h, double t,
      double horizon) {
    for (var i = 0; i < 3; i++) {
      final span = w + 120;
      final bx = ((i * 0.37 + t * (0.008 + i * 0.003)) % 1.0) * span - 60;
      final by = horizon * (0.12 + i * 0.09) +
          math.sin(t * 0.7 + i * 2.1) * 6;
      final flap = math.sin(t * 7 + i * 1.7) * 0.35 + 0.65;
      final r = (h * 0.012).clamp(4.0, 9.0);
      // Tiny body between the wings — reads as a bird, not a dart.
      _ellipse(ctx, bx, by, r * 0.55, r * 0.3, 'rgba(45,55,66,0.6)');
      ctx.beginPath();
      ctx.moveTo(bx - r, by);
      ctx.quadraticCurveTo(bx - r * 0.4, by - r * flap, bx, by);
      ctx.quadraticCurveTo(bx + r * 0.4, by - r * flap, bx + r, by);
      ctx.strokeStyle = 'rgba(40,50,60,0.55)'.toJS;
      ctx.lineWidth = 1.4;
      ctx.stroke();
    }
  }

  /// Ground-foraging birds: hop between seed points on the grass and
  /// peck when paused. Drawn as small ground billboards — body, head,
  /// beak — with a peck dip while stationary.
  void _drawForageBirds(CanvasRenderingContext2D ctx, double w, double h) {
    for (final n in _forageBirds) {
      final wx = n.x + _offX, wz = n.z + _offZ;
      if (_occluded(wx, wz)) continue;
      // Peck dip: head lowers while paused.
      final peck = n.moving ? 0.0 : (math.sin(_lastT * 6 + n.phase) > 0.4 ? 1.0 : 0.0);
      final bobY = n.moving ? math.sin(n.bob) * 0.05 : 0.0;
      final s = _project([wx, 0.14 + bobY, wz], w, h);
      if (s == null) continue;
      final dx = wx - _x, dz = wz - _z;
      final depth = math.sqrt(dx * dx + dz * dz).clamp(0.5, 60);
      final r = (0.11 / depth) * (h / _fov);
      if (r < 1.0) continue;
      final bodyY = s.$2 - r * 0.4;
      // Body — back darker, belly lighter, with a soft underside.
      _ellipse(ctx, s.$1, bodyY, r * 1.5, r * 0.9, 'rgba(96,86,102,0.95)');
      _ellipse(ctx, s.$1 + r * 0.15, bodyY + r * 0.35, r * 1.1, r * 0.5,
          'rgba(150,138,158,0.85)');
      // Folded wing — a darker teardrop along the flank.
      ctx.beginPath();
      ctx.ellipse(s.$1 - r * 0.3, bodyY - r * 0.15, r * 0.85, r * 0.5,
          -0.35, 0, math.pi * 2);
      ctx.fillStyle = 'rgba(70,60,80,0.9)'.toJS;
      ctx.fill();
      // Legs — two thin strokes to the ground when not pecking low.
      ctx.strokeStyle = 'rgba(210,160,80,0.9)'.toJS;
      ctx.lineWidth = math.max(0.6, r * 0.1);
      for (final lx in [-0.3, 0.3]) {
        ctx.beginPath();
        ctx.moveTo(s.$1 + r * lx, bodyY + r * 0.75);
        ctx.lineTo(s.$1 + r * lx, s.$2 + r * 0.15);
        ctx.stroke();
      }
      // Head + beak; dips forward when pecking. Eye catches the light.
      final headX = s.$1 + r * 1.2, headY = bodyY - r * (0.9 - peck * 0.5);
      _circle(ctx, headX, headY, r * 0.55, 'rgba(96,86,102,0.95)');
      _circle(ctx, headX + r * 0.15, headY - r * 0.18, r * 0.14,
          '#f0e8d8');
      _circle(ctx, headX + r * 0.18, headY - r * 0.18, r * 0.08,
          '#2a2018');
      ctx.beginPath();
      ctx.moveTo(headX + r * 0.4, headY);
      ctx.lineTo(headX + r * 1.1, headY + r * 0.25 + peck * r * 0.8);
      ctx.strokeStyle = 'rgba(230,180,80,0.9)'.toJS;
      ctx.lineWidth = math.max(0.8, r * 0.18);
      ctx.stroke();
      // Tail — three graduated feathers fanned slightly.
      for (var i = -1; i <= 1; i++) {
        ctx.beginPath();
        ctx.moveTo(s.$1 - r * 1.3, bodyY + i * r * 0.15);
        ctx.lineTo(s.$1 - r * (2.0 + i.abs() * 0.15),
            bodyY - r * 0.3 + i * r * 0.35);
        ctx.strokeStyle = i == 0
            ? 'rgba(96,86,102,0.9)'.toJS
            : 'rgba(70,60,80,0.85)'.toJS;
        ctx.lineWidth = math.max(0.8, r * (0.2 - i.abs() * 0.04));
        ctx.stroke();
      }
    }
  }

  /// Inspectable ground objects seeded beside explorer sweep routes —
  /// herb patches, berry clusters, crates, notices, mushroom rings.
  /// Drawn as small ground props; inspected ones fade to show they've
  /// been picked over this visit.
  void _drawGroundObjects(CanvasRenderingContext2D ctx, double w, double h) {
    final objects = <_GroundObject>[..._looseObjects];
    for (final n in _npcs) {
      objects.addAll(n.objects);
    }
    for (final o in objects) {
        final wx = o.x + _offX, wz = o.z + _offZ;
        if (_occluded(wx, wz)) continue;
        final p = _project([wx, 0.1, wz], w, h);
        if (p == null) continue;
        final dx = wx - _x, dz = wz - _z;
        final depth = math.sqrt(dx * dx + dz * dz).clamp(0.5, 60);
        final r = (0.16 / depth) * (h / _fov);
        if (r < 1.2) continue;
        final fade = o.inspected ? '55' : 'cc'; // hex alpha suffix
        switch (o.kind) {
          case 'herbs':
            for (var i = -1; i <= 1; i++) {
              _ellipse(ctx, p.$1 + i * r * 0.7, p.$2 - r * 0.3,
                  r * 0.45, r * 0.9, 'rgba(78,154,68,$fade)');
            }
          case 'berries':
            for (var i = 0; i < 3; i++) {
              _circle(ctx, p.$1 + (i - 1) * r * 0.8,
                  p.$2 - r * (0.4 + (i % 2) * 0.3), r * 0.4,
                  'rgba(176,58,74,$fade)');
            }
          case 'crate':
            ctx.fillStyle = 'rgba(138,111,77,$fade)'.toJS;
            ctx.fillRect(p.$1 - r, p.$2 - r * 0.8, r * 2, r * 1.4);
            ctx.strokeStyle = 'rgba(90,70,45,$fade)'.toJS;
            ctx.lineWidth = 1;
            ctx.strokeRect(p.$1 - r, p.$2 - r * 0.8, r * 2, r * 1.4);
          case 'notice':
            ctx.strokeStyle = 'rgba(120,95,60,$fade)'.toJS;
            ctx.lineWidth = math.max(1.0, r * 0.15);
            ctx.beginPath();
            ctx.moveTo(p.$1, p.$2);
            ctx.lineTo(p.$1, p.$2 - r * 1.6);
            ctx.stroke();
            ctx.fillStyle = 'rgba(200,176,136,$fade)'.toJS;
            ctx.fillRect(p.$1 - r * 0.7, p.$2 - r * 1.9, r * 1.4, r * 0.9);
          default: // mushrooms
            for (var i = 0; i < 3; i++) {
              _ellipse(ctx, p.$1 + (i - 1) * r * 0.8, p.$2 - r * 0.35,
                  r * 0.5, r * 0.4, 'rgba(216,200,160,$fade)');
              _ellipse(ctx, p.$1 + (i - 1) * r * 0.8, p.$2 - r * 0.75,
                  r * 0.28, r * 0.22, 'rgba(150,90,70,$fade)');
            }
        }
    }
  }

  /// Birds that land on village fixtures — signpost tops and the well
  /// roof — then take off again. Each runs a deterministic cycle so all
  /// windows agree: fly across, descend, perch, ascend, fly back.
  static const _perchSpots = <(double, double, double)>[
    (1.9, 1.45, -6.9), // sign_n top
    (-1.9, 1.45, 6.9), // sign_s top
    (0.0, 2.5, -2.0), // well roof
  ];

  void _drawPerchedBirds(CanvasRenderingContext2D ctx, double w, double h,
      double t) {
    for (var i = 0; i < _perchSpots.length; i++) {
      final raw = _perchSpots[i];
      final spot = (raw.$1 + _offX, raw.$2, raw.$3 + _offZ);
      final period = 34.0 + i * 9.0;
      final f = ((t + i * 13.7) % period) / period;

      // Window fractions: fly out, descend, perch, ascend, fly back.
      const flyOut = 0.42, descend = 0.52, perchEnd = 0.78, ascend = 0.88;

      // Perch screen position (world → screen).
      final ps = _project([spot.$1, spot.$2, spot.$3], w, h);
      if (ps == null) continue;
      final pdx = spot.$1 - _x, pdz = spot.$3 - _z;
      final pdepth = math.sqrt(pdx * pdx + pdz * pdz).clamp(0.5, 60);
      final pr = (0.16 / pdepth) * (h / _fov);
      if (pr < 1.2) continue;

      double bx, by;
      var perched = false;
      var flap = 0.0;
      if (f < flyOut) {
        // Flying out across the sky, left → right.
        final u = f / flyOut;
        bx = -60 + u * (w + 120);
        by = (h * 0.14) + i * h * 0.05 + math.sin(t * 3 + i) * 5;
        flap = math.sin(t * 8 + i * 2) * 0.4 + 0.6;
      } else if (f < descend) {
        // Glide down toward the perch.
        final u = (f - flyOut) / (descend - flyOut);
        bx = w + 60 - u * (w + 60 - ps.$1);
        by = h * 0.16 + i * h * 0.05 -
            u * (h * 0.16 + i * h * 0.05 - ps.$2);
        flap = 0.5;
      } else if (f < perchEnd) {
        // Perched — folded silhouette, occasional hop.
        bx = ps.$1;
        by = ps.$2 + math.sin(t * 2.2 + i * 3) * 0.8;
        perched = true;
      } else if (f < ascend) {
        // Climb back to the sky.
        final u = (f - perchEnd) / (ascend - perchEnd);
        bx = ps.$1 + u * (w * 0.3 - ps.$1) * -1;
        by = ps.$2 - u * (ps.$2 - h * 0.15);
        flap = 0.6;
      } else {
        // Flying back right → left.
        final u = (f - ascend) / (1 - ascend);
        bx = w * 0.3 + u * (w + 120 - w * 0.3) * -1 + (w + 60);
        bx = w + 60 - u * (w + 120);
        by = h * 0.15 + i * h * 0.05 + math.sin(t * 3 + i) * 5;
        flap = math.sin(t * 8 + i * 2) * 0.4 + 0.6;
      }

      if (perched) {
        // Folded bird: plump body + head + tail flick.
        final flick = math.sin(t * 1.7 + i * 5) > 0.92 ? 3.0 : 0.0;
        _ellipse(ctx, bx, by, pr * 1.4, pr * 1.1, 'rgba(50,45,55,0.85)');
        _circle(ctx, bx + pr * 1.1, by - pr * 0.7, pr * 0.7,
            'rgba(50,45,55,0.85)');
        ctx.beginPath();
        ctx.moveTo(bx - pr * 1.2, by);
        ctx.lineTo(bx - pr * 2.2, by - pr * 0.4 - flick);
        ctx.strokeStyle = 'rgba(50,45,55,0.85)'.toJS;
        ctx.lineWidth = pr * 0.5;
        ctx.stroke();
      } else {
        final r = (h * 0.012).clamp(4.0, 9.0);
        ctx.beginPath();
        ctx.moveTo(bx - r, by);
        ctx.quadraticCurveTo(bx - r * 0.4, by - r * flap, bx, by);
        ctx.quadraticCurveTo(bx + r * 0.4, by - r * flap, bx + r, by);
        ctx.strokeStyle = 'rgba(40,50,60,0.55)'.toJS;
        ctx.lineWidth = 1.4;
        ctx.stroke();
      }
    }
  }

  /// Fairy-village ambience: glowing mushrooms dotting the lanes and
  /// fireflies drifting on sine paths. Billboards like avatars, with the
  /// same occlusion test.
  static const _mushrooms = <(double, double, double, int)>[
    (-3, 6, 0.55, 0xE85A5A),
    (5, -6, 0.5, 0xF2B84A),
    (-9, -3, 0.6, 0xC86AE8),
    (7, 9, 0.5, 0xE85A5A),
    (-12, 8, 0.55, 0xF2B84A),
    (3, -12, 0.6, 0xE85A5A),
    (12, -4, 0.5, 0xC86AE8),
    (-6, -12.5, 0.55, 0xF2B84A),
    (9, 12, 0.6, 0xE85A5A),
    (-14, -9, 0.5, 0xC86AE8),
  ];

  void _drawFairyProps(CanvasRenderingContext2D ctx, double w, double h,
      double t, _Tile tile) {
    final ox = tile.ox, oz = tile.oz;
    // Mushrooms: stem + dome cap + soft glow, billboarded at ground point.
    for (final m in _mushrooms) {
      final mx = m.$1 + ox, mz = m.$2 + oz;
      if (_occluded(mx, mz)) continue;
      final s = _project([mx, 0.35 * m.$3, mz], w, h);
      if (s == null) continue;
      final dx = mx - _x, dz = mz - _z;
      final depth = math.sqrt(dx * dx + dz * dz).clamp(0.5, 60);
      final r = (0.22 * m.$3 / depth) * (h / _fov);
      if (r < 1.5) continue;
      // Glow halo.
      _ellipse(ctx, s.$1, s.$2 - r * 0.4, r * 2.4, r * 1.6,
          'rgba(255,225,140,0.18)');
      // Stem.
      _roundRect(ctx, s.$1 - r * 0.22, s.$2 - r * 0.5, r * 0.44, r * 0.9,
          r * 0.2, '#f5e6c8');
      // Cap dome.
      _ellipse(ctx, s.$1, s.$2 - r * 0.55, r * 0.95, r * 0.62,
          _css(m.$4));
      // Cap dots.
      _circle(ctx, s.$1 - r * 0.35, s.$2 - r * 0.75, r * 0.14, '#fff3d8');
      _circle(ctx, s.$1 + r * 0.3, s.$2 - r * 0.85, r * 0.12, '#fff3d8');
    }
    // Fireflies: pulsing dots wandering slow lissajous paths.
    for (var i = 0; i < 14; i++) {
      final fx = -12 + ((i * 5.3) % 24) + math.sin(t * 0.4 + i * 1.9) * 1.6;
      final fz = -12 + ((i * 7.1 + 3) % 24) + math.cos(t * 0.33 + i * 2.3) * 1.6;
      final fy = 0.7 + math.sin(t * 0.8 + i) * 0.45;
      final wx = fx + ox, wz = fz + oz;
      if (_occluded(wx, wz)) continue;
      final s = _project([wx, fy, wz], w, h);
      if (s == null) continue;
      final pulse = 0.35 + 0.3 * math.sin(t * 2.4 + i * 1.3);
      _ellipse(ctx, s.$1, s.$2, 7, 7, 'rgba(255,240,150,0.15)');
      _circle(ctx, s.$1, s.$2, 1.8 + pulse * 1.2, 'rgba(255,246,190,$pulse)');
    }
  }

  /// Soft dark edges to focus the scene.
  void _drawVignette(CanvasRenderingContext2D ctx, double w, double h) {
    final g = ctx.createRadialGradient(
        w / 2, h / 2, math.min(w, h) * 0.42, w / 2, h / 2,
        math.max(w, h) * 0.75);
    g.addColorStop(0, 'rgba(0,0,0,0)');
    g.addColorStop(1, 'rgba(10,20,10,0.28)');
    ctx.fillStyle = g;
    ctx.fillRect(0, 0, w, h);
  }

  /// Ambient villagers — richer figures via the shared [_figure] renderer.
  void _drawNpcs(CanvasRenderingContext2D ctx, double w, double h, double t) {
    for (var i = 0; i < _npcs.length; i++) {
      final n = _npcs[i];
      if (n.loop.isEmpty) continue;
      final wx = n.x + _offX, wz = n.z + _offZ;
      if (_occluded(wx, wz)) continue;
      final bobY = n.moving ? math.sin(n.bob) * 0.06 : 0.0;
      final s = _project([wx, bobY, wz], w, h);
      if (s == null) continue;
      final dx = wx - _x, dy = 0.0 - _eye, dz = wz - _z;
      final depth = dx * _fx + dy * _fy + dz * _fz;
      final r = (0.3 / depth) * (h / _fov);
      final seed = 'npc$i';
      final coat = theme.npcPalette.isEmpty
          ? '#8a8a96'
          : theme.npcPalette[i % theme.npcPalette.length];
      final bw0 = 0.9 + (_hash('$seed:w') % 30) / 100.0; // 0.90–1.19
      final bh0 = 0.9 + (_hash('$seed:h') % 35) / 100.0; // 0.90–1.24
      final hatRoll = _hash('$seed:hat') % 10;
      // NPCs belong to the home village — its theme picks the species.
      final species = _tiles
              .firstWhere((t) => t.self, orElse: () => _tiles.first)
              .species;
      var bw = bw0, bh = bh0;
      if (species == 'gnome') {
        bw *= 1.2;
        bh *= 0.85;
      }
      _figure(ctx, s.$1, s.$2, r,
          coat: coat,
          seed: seed,
          bw: bw,
          bh: bh,
          phase: n.moving ? n.bob : t * 0.8 + i,
          moving: n.moving,
          faceCamera: true,
          hat: hatRoll < 3 ? _pick(_hats, '$seed:hatpick') : null,
          species: species);
      _text(ctx, n.name, s.$1, s.$2 - r * 4.7);
    }
  }

  /// Squirrels — tiny critters with a curled tail. Pose comes from
  /// [_poseSquirrels] (x/z local, y = height above ground); the ground
  /// shadow is always projected at y=0 so climbs and roof-runs read.
  void _drawSquirrels(CanvasRenderingContext2D ctx, double w, double h) {
    for (final s in _squirrels) {
      final wx = s.x + _offX, wz = s.z + _offZ;
      if (_occluded(wx, wz)) continue;
      final bobY = s.moving ? math.sin(_sqT * 11 + s.idx * 3) * 0.05 : 0.0;
      // Shadow stays on the ground plane.
      final sh = _project([wx, 0.35, wz], w, h);
      final s3 = _project([wx, s.y + 0.35 + bobY, wz], w, h);
      if (s3 == null) continue;
      final dx = wx - _x, dz = wz - _z;
      final depth = math.sqrt(dx * dx + dz * dz).clamp(0.5, 60);
      final r = (0.14 / depth) * (h / _fov);
      if (r < 1.5) continue;
      if (sh != null) {
        _ellipse(ctx, sh.$1, sh.$2 + r * 0.5, r * 1.1, r * 0.4,
            'rgba(0,0,0,0.22)');
      }
      // Curled tail (big arc behind the body) with a pale tip.
      ctx.beginPath();
      ctx.arc(s3.$1 - r * 0.7, s3.$2 - r * 0.2, r * 0.75, -0.6, 2.4);
      ctx.strokeStyle = '#a0522d'.toJS;
      ctx.lineWidth = r * 0.55;
      ctx.stroke();
      ctx.beginPath();
      ctx.arc(s3.$1 - r * 0.7, s3.$2 - r * 0.2, r * 0.75, 1.6, 2.4);
      ctx.strokeStyle = '#d8a878'.toJS;
      ctx.lineWidth = r * 0.3;
      ctx.stroke();
      // Body — warm brown with a cream belly.
      _ellipse(ctx, s3.$1, s3.$2 - r * 0.35, r * 0.85, r * 0.6, '#b5651d');
      _ellipse(ctx, s3.$1 + r * 0.15, s3.$2 - r * 0.15, r * 0.55, r * 0.35,
          '#e8c898');
      // Head with a lighter muzzle + dark eye.
      _circle(ctx, s3.$1 + r * 0.75, s3.$2 - r * 0.75, r * 0.45, '#c97b3d');
      _ellipse(ctx, s3.$1 + r * 0.95, s3.$2 - r * 0.62, r * 0.22, r * 0.16,
          '#e8c898');
      _circle(ctx, s3.$1 + r * 0.72, s3.$2 - r * 0.85, r * 0.07, '#1c1410');
      // Ear twitch while paused.
      if (!s.moving) {
        _circle(ctx, s3.$1 + r * 0.85, s3.$2 - r * 1.15, r * 0.18, '#8a4a1d');
      }
      // Hidden nut while caching.
      if (s.nut && sh != null) {
        _ellipse(ctx, sh.$1 + r * 0.9, sh.$2 + r * 0.1, r * 0.4, r * 0.3,
            '#7a4a1d');
      }
    }
  }

  void _updateHint() {
    final spot = _nearestInspectable();
    final hit = _nearestEnterable();
    final inspect = spot != null &&
        (hit == null ? spot.$2 < 2.0 : spot.$2 < 1.8);
    _hint.textContent = inspect
        ? 'Spot: ${spot.$1.label} — press E to inspect'
        : hit == null
            ? (_wander
                ? 'Drag to look · WASD · E enters · V wander'
                : 'Drag to look · WASD to walk · arrows turn · E enters')
            : 'Near: ${hit.$2} — press E to enter';
  }

  void _resize() {
    final w = _canvas.clientWidth.toDouble();
    final h = _canvas.clientHeight.toDouble();
    if (w <= 0 || h <= 0) return;
    final dpr = window.devicePixelRatio.toDouble();
    final pw = (w * dpr).round(), ph = (h * dpr).round();
    if (_canvas.width != pw || _canvas.height != ph) {
      _canvas.width = pw;
      _canvas.height = ph;
    }
  }

  // ------------------------------------------------------------------
  // Presence
  // ------------------------------------------------------------------

  /// Park the avatar (and its saved resume point) just outside [id]'s
  /// door, facing the building — stepping back out of an interior
  /// lands at the entrance instead of wherever the avatar stood.
  void _standAtDoor(String id) {
    final t = _tileAt(_x, _z);
    if (t == null) return;
    final b = _boxById(id, t) ?? _grownById(id, t);
    if (b == null) return;
    _x = b.x + t.ox;
    _z = b.z + t.oz + b.d / 2 + 1.3;
    _yaw = 0;
    _pitch = 0;
    _savePos();
  }

  /// One-shot: once the self tile exists, step inside [startSpace].
  void _maybeEnterStartSpace() {
    if (_tiles.isEmpty || !_tiles.any((t) => t.self)) return;
    _startSpacePending = false;
    enterSpace(startSpace!);
  }

  /// Programmatically step inside a named building (used by
  /// [startSpace]; mirrors the E-key enter path).
  void enterSpace(String id) {
    final t = _tiles.firstWhere((t) => t.self,
        orElse: () => _tiles.isEmpty ? _Tile(0, 0, '', true) : _tiles.first);
    final spec = _grownSpec(id, t) ??
        (id == 'tavern'
            ? {'kind': 'tavern', 'title': 'The Gilded Tankard', 'worker': 'Barkeep Mae'}
            : {'kind': 'generic', 'title': id, 'worker': null});
    _standAtDoor(id);
    unawaited(api.post('/village/presence$_qs', body: {
      'x': _x,
      'z': _z,
      'ry': _yaw,
      'name': VillagePrefs.avatarName(theme.id),
      'theme': theme.id,
      'guest_id': VillagePrefs.guestId(),
      'space': id,
    }));
    onOpenSpace(id, spec);
  }

  Future<void> _presenceTick() async {
    if (_startSpacePending) _maybeEnterStartSpace();
    _savePos();
    await _refreshPresence();
    await _sendPresence();
    await _refreshRoads();
    await _refreshConstruction();
    await _refreshPeerVitals();
    await _reportNpcExplored();
  }

  int _peerVitalsFetchedAt = 0;

  /// Peer vitals refresh (throttled ~60s): atlas entries carry
  /// sanitized vitals from each village's geo reports — adopt them
  /// onto existing tiles so want shows on neighboring villages
  /// without a full atlas/terrain rebuild.
  Future<void> _refreshPeerVitals() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _peerVitalsFetchedAt < 60000) return;
    _peerVitalsFetchedAt = now;
    try {
      final data = await api.getJson('/village/atlas');
      final list = data['villages'] as List? ?? const [];
      for (final t in _tiles) {
        if (t.self) continue;
        for (final v in list) {
          if (v is! Map) continue;
          final m = v.cast<String, dynamic>();
          final geo = (m['geo'] as Map?)?.cast<String, dynamic>() ?? {};
          if ((geo['x'] as num?)?.toInt() == t.gx &&
              (geo['y'] as num?)?.toInt() == t.gy) {
            t.vitals = m['vitals'] is Map
                ? (m['vitals'] as Map).cast<String, dynamic>()
                : null;
            break;
          }
        }
      }
    } catch (_) {}
  }

  int _npcExploredFetchedAt = 0;
  final Set<String> _npcExploredSent = {};

  /// NPCs chart the lands they walk: every ~90s the wanderers and
  /// workers (peddlers, traders, road hands, builders, civic staff)
  /// report the atlas cells around their current position — a 3×3
  /// patch per NPC — to the village's cumulative explored map.
  /// Fresh cells only: the village's known set is fetched first and
  /// this session's already-sent cells are skipped, so roaming NPCs
  /// steadily expand what the village knows (and can trigger trade
  /// discoveries) without re-posting the same ground.
  Future<void> _reportNpcExplored() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _npcExploredFetchedAt < 90000) return;
    _npcExploredFetchedAt = now;
    if (_wanderers.isEmpty && _workers.isEmpty) return;

    final cells = <String>{};
    void chart(double x, double z) {
      final gx = ((x + _tileHalf) / _tilePitch).floor();
      final gz = ((z + _tileHalf) / _tilePitch).floor();
      for (var dz = -1; dz <= 1; dz++) {
        for (var dx = -1; dx <= 1; dx++) {
          cells.add('${gx + dx},${gz + dz}');
        }
      }
    }

    for (final w in [..._wanderers, ..._workers]) {
      chart(w.x, w.z);
    }
    if (cells.isEmpty) return;

    try {
      final known = await api.getJson('/village/explored$_qs');
      final have = <String>{
        for (final c in (known['cells'] as List? ?? const [])) '$c',
      };
      final fresh = cells.difference(have).difference(_npcExploredSent);
      if (fresh.isEmpty) return;
      await api.post('/village/explored$_qs',
          body: {'cells': fresh.take(300).toList()});
      _npcExploredSent.addAll(fresh);
    } catch (_) {
      // Not a member / node unreachable — NPCs simply don't chart
      // from this session; another member's client will report.
    }
  }

  /// Poll the home village's construction state (throttled). Newly
  /// unlocked civic buildings appear as sites until the server's
  /// construction clock finishes them.
  Future<void> _refreshConstruction() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _constructionFetchedAt < 30000) return;
    _constructionFetchedAt = now;
    final home = _tiles.where((t) => t.self).firstOrNull ??
        (_tiles.isEmpty ? null : _tiles.first);
    if (home == null) return;
    final ids = _civicFor(home)
        .map((b) => b.id)
        .where((id) => id != 'tavern')
        .toList();
    try {
      final q = ids.isEmpty ? '' : '?buildings=${ids.join(',')}';
      final data = await api.getJson('/village/vitals$q');
      final vt = data['vitals'];
      if (vt is Map) {
        _vitals = vt.cast<String, dynamic>();
        _updateStatus();
      }
      final cons = data['construction'];
      if (cons is! Map) return;
      final next = <String, double>{};
      cons.forEach((k, v) {
        if (v is Map) {
          next[k.toString()] = v['done'] == true
              ? 1.0
              : ((v['progress'] as num?)?.toDouble() ?? 0.0)
                  .clamp(0.0, 0.99);
        }
      });
      _constructionProgress
        ..clear()
        ..addAll(next);
      _constructionLoaded = true;
    } catch (_) {}
  }

  /// Poll the hub road list (throttled) so road crews appear/disappear
  /// as trade roads are accepted and completed.
  Future<void> _refreshRoads() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _roadsFetchedAt < 30000) return;
    _roadsFetchedAt = now;
    try {
      final data = await api.getJson('/village/roads');
      _roads = (data['roads'] as List? ?? const [])
          .whereType<Map>()
          .map((r) => r.cast<String, dynamic>())
          .toList();
    } catch (_) {}
  }

  /// Merge a presence payload into a track's meta without dropping
  /// fields the latest poll omitted (appearance is merged one level
  /// deep so partial updates don't flicker the figure).
  static void _mergeMeta(_AvatarTrack tr, Map<String, dynamic> m) {
    final merged = Map<String, dynamic>.of(tr.meta)..addAll(m);
    final oldApp = tr.meta['appearance'], newApp = m['appearance'];
    if (oldApp is Map && newApp is Map) {
      merged['appearance'] = {
        ...oldApp.cast<String, dynamic>(),
        ...newApp.cast<String, dynamic>(),
      };
    }
    tr.meta = merged;
  }

  Future<void> _refreshPresence() async {
    try {
      final data = await api.getJson('/village/presence$_qs');
      final list = data['presence'] as List? ?? const [];
      final now = DateTime.now().millisecondsSinceEpoch / 1000.0;
      final seen = <String>{};
      for (final p in list) {
        if (p is! Map) continue;
        final m = p.cast<String, dynamic>();
        final key = m['key']?.toString() ?? '';
        if (key.isEmpty) continue;
        seen.add(key);
        final tr = _avatarTracks.putIfAbsent(key, _AvatarTrack.new);
        final x = (m['x'] as num?)?.toDouble();
        final z = (m['z'] as num?)?.toDouble();
        if (x != null && z != null) {
          if (!tr.seen) {
            tr.x = x;
            tr.z = z;
            tr.tCur = now;
            tr.seen = true;
          } else {
            final dt = now - tr.tCur;
            final dist =
                math.sqrt(math.pow(x - tr.x, 2) + math.pow(z - tr.z, 2));
            if (dist > 0.01 && dt > 0.05) {
              // New segment: blend the measured velocity into the
              // smoothed one so gliding corrects rather than snaps.
              final ivx = (x - tr.x) / dt, ivz = (z - tr.z) / dt;
              tr.vx = tr.vx * 0.5 + ivx * 0.5;
              tr.vz = tr.vz * 0.5 + ivz * 0.5;
              tr.speed = tr.speed * 0.5 +
                  math.sqrt(tr.vx * tr.vx + tr.vz * tr.vz) * 0.5;
              tr.x = x;
              tr.z = z;
              tr.tCur = now;
            } else {
              // Stationary or too soon — ease velocity toward rest.
              tr.vx *= 0.4;
              tr.vz *= 0.4;
              tr.speed *= 0.5;
              tr.x = x;
              tr.z = z;
              tr.tCur = now;
            }
          }
          tr.lastSeen = now;
        }
        final ry = (m['ry'] as num?)?.toDouble();
        if (ry != null) {
          tr.hasRy = true;
          // Shortest-arc blend toward the reported facing.
          var delta = ry - tr.ry;
          while (delta > math.pi) {
            delta -= math.pi * 2;
          }
          while (delta < -math.pi) {
            delta += math.pi * 2;
          }
          tr.ry += delta * 0.5;
        }
        _mergeMeta(tr, m);
      }
      // Unseen tracks: bleed off velocity so departures glide to a
      // stop, then expire after 15s without a poll.
      for (final e in _avatarTracks.entries) {
        if (!seen.contains(e.key) && e.value.seen) {
          e.value.vx *= 0.3;
          e.value.vz *= 0.3;
          e.value.speed *= 0.5;
        }
      }
      _avatarTracks.removeWhere(
          (k, tr) => now - tr.lastSeen > 15);
    } catch (_) {}
  }

  Future<void> _sendPresence() async {
    try {
      final prefs = VillagePrefs.load();
      final res = await api.post('/village/presence$_qs', body: {
        'x': _x,
        'z': _z,
        'ry': _yaw,
        'name': VillagePrefs.avatarName(theme.id),
        'theme': theme.id,
        'guest_id': VillagePrefs.guestId(),
        'appearance': prefs['appearance'],
        'behaviour': prefs['behaviour'],
      });
      // The server echoes our presence key (u<id> / guest-<hash>) —
      // remember it so _drawAvatars can never render our own echo,
      // even while wandering leaves the reported position stale.
      final p = res?['presence'];
      if (p is Map) {
        final key = p['key']?.toString();
        if (key != null && key.isNotEmpty) _myKey = key;
      }
    } catch (_) {}
  }

  // ------------------------------------------------------------------
  // Canvas helpers
  // ------------------------------------------------------------------

  /// Deterministic hash for presence keys (palette indexing).
  static int _hash(String key) {
    var hash = 0;
    for (final c in key.codeUnits) {
      hash = (hash * 31 + c) & 0x7fffffff;
    }
    return hash;
  }

  /// Deterministic avatar body color from the presence key.
  static String _avatarColor(String key) {
    const palette = [
      '#4a7fb5', '#b55a4a', '#7a5ab5', '#b59a4a', '#4ab58a', '#b54a8f',
    ];
    return palette[_hash(key) % palette.length];
  }

  void _ellipse(CanvasRenderingContext2D ctx, double x, double y, double rx,
      double ry, String color) {
    ctx.beginPath();
    ctx.ellipse(x, y, rx, ry, 0, 0, math.pi * 2);
    ctx.fillStyle = color.toJS;
    ctx.fill();
  }

  void _roundRect(CanvasRenderingContext2D ctx, double x, double y, double w,
      double h, double r, String color) {
    ctx.beginPath();
    ctx.roundRect(x, y, w, h, r.toJS);
    ctx.fillStyle = color.toJS;
    ctx.fill();
  }

  void _poly(CanvasRenderingContext2D ctx, List<(double, double)> pts, int rgb) {
    if (pts.length < 3) return;
    ctx.beginPath();
    ctx.moveTo(pts.first.$1, pts.first.$2);
    for (var i = 1; i < pts.length; i++) {
      ctx.lineTo(pts[i].$1, pts[i].$2);
    }
    ctx.closePath();
    ctx.fillStyle = _css(rgb).toJS;
    ctx.fill();
  }

  /// Translucent variant of [_poly] — used for contact shadows.
  void _polyA(CanvasRenderingContext2D ctx, List<(double, double)> pts,
      int rgb, double alpha) {
    if (pts.length < 3) return;
    ctx.beginPath();
    ctx.moveTo(pts.first.$1, pts.first.$2);
    for (var i = 1; i < pts.length; i++) {
      ctx.lineTo(pts[i].$1, pts[i].$2);
    }
    ctx.closePath();
    ctx.fillStyle = _cssA(rgb, 1.0, alpha).toJS;
    ctx.fill();
  }

  /// View-space depth of a world point (component along the view axis).
  double _depthAt(double x, double y, double z) {
    return (x - _x) * _fx + (y - _eye) * _fy + (z - _z) * _fz;
  }

  /// Aerial-perspective fog factor for a view depth — 0 nearby, ~0.7 at
  /// the edge of the visible atlas. Smoothstepped so mid-range stays clear.
  double _fogFor(double depth) {
    if (depth <= 14) return 0;
    final f = ((depth - 14) / 120).clamp(0.0, 1.0);
    final s = f * f * (3 - 2 * f);
    return s * 0.72;
  }

  /// Sun-consistent directional light. [nx,ny,nz] is the (unit) face
  /// normal; returns [rgb] scaled by wrap-diffuse lighting, then tinted
  /// toward the viewing theme's [sunWarm]/[sunCool] — sun-facing planes
  /// take the color of the sunlight, shaded planes the ambient bounce.
  int _lit(int rgb, double nx, double ny, double nz) {
    final l = (nx * _sunX + ny * _sunY + nz * _sunZ).clamp(-1.0, 1.0);
    final f = 0.5 + 0.4 * (l * 0.5 + 0.5);
    int ch(int v, double m) => (v * m).round().clamp(0, 255);
    final r = (rgb >> 16) & 0xff, g = (rgb >> 8) & 0xff, b = rgb & 0xff;
    final lit = (ch(r, f) << 16) | (ch(g, f) << 8) | ch(b, f);
    return l > 0
        ? blendRgb(lit, _sunWarmRgb, l * 0.38)
        : blendRgb(lit, _sunCoolRgb, -l * 0.32);
  }

  void _circle(
      CanvasRenderingContext2D ctx, double x, double y, double r, String color) {
    ctx.beginPath();
    ctx.arc(x, y, r, 0, math.pi * 2);
    ctx.fillStyle = color.toJS;
    ctx.fill();
    ctx.strokeStyle = 'rgba(0,0,0,0.5)'.toJS;
    ctx.lineWidth = 1.5;
    ctx.stroke();
  }

  void _text(CanvasRenderingContext2D ctx, String text, double x, double y) {
    ctx.font = '11px sans-serif';
    ctx.fillStyle = 'rgba(0,0,0,0.6)'.toJS;
    ctx.fillText(text, x + 1, y + 1);
    ctx.fillStyle = '#ffffff'.toJS;
    ctx.fillText(text, x, y);
  }

  static String _css(int rgb) {
    final r = (rgb >> 16) & 0xff, g = (rgb >> 8) & 0xff, b = rgb & 0xff;
    return 'rgb($r,$g,$b)';
  }

  static String _cssA(int rgb, double f, double alpha) {
    final r = (((rgb >> 16) & 0xff) * f).round().clamp(0, 255);
    final g = (((rgb >> 8) & 0xff) * f).round().clamp(0, 255);
    final b = ((rgb & 0xff) * f).round().clamp(0, 255);
    return 'rgba($r,$g,$b,${alpha.toStringAsFixed(2)})';
  }

  static int _shade(int rgb, double f) {
    int ch(int v) => ((v * f).round()).clamp(0, 255);
    return (ch((rgb >> 16) & 0xff) << 16) |
        (ch((rgb >> 8) & 0xff) << 8) |
        ch(rgb & 0xff);
  }
}

/// Visual theme for the first-person village — palettes, foliage, building
/// color overrides, and ambient props. Selected per-site via the
/// `villageScene` section's `content.theme`.
class VillageTheme {
  const VillageTheme({
    required this.id,
    required this.skyTop,
    required this.skyBottom,
    required this.groundTop,
    required this.groundBottom,
    required this.gridRgb,
    required this.pathRgb,
    required this.stoneRgb,
    required this.grassCss,
    required this.patchCss,
    required this.flowerColors,
    this.foliage = const [],
    this.buildings = const {},
    this.fairyProps = false,
    this.crystalSpires = false,
    this.npcPalette = const [],
    this.avatarPalette = const [],
    this.sunWarm = 0xFFDCA8,
    this.sunCool = 0x9CC0E8,
    this.sunGlowRgb = 0xFFECAA,
  });

  final String id;
  final String skyTop, skyBottom;
  final String groundTop, groundBottom;
  final int gridRgb, pathRgb, stoneRgb;
  final String grassCss, patchCss;
  final List<String> flowerColors;

  /// Cycled foliage colors; empty keeps the per-tree palette.
  final List<int> foliage;

  /// Per-building color overrides keyed by box id.
  final Map<String, int> buildings;

  /// Enables glowing mushrooms + fireflies.
  final bool fairyProps;

  /// Crystal-spire villages: every detailed building renders with a
  /// spire roof silhouette (the High Elf crystal architecture).
  final bool crystalSpires;

  /// NPC coat colors, cycled by villager index. Empty keeps per-NPC hues.
  final List<String> npcPalette;

  /// Remote-avatar body colors, hashed by presence key.
  final List<String> avatarPalette;

  /// Tint blended into sun-facing faces — the color of this village's
  /// sunlight (warm afternoon, ember dusk, pale polar noon…).
  final int sunWarm;

  /// Tint blended into shaded faces — the bounce/ambient color.
  final int sunCool;

  /// RGB for the sky sun-glow gradient.
  final int sunGlowRgb;

  /// The original meadow palette — the default for unthemed villages.
  static const meadow = VillageTheme(
    id: 'meadow',
    skyTop: '#4a90d9',
    skyBottom: '#bfe3f5',
    groundTop: '#6aa84f',
    groundBottom: '#3f7d3a',
    gridRgb: 0x143C19,
    pathRgb: 0xA08250,
    stoneRgb: 0xD8C8A4,
    grassCss: 'rgba(90,160,70,0.55)',
    patchCss: 'rgba(70,140,60,0.18)',
    flowerColors: ['#ffd166', '#ef7fb0', '#ffffff', '#c792ea'],
    npcPalette: [
      '#b55a4a', '#4a7fb5', '#7a5ab5', '#4ab58a', '#b59a4a', '#b54a8f',
      '#5a6a7a',
    ],
    avatarPalette: [
      '#4a7fb5', '#b55a4a', '#7a5ab5', '#b59a4a', '#4ab58a', '#b54a8f',
    ],
  );

  /// Pastel fairy glade — lavender sky, mint foliage, blossom trees,
  /// glowing mushrooms and fireflies.
  static const fairy = VillageTheme(
    id: 'fairy',
    skyTop: '#9d8fd4',
    skyBottom: '#ffd9ec',
    groundTop: '#9adbb5',
    groundBottom: '#57b489',
    gridRgb: 0x2A5A44,
    pathRgb: 0xC9A8D8,
    stoneRgb: 0xE6D2F0,
    grassCss: 'rgba(110,190,140,0.55)',
    patchCss: 'rgba(140,220,170,0.2)',
    flowerColors: ['#ff9ec7', '#fff3a8', '#c9a8ff', '#ffffff', '#ffb27a'],
    foliage: [0x3FAE7A, 0x57C785, 0xE88AB0, 0x6FCF97, 0xF2A0C0],
    buildings: {
      'bulletin_board': 0xF2B8CE,
      'hall': 0xC3B2E8,
      'commons': 0xA8DDBB,
      'guild_hall': 0xF0C9E8,
      'well': 0x9AA0B4,
    },
    fairyProps: true,
    npcPalette: [
      '#e88ab0', '#a8d8b9', '#c9a8ff', '#f7c9a0', '#9ad0e8', '#f2b8a0',
      '#b8e0f0',
    ],
    avatarPalette: [
      '#f2a0c0', '#a8d8b9', '#c9a8ff', '#f7c9a0', '#9ad0e8', '#e8b4f0',
    ],
    sunWarm: 0xFFD0C0,
    sunCool: 0xA8B0E0,
    sunGlowRgb: 0xFFD8EC,
  );

  /// Twilight village — ember sky, mauve dusk light, warm lantern glow
  /// implied by the palette.
  static const dusk = VillageTheme(
    id: 'dusk',
    skyTop: '#2e2350',
    skyBottom: '#e8845a',
    groundTop: '#4e6b46',
    groundBottom: '#2e4a30',
    gridRgb: 0x1A2E1E,
    pathRgb: 0x8A6A50,
    stoneRgb: 0xB09A8A,
    grassCss: 'rgba(110,140,90,0.5)',
    patchCss: 'rgba(80,110,70,0.2)',
    flowerColors: ['#ffb27a', '#e88ab0', '#ffd166', '#c9a8ff'],
    foliage: [0x4A7A4E, 0x5E8A58, 0xB0684E, 0x6B9A5E, 0xC98A5A],
    buildings: {
      'bulletin_board': 0xB08868,
      'hall': 0x7A5A78,
      'commons': 0x6B7A58,
      'guild_hall': 0x8A5A6E,
      'well': 0x8A8296,
    },
    npcPalette: [
      '#c96a4a', '#7a6ab5', '#b59a4a', '#5a8a6a', '#b54a8f', '#8a7a5a',
      '#6a5a8a',
    ],
    avatarPalette: [
      '#c96a4a', '#7a6ab5', '#b59a4a', '#5a8a6a', '#b54a8f', '#8a7a5a',
    ],
    sunWarm: 0xFF9A50,
    sunCool: 0x7A5A9A,
    sunGlowRgb: 0xFF8A4A,
  );

  /// Frost village — pale polar sky, snow ground, ice-blue accents.
  static const frost = VillageTheme(
    id: 'frost',
    skyTop: '#7fa8d9',
    skyBottom: '#e8f4ff',
    groundTop: '#e8f0f8',
    groundBottom: '#b8d0e4',
    gridRgb: 0x5A7A9A,
    pathRgb: 0x9AA8B8,
    stoneRgb: 0xD8E4F0,
    grassCss: 'rgba(200,220,240,0.6)',
    patchCss: 'rgba(230,240,250,0.3)',
    flowerColors: ['#ffffff', '#a8d8f0', '#c9e8ff', '#f0d8e8'],
    foliage: [0x8AB8D8, 0xA8D0E8, 0xD8E8F8, 0x7AA8C8, 0xC8DDF0],
    buildings: {
      'bulletin_board': 0xA8C0D8,
      'hall': 0x8AA0C0,
      'commons': 0xB0C8DC,
      'guild_hall': 0x98B0D0,
      'well': 0xA0B8CC,
    },
    npcPalette: [
      '#5a8ab5', '#7a5ab5', '#4ab5a0', '#b5a04a', '#b54a7a', '#6a8a5a',
      '#8a7ab5',
    ],
    avatarPalette: [
      '#5a8ab5', '#7a5ab5', '#4ab5a0', '#b5a04a', '#b54a7a', '#6a8a5a',
    ],
    sunWarm: 0xFFF4FA,
    sunCool: 0xA8C8E0,
    sunGlowRgb: 0xF0F8FF,
  );

  /// Atlantis — crystal-spired home of the High Elves. Deep indigo
  /// twilight sky, pale crystalline ground, amethyst/cyan buildings
  /// all roofed as spires, and drifting spore motes (the elves are,
  /// famously, very stoned).
  static const atlantis = VillageTheme(
    id: 'atlantis',
    skyTop: '#2e2a5e',
    skyBottom: '#c9b8f0',
    groundTop: '#b0a8d0',
    groundBottom: '#6a5f96',
    gridRgb: 0x3A2E5E,
    pathRgb: 0xB8A8D8,
    stoneRgb: 0xC8C0E8,
    grassCss: 'rgba(160,150,210,0.55)',
    patchCss: 'rgba(190,180,230,0.2)',
    flowerColors: ['#b8f0ff', '#e0c8ff', '#ffffff', '#8ad8f0'],
    foliage: [0x6AB8D8, 0x8AC8E8, 0xB8A8E0, 0x5AA8C8, 0xD8C8F0],
    buildings: {
      'bulletin_board': 0xB8A8E0,
      'hall': 0x8A7AC8,
      'commons': 0x7AC8B8,
      'guild_hall': 0xC8A8E8,
      'well': 0x9AA8C8,
      'tavern': 0xC89AD8,
      'smithy': 0x6AB8C8,
      'mill': 0x8AC8E8,
      'school': 0xB8A8E0,
      'market': 0x9A8AC8,
      'shop': 0x7AB8D8,
      'watchtower': 0x8A7AC8,
      'chapel': 0xC8B8E8,
    },
    fairyProps: true,
    crystalSpires: true,
    npcPalette: [
      '#b8c8e8', '#a8d8d0', '#c8a8e0', '#e0d8f0', '#9ad0c8', '#d8b8e8',
      '#a8c8f0',
    ],
    avatarPalette: [
      '#b8c8e8', '#a8d8d0', '#c8a8e0', '#e0d8f0', '#9ad0c8', '#d8b8e8',
    ],
    sunWarm: 0xD8C0FF,
    sunCool: 0x5A6AC8,
    sunGlowRgb: 0xC8B0F0,
  );

  static VillageTheme byName(String? name) => switch (name) {
        'fairy' => fairy,
        'dusk' => dusk,
        'frost' => frost,
        'atlantis' => atlantis,
        _ => meadow,
      };
}

/// API surface used by [VillageFirstPerson].
abstract class VillageFpApi {
  Future<Map<String, dynamic>> getJson(String path);

  /// POST returning the decoded response body, or null on failure —
  /// presence uses it to learn our own server-side avatar key.
  Future<Map<String, dynamic>?> post(String path,
      {Map<String, dynamic>? body});

  /// Whether the viewer has a signed-in session. Strangers roam as
  /// guests; account-gated actions (join petitions, prefs sync) branch
  /// on this.
  bool get isAuthenticated => false;
}

/// One village's slot on the shared atlas grid.
class _Tile {
  _Tile(this.gx, this.gy, this.name, this.self,
      {this.slug, this.theme = 'meadow', this.members = 0, this.guilds = 0,
      this.market = 0,
      this.vitals});
  final int gx, gy;
  final String name;
  final bool self;
  final String? slug;

  /// Sanitized peer vitals riding the atlas/geo-report entry
  /// (food/water/shelter/coin/morale, 0–100) — null when unknown.
  /// Self tiles use the live vitals poll instead. Refreshed by the
  /// throttled peer-vitals poll; mutable for that reason.
  Map<String, dynamic>? vitals;

  /// Village theme id ('fairy', 'meadow', …) — drives species rendering.
  final String theme;

  /// Member count from the atlas — drives how many domiciles the
  /// village has grown.
  final int members;

  /// Published guild listings — the Guild Hall only stands once the
  /// village actually has a guild presence.
  final int guilds;

  /// Active The Market listings on the node — any listing opens the
  /// village's Market building ahead of the member curve.
  final int market;

  /// Resolved palette for this tile's theme — neighbor villages render
  /// in their own colors, not the home theme's.
  VillageTheme get style => VillageTheme.byName(theme);

  /// Species id for the figure renderer: fairy villages get fairies,
  /// Atlantis gets High Elves, everything else gets garden gnomes.
  String get species => switch (theme) {
        'fairy' => 'fairy',
        'atlantis' => 'elf',
        _ => 'gnome',
      };
  double get ox => gx * VillageFirstPerson._tilePitch;
  double get oz => gy * VillageFirstPerson._tilePitch;
}

/// A street-frontage slot: a point on the lane plus the unit normal
/// toward one side. [_frontagePos] offsets it into a building centre.
typedef _Frontage = ({double sx, double sz, double nx, double nz});

class _Box {
  const _Box(this.id, this.label, this.x, this.z, this.w, this.d, this.h,
      this.color,
      {this.detailed = true,
      this.y0 = 0.0,
      this.solid = true,
      this.shape = 'gable',
      this.roofScale = 1.0,
      this.lot});
  final String id;
  final String label;

  /// House-level address — 'gx,gy.sx.sz' on an 8×8 sub-cell grid
  /// inside the atlas cell. Deterministic from position, so every
  /// client (and any journal/commons reference) resolves the same
  /// lot. Null for props and unplaced dressing.
  final String? lot;
  final double x, z, w, d, h;
  final int color;
  final bool detailed;
  final double y0;
  final bool solid;

  /// Roof silhouette: 'gable' (two slopes + gable ends), 'hip' (pyramid),
  /// or 'spire' (tall cone). Only used when [detailed].
  final String shape;

  /// Multiplies the gable roof height — grander halls, lower cottages.
  final double roofScale;
}

/// Dead-reckoning state for one remote avatar. [x],[z] is the last
/// polled position, [vx],[vz] the smoothed velocity — rendering
/// extrapolates along it between polls so motion is continuous.
class _AvatarTrack {
  double x = 0, z = 0;
  double vx = 0, vz = 0;
  double speed = 0;
  double ry = 0;
  bool hasRy = false;
  bool seen = false;
  double tCur = 0;
  double lastSeen = 0;
  Map<String, dynamic> meta = const {};
}

class _Npc {
  _Npc(this.name, this.speed, this.loop,
      {this.waitScale = 1.0, this.phaseOffset,
       this.explorer = false, this.explorerWest = false,
       this.explorerSpiral = false})
      : waits = waitsFor(name, loop.length, waitScale),
        phase = phaseOffset ?? (name.hashCode.abs() % 97) * 0.37;

  /// Pause schedule for a loop of [count] nodes — shared by the
  /// constructor and explorer route rebuilds.
  static List<double> waitsFor(String name, int count, double waitScale) =>
      List.generate(
          count,
          (i) =>
              waitScale *
              (1.5 + ((name.hashCode + i * 31).abs() % 30) / 10.0));

  final String name;
  final double speed;

  /// Closed waypoint loop; legs connect node i → i+1 (last → first).
  /// Explorer NPCs regenerate theirs from the walkable grid whenever
  /// the obstacle signature changes.
  List<(double, double)> loop;

  /// Pause at each node, derived from the name for determinism.
  List<double> waits;

  /// Multiplies node pauses — squirrels dart, villagers stroll.
  final double waitScale;

  /// Explicit cycle offset (squirrels), else name-derived.
  final double? phaseOffset;

  /// Offset into the patrol cycle so villagers don't move in lockstep.
  final double phase;

  /// Explorer NPCs get their waypoint loop generated from the walkable
  /// patrol grid ([_explorerLoop]) instead of a fixed route.
  final bool explorer;
  final bool explorerWest;
  final bool explorerSpiral;

  /// Sweep progress through the current patrol cycle (0–1), shown in
  /// the gaps panel as per-character coverage.
  double sweepProgress = 0;

  /// Ground objects this NPC inspects: loop-node index → object.
  /// Explorer routes seed these in [_ensureNpcPaths]; the node's pause
  /// becomes the inspect beat and the find reports once per mount.
  final Map<int, _GroundObject> inspects = {};
  final List<_GroundObject> objects = [];
  final Set<int> reportedInspects = {};

  // Per-frame pose, written by _poseNpcs.
  double x = 0, z = 0, bob = 0;
  bool moving = false;

  /// Collision-free route per loop leg, built once by [_ensureNpcPaths]
  /// — an A* grid search over the home tile's obstacles. Empty until
  /// then; [paths][i] connects loop[i] → loop[i+1].
  List<List<(double, double)>> paths = const [];
  List<double> legLens = const [];
  double cycle = 0;
}

/// A rural tile ringing a village: deterministic biome terrain with
/// solid props ([boxes], world coords), rendered faces ([faces], world
/// coords), and dirt tracks ([paths], world-coord segments).
class _Wild {
  _Wild(this.gx, this.gy, this.biome)
      : ox = gx * VillageFirstPerson._tilePitch,
        oz = gy * VillageFirstPerson._tilePitch;
  final int gx, gy;
  final String biome;
  final double ox, oz;
  final List<_Box> boxes = [];
  final List<_Face> faces = [];
  final List<(double, double, double, double)> paths = [];

  /// Recorded water: [pools] are (x, z, radius) circles, [channels]
  /// are (x1, z1, x2, z2, halfWidth) segments — populated by
  /// [_wildWater] so walkers can treat water as unwalkable.
  final List<(double, double, double)> pools = [];
  final List<(double, double, double, double, double)> channels = [];

  /// Solid terrain obstacles — (x, z, radius) circles for hills and
  /// mountain cones that block walking but have no box footprint.
  final List<(double, double, double)> obstacles = [];
}

/// An inspectable ground object seeded beside an explorer's sweep
/// route — position is tile-local, [kind] picks the prop/look.
class _GroundObject {
  _GroundObject(this.x, this.z, this.kind, this.label);
  final double x, z;
  final String kind, label;
  bool inspected = false;
}

class _Face {
  _Face(this.verts, this.color, {this.tex, this.alpha = 1.0});
  final List<List<double>> verts;
  final int color;
  final String? tex;
  final double alpha;
  double depth = 0;
}

/// Squirrel actor — a deterministic behavior script parameterized by
/// elapsed time. [x]/[z] are home-tile local coords, [y] is height
/// above ground (trunk climb, branch, roof run). Can't fly; jumps are
/// parabolic arcs between ground, branch and roof.
class _Squirrel {
  _Squirrel({
    required this.idx,
    required this.period,
    required this.phase,
    required this.ground,
    required this.treeX,
    required this.treeZ,
    required this.branch,
    required this.roofA,
    required this.roofB,
    required this.spot,
    required this.spotY,
    required this.spotLabel,
    required this.descend,
  });

  final int idx;
  final double period;
  final double phase;
  final List<(double, double)> ground;
  final double treeX, treeZ;
  final (double, double, double) branch, roofA, roofB;
  final (double, double) spot, descend;
  final double spotY;
  final String spotLabel;

  double groundLen = -1;
  double x = 0, z = 0, y = 0;
  bool moving = false;
  bool nut = false;
  bool reported = false;
}

/// Cross-tile wanderer — a peddler NPC walking a closed tour of village
/// tiles in world coordinates. Routes are built once per atlas/member
/// signature by the scene ([_Wanderer] legs are world-space polylines).
class _Wanderer {
  _Wanderer(this.name, this.speed, this.phase);

  final String name;
  final double speed;

  /// Seconds offset into the tour cycle.
  final double phase;

  /// World-space A* legs between consecutive anchors; [waits][i] is the
  /// pause at the start anchor of leg i.
  List<List<(double, double)>> legs = const [];
  List<double> legLens = const [];
  List<double> waits = const [];
  double cycle = 0;

  // Per-frame pose.
  double x = 0, z = 0, bob = 0;
  bool moving = false;

  /// Work identity for labourers: outfit overrides + the task pose
  /// performed while waiting at a job anchor. Ambient wanderers leave
  /// these null.
  String? task;
  String? coat;
  String? apron;
}
