import 'dart:async';
import 'dart:math' as math;

import '../../presentation/village/village_biomes.dart';
import 'village_prefs.dart';
import 'village_service.dart';

/// Drives the dashboard avatar's wander/sleepwalk simulation: walks a
/// deterministic plaza loop and posts presence so other villagers (local
/// and federated) see the avatar amble around while the user is on the
/// dashboard.
///
/// Coordinates: [x]/[z] are LOCAL to the home village's tile; [offX]/[offZ]
/// place that tile on the shared atlas (geo grid × 44 units). Presence
/// posts absolute atlas coordinates so federated viewers place the avatar
/// in the right village. Every few minutes the avatar may commute into an
/// adjacent village tile and back.
class VillageAvatarAgent {
  VillageAvatarAgent({required this.service});

  final VillageService service;

  /// Plaza loop in home-tile local coordinates.
  static const loop = [
    (0.0, 0.0), (4.0, 0.0), (4.0, 4.0), (0.0, 4.0), (-4.0, 4.0),
    (-4.0, 0.0), (-4.0, -4.0), (0.0, -4.0), (4.0, -4.0),
  ];

  /// Building visits in home-tile local coordinates — approach point,
  /// door front, and interior. Matches the renderer's enterable boxes
  /// (door faces +z). The avatar walks in, spends a few ticks inside
  /// (occluded for viewers), then walks back out.
  static const visits = [
    // (approach, doorFront, inside)
    ((-6.0, -5.5), (-6.0, -6.5), (-6.0, -10.0)),  // Bulletin Board
    ((0.0, -6.8), (0.0, -7.9), (0.0, -11.0)),    // The Hall (north gate)
    ((-6.8, 0.5), (-10.0, 3.8), (-10.0, 1.0)),   // The Commons (west gate)
    ((6.8, 0.5), (10.0, 3.8), (10.0, 1.0)),      // Guild Hall (east gate)
  ];

  /// Full home tour: plaza ring, then each building visit, then home.
  static final homeRoute = _buildHomeRoute();

  static List<(double, double)> _buildHomeRoute() {
    final wps = <(double, double)>[...loop];
    for (final v in visits) {
      wps.add(v.$1); // approach
      wps.add(v.$2); // door front
      wps.add(v.$3); // inside
      wps.add(v.$2); // back out
      wps.add(v.$1); // leave
    }
    wps.add((0.0, 0.0));
    return wps;
  }

  /// Atlas tile pitch — must match the renderer's _tilePitch.
  static const tilePitch = 44.0;

  Timer? _timer;
  /// Home tile's atlas offset (set by the widget from /village/atlas).
  double offX = 0;
  double offZ = 0;

  /// Peer villages from the atlas: [{name, slug, geo:{x,y}}].
  List<Map<String, dynamic>> villages = const [];

  /// Geo-map bounds (atlas cell coords) — wanderers range the whole
  /// map, sleepwalkers stay inside their explored cells.
  int worldMinX = -10, worldMaxX = 10;
  int worldMinY = -10, worldMaxY = 10;

  void setWorldBounds(int minX, int maxX, int minY, int maxY) {
    worldMinX = minX;
    worldMaxX = maxX;
    worldMinY = minY;
    worldMaxY = maxY;
  }

  /// Home village theme id — posted with presence so viewers render
  /// the right species (fairy vs gnome).
  String theme = 'meadow';

  /// Current simulated position, LOCAL to the home tile.
  double x = 0;
  double z = 10;

  /// Absolute atlas position (what presence posts).
  double get absX => x + offX;
  double get absZ => z + offZ;

  bool _running = false;
  bool get running => _running;

  // Route state: waypoint list in LOCAL coords (may leave the home
  // tile), index, and commute cooldown.
  List<(double, double)>? _route;
  int _routeIdx = 0;
  int _nextCommuteAt = 0;
  String? _lastCell;

