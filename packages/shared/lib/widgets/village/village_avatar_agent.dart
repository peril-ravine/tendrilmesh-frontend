import 'dart:async';
import 'dart:math' as math;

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
    ((-6.0, -5.5), (-6.0, -6.5), (-6.0, -9.0)),   // Bulletin Board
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

    await service.reportPresence({
      'x': absX,
      'z': absZ,
      'ry': 0,
      'name': VillagePrefs.avatarName(theme),
      'theme': theme,
    });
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

  /// Route: home plaza → north gate → across the boundary → neighbor's
  /// plaza loop → back the same way. Coordinates are local to the home
  /// tile; the neighbor's offset is expressed relative to it.
  /// Grand tour: home gate → each peer village's plaza + building
  /// visits → home again. Runs every ~7 minutes while wandering.
  void _planCommute() {
    final peers = villages.where((v) => v['self'] != true).toList();
    if (peers.isEmpty) {
      _nextCommuteAt = DateTime.now().millisecondsSinceEpoch + 300000;
      return;
    }
    final wps = <(double, double)>[(0, -14)];
    for (final v in peers) {
      final geo = (v['geo'] as Map?)?.cast<String, dynamic>() ?? {};
      final gx = ((geo['x'] as num?)?.toInt() ?? 0) * tilePitch - offX;
      final gz = ((geo['y'] as num?)?.toInt() ?? 0) * tilePitch - offZ;
      // Cross the boundary, then tour the neighbor's home route
      // (plaza ring + building visits) translated to its tile.
      wps.add((gx * 0.5, gz * 0.5 - (gz.abs() > gx.abs() ? 8 : 0)));
      for (final p in homeRoute) {
        wps.add((gx + p.$1, gz + p.$2));
      }
    }
    wps.add((0, -14));
    wps.add((0, 0));
    _route = wps;
    _routeIdx = 0;
    _nextCommuteAt = DateTime.now().millisecondsSinceEpoch + 420000;
  }
}
