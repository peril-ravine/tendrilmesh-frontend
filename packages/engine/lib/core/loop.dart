import 'dart:js_interop';
import 'package:web/web.dart' as web;

/// requestAnimationFrame loop with delta-time. Engine-owned; games
/// register one tick callback.
class EngineLoop {
  EngineLoop(this.tick);

  /// Called each frame with seconds since last frame (clamped).
  final void Function(double dt) tick;

  int? _rafId;
  double _last = 0;
  bool _running = false;

  void start() {
    if (_running) return;
    _running = true;
    _last = web.window.performance.now();
    _schedule();
  }

  void stop() {
    _running = false;
    final id = _rafId;
    if (id != null) web.window.cancelAnimationFrame(id);
    _rafId = null;
  }

  void _schedule() {
    if (!_running) return;
    _rafId = web.window
        .requestAnimationFrame(((num t) {
      final now = t.toDouble();
      final dt = ((now - _last) / 1000).clamp(0.0, 0.1);
      _last = now;
      tick(dt);
      _schedule();
    }).toJS);
  }
}