  /// Trapped watchdog: ticks since the route last advanced. If the
  /// avatar stops making waypoint progress (e.g. a bad route), it
  /// respawns at the home plaza safe point.
  int _stalledTicks = 0;

  /// (Re)start if a behaviour toggle calls for it; safe to call often.
  void sync() {
    final sleep = VillagePrefs.sleepwalkEnabled();
    final wanted = VillagePrefs.wanderEnabled() || sleep;
    if (wanted && !_running) {
      _running = true;
      // First excursion ~3 minutes in, then on the planner's cadence.
      if (_nextCommuteAt == 0) {
        _nextCommuteAt =
            DateTime.now().millisecondsSinceEpoch + 180000;
      }
      _tick();
      _timer = Timer.periodic(const Duration(seconds: 5), (_) => _tick());
    } else if (!wanted && _running) {
      stop();
    }
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _running = false;
    _route = null;
    _routeIdx = 0;
    _stalledTicks = 0;
  }

  Future<void> _tick() async {
    final now = DateTime.now().millisecondsSinceEpoch;

    // Commute excursion: every ~7 min, tour every neighboring village.
    if (_route == null &&
        _nextCommuteAt != 0 &&
        now >= _nextCommuteAt &&
        villages.isNotEmpty) {
      _planCommute();
    }

    _route ??= homeRoute;
    final idxBefore = _routeIdx;
    _followRoute();
    if (_routeIdx != idxBefore || _route == null) {
      _stalledTicks = 0;
    } else if (++_stalledTicks > 60) {
      // ~5 minutes without reaching a waypoint — respawn safe.
      x = 0;
      z = 10;
      _route = null;
      _routeIdx = 0;
      _stalledTicks = 0;
    }

    _recordExploredCell();
    await service.reportPresence({
      'x': absX,
      'z': absZ,
      'ry': 0,
      'name': VillagePrefs.avatarName(theme),
      'theme': theme,
    });
    unawaited(service.reportPosition({
      'name': VillagePrefs.avatarName(theme),
      'x': absX,
      'z': absZ,
      'tile': _geoKey(),
      'origin': _homeName(),
      'source': 'dashboard-wander',
    }));
  }

  /// Atlas cell ('gx,gy') the avatar is currently standing in.
  String _geoKey() {
    final gx = ((absX + 22) / tilePitch).floor();
    final gz = ((absZ + 22) / tilePitch).floor();
    return '$gx,$gz';
  }

  String _homeName() {
    for (final v in villages) {
      if (v['self'] == true) return v['name']?.toString() ?? '';
    }
    return '';
  }

  Set<String> get _occupiedGeo => {
        for (final v in villages)
          '${(v['geo'] as Map?)?['x']},${(v['geo'] as Map?)?['y']}',
      };

  /// Known-maps: remember every atlas cell this avatar enters so its
  /// explored map grows as it wanders the geo map.
  void _recordExploredCell() {
    final parts = _geoKey().split(',');
    final gx = int.tryParse(parts[0]) ?? 0;
    final gz = int.tryParse(parts[1]) ?? 0;
    if (gx < worldMinX || gx > worldMaxX || gz < worldMinY || gz > worldMaxY) {
      return;
    }
    final gkey = '$gx,$gz';
    if (gkey == _lastCell) return;
    _lastCell = gkey;

    String key;
    String label;
    var villageName = '';
    for (final v in villages) {
      final geo = (v['geo'] as Map?)?.cast<String, dynamic>() ?? {};
      if ('${geo['x']},${geo['y']}' == gkey) {
        villageName = v['name']?.toString() ?? '';
        break;
      }
    }
    if (villageName.isNotEmpty) {
      key = 'v:$gkey';
      label = villageName;
    } else {
      final bio = wildBiomeAt(gx, gz, _occupiedGeo);
      if (bio == null) return;
      key = 'w:$gkey';
      label = wildLabel(bio);
    }
    VillagePrefs.recordExplored(key, label);
  }

