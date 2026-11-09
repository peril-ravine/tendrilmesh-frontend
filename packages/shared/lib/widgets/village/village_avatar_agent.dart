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

  /// Atlas tile pitch — must match the renderer's _tilePitch.
  static const tilePitch = 44.0;

  Timer? _timer;
  final int _start = DateTime.now().millisecondsSinceEpoch;

  /// Home tile's atlas offset (set by the widget from /village/atlas).
  double offX = 0;
  double offZ = 0;

  /// Peer villages from the atlas: [{name, slug, geo:{x,y}}].
  List<Map<String, dynamic>> villages = const [];

  /// Current simulated position, LOCAL to the home tile.
  double x = 0;
  double z = 10;

  /// Absolute atlas position (what presence posts).
  double get absX => x + offX;
  double get absZ => z + offZ;

  bool _running = false;
  bool get running => _running;

  // Commute state: waypoint list in LOCAL coords (may leave the home
  // tile), index, and cooldown.
  List<(double, double)>? _commute;
  int _commuteIdx = 0;
  int _nextCommuteAt = 0;

  /// (Re)start if a behaviour toggle calls for it; safe to call often.
  void sync() {
    final sleep = VillagePrefs.sleepwalkEnabled();
    final wanted = VillagePrefs.wanderEnabled() || sleep;
    if (wanted && !_running) {
      _running = true;
      _tick(sleep);
      _timer = Timer.periodic(const Duration(seconds: 5), (_) => _tick(sleep));
    } else if (!wanted && _running) {
      stop();
    }
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _running = false;
    _commute = null;
  }

  Future<void> _tick(bool sleep) async {
    final now = DateTime.now().millisecondsSinceEpoch;

    // Commute excursion: every ~5 min, visit an adjacent village.
    if (_commute == null &&
        _nextCommuteAt != 0 &&
        now >= _nextCommuteAt &&
        villages.isNotEmpty) {
      _planCommute();
    }

    if (_commute != null) {
      _followCommute();
    } else {
      _followLoop(now, sleep);
    }

    await service.reportPresence({'x': absX, 'z': absZ, 'ry': 0});
  }

  void _followLoop(int now, bool sleep) {
    final t = (now - _start) / (sleep ? 14000 : 6000);
    final seg = t.floor() % loop.length;
    final f = t - t.floor();
    final a = loop[seg], b = loop[(seg + 1) % loop.length];
    x = a.$1 + (b.$1 - a.$1) * f;
    z = a.$2 + (b.$2 - a.$2) * f;
  }

  /// Route: home plaza → north gate → across the boundary → neighbor's
  /// plaza loop → back the same way. Coordinates are local to the home
  /// tile; the neighbor's offset is expressed relative to it.
  void _planCommute() {
    // Pick a deterministic-ish neighbor (rotate by time).
    final peers = villages.where((v) => v['self'] != true).toList();
    if (peers.isEmpty) {
      _nextCommuteAt = DateTime.now().millisecondsSinceEpoch + 300000;
      return;
    }
    final v = peers[(DateTime.now().millisecondsSinceEpoch ~/ 300000) %
        peers.length];
    final geo = (v['geo'] as Map?)?.cast<String, dynamic>() ?? {};
    final gx = ((geo['x'] as num?)?.toInt() ?? 0) * tilePitch - offX;
    final gz = ((geo['y'] as num?)?.toInt() ?? 0) * tilePitch - offZ;

    // Waypoints: exit toward the neighbor's side, cross, tour its loop,
    // return. Neighbor loop = home loop translated by (gx, gz).
    final wps = <(double, double)>[(0, -14)];
    // Cross the boundary midway, then enter the neighbor's ring.
    wps.add((gx * 0.5, gz * 0.5 - (gz.abs() > gx.abs() ? 8 : 0)));
    wps.add((gx, gz - 14));
    for (final p in loop) {
      wps.add((gx + p.$1, gz + p.$2));
    }
    wps.add((gx, gz + 14));
    wps.add((0, -14));
    wps.add((0, 0));
    _commute = wps;
    _commuteIdx = 0;
    _nextCommuteAt = DateTime.now().millisecondsSinceEpoch + 420000;
  }

  void _followCommute() {
    final wps = _commute!;
    if (_commuteIdx >= wps.length) {
      _commute = null;
      _commuteIdx = 0;
      return;
    }
    final target = wps[_commuteIdx];
    final dx = target.$1 - x, dz = target.$2 - z;
    final d = math.sqrt(dx * dx + dz * dz);
    if (d < 0.6) {
      _commuteIdx++;
      return;
    }
    // ~3 units/sec stroll toward the waypoint.
    final step = math.min(d, 3.0 * 5.0); // per 5s tick
    x += dx / d * step;
    z += dz / d * step;
  }
}
