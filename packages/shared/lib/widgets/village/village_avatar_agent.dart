import 'dart:async';

import 'village_prefs.dart';
import 'village_service.dart';

/// Drives the dashboard avatar's wander/sleepwalk simulation: walks a
/// deterministic plaza loop and posts presence so other villagers (local
/// and federated) see the avatar amble around while the user is on the
/// dashboard. Position is shared with the journal via [x]/[z].
class VillageAvatarAgent {
  VillageAvatarAgent({required this.service});

  final VillageService service;

  /// Plaza loop shared with the first-person world's coordinates.
  static const loop = [
    (0.0, 0.0), (4.0, 0.0), (4.0, 4.0), (0.0, 4.0), (-4.0, 4.0),
    (-4.0, 0.0), (-4.0, -4.0), (0.0, -4.0), (4.0, -4.0),
  ];

  Timer? _timer;
  final int _start = DateTime.now().millisecondsSinceEpoch;

  /// Current simulated position (world units, matches /village scene).
  double x = 0;
  double z = 10;

  bool _running = false;
  bool get running => _running;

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
  }

  Future<void> _tick(bool sleep) async {
    final t =
        (DateTime.now().millisecondsSinceEpoch - _start) / (sleep ? 14000 : 6000);
    final seg = t.floor() % loop.length;
    final f = t - t.floor();
    final a = loop[seg], b = loop[(seg + 1) % loop.length];
    x = a.$1 + (b.$1 - a.$1) * f;
    z = a.$2 + (b.$2 - a.$2) * f;
    await service.reportPresence({'x': x, 'z': z, 'ry': 0});
  }
}