  /// Geo cells this avatar has explored ('gx,gy' pairs from prefs).
  List<(int, int)> _exploredCells() {
    final raw = VillagePrefs.load()['explored'];
    if (raw is! Map) return const [];
    final out = <(int, int)>[];
    for (final k in raw.keys) {
      final s = '$k';
      final parts = s.split(':');
      if (parts.length != 2) continue;
      final xy = parts[1].split(',');
      if (xy.length != 2) continue;
      final gx = int.tryParse(xy[0]);
      final gz = int.tryParse(xy[1]);
      if (gx != null && gz != null) out.add((gx, gz));
    }
    return out;
  }

  /// Stroll toward the current waypoint; sleepwalkers amble slower.
  void _followRoute() {
    final wps = _route!;
    if (_routeIdx >= wps.length) {
      _route = null;
      _routeIdx = 0;
      return;
    }
    final sleep = VillagePrefs.sleepwalkEnabled();
    final target = wps[_routeIdx];
    final dx = target.$1 - x, dz = target.$2 - z;
    final d = math.sqrt(dx * dx + dz * dz);
    if (d < 0.6) {
      _routeIdx++;
      return;
    }
    // ~2.2 units/sec stroll (sleepwalk ~1.0) per 5s tick.
    final step = math.min(d, (sleep ? 1.0 : 2.2) * 5.0);
    x += dx / d * step;
    z += dz / d * step;
  }

  /// Local-coords waypoint near the centre of geo cell (gx, gz), with a
  /// small deterministic jitter so visits don't all land on the same
  /// spot. Jitter stays well inside the ±22 cell half-width.
  (double, double) _cellWaypoint(int gx, int gz, math.Random rng) {
    final jx = (rng.nextDouble() - 0.5) * 16;
    final jz = (rng.nextDouble() - 0.5) * 16;
    return (gx * tilePitch - offX + jx, gz * tilePitch - offZ + jz);
  }

  /// Excursion planner. Wanderers range the whole geo map, preferring
  /// cells they haven't explored yet; sleepwalkers only revisit places
  /// already in their known map.
  void _planCommute() {
    final sleep = VillagePrefs.sleepwalkEnabled();
    final rng = math.Random(DateTime.now().millisecondsSinceEpoch);
    final wps = <(double, double)>[(0, -14)];

    if (sleep) {
      final known = _exploredCells();
      if (known.isEmpty) {
        _nextCommuteAt = DateTime.now().millisecondsSinceEpoch + 600000;
        return;
      }
      known.shuffle(rng);
      for (final c in known.take(2)) {
        wps.add(_cellWaypoint(c.$1, c.$2, rng));
      }
      _nextCommuteAt = DateTime.now().millisecondsSinceEpoch + 900000;
    } else {
      // Wander: up to 5 stops, biased toward unexplored cells.
      final known = _exploredCells().toSet();
      final unexplored = <(int, int)>[];
      for (var gx = worldMinX; gx <= worldMaxX; gx++) {
        for (var gz = worldMinY; gz <= worldMaxY; gz++) {
          if (!known.contains((gx, gz))) unexplored.add((gx, gz));
        }
      }
      for (var i = 0; i < 5; i++) {
        (int, int) cell;
        if (unexplored.isNotEmpty && rng.nextDouble() < 0.75) {
          cell = unexplored.removeAt(rng.nextInt(unexplored.length));
        } else {
          cell = (
            worldMinX + rng.nextInt(worldMaxX - worldMinX + 1),
            worldMinY + rng.nextInt(worldMaxY - worldMinY + 1),
          );
        }
        wps.add(_cellWaypoint(cell.$1, cell.$2, rng));
      }
      _nextCommuteAt = DateTime.now().millisecondsSinceEpoch + 420000;
    }

    wps.add((0, -14));
    wps.add((0, 0));
    _route = wps;
    _routeIdx = 0;
  }
}
