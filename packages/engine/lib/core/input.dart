import 'dart:js_interop';
import 'package:web/web.dart' as web;

/// Keyboard + pointer input state. Attach to a canvas/window; poll
/// per frame. Touch drags map onto the same look-delta path.
class EngineInput {
  final Set<String> keys = {};

  /// Accumulated look delta (radians-ish pixels) since last poll.
  double lookDX = 0, lookDY = 0;

  /// Movement axes, -1..1 — WASD + arrows.
  double get moveX =>
      (keys.contains('KeyD') || keys.contains('ArrowRight') ? 1 : 0) -
      (keys.contains('KeyA') || keys.contains('ArrowLeft') ? 1 : 0);
  double get moveZ =>
      (keys.contains('KeyS') || keys.contains('ArrowDown') ? 1 : 0) -
      (keys.contains('KeyW') || keys.contains('ArrowUp') ? 1 : 0);
  bool get sprint => keys.contains('ShiftLeft') || keys.contains('ShiftRight');

  double? _lastPX, _lastPY;
  bool _dragging = false;

  void attach(web.EventTarget target) {
    web.window.addEventListener('keydown', _onKeyDown.toJS);
    web.window.addEventListener('keyup', _onKeyUp.toJS);
    target.addEventListener('mousedown', _onDown.toJS);
    target.addEventListener('mousemove', _onMove.toJS);
    target.addEventListener('mouseup', _onUp.toJS);
    target.addEventListener('touchstart', _onTouchStart.toJS);
    target.addEventListener('touchmove', _onTouchMove.toJS);
    target.addEventListener('touchend', _onUp.toJS);
  }

  void detach(web.EventTarget target) {
    web.window.removeEventListener('keydown', _onKeyDown.toJS);
    web.window.removeEventListener('keyup', _onKeyUp.toJS);
    target.removeEventListener('mousedown', _onDown.toJS);
    target.removeEventListener('mousemove', _onMove.toJS);
    target.removeEventListener('mouseup', _onUp.toJS);
    target.removeEventListener('touchstart', _onTouchStart.toJS);
    target.removeEventListener('touchmove', _onTouchMove.toJS);
    target.removeEventListener('touchend', _onUp.toJS);
    keys.clear();
  }

  /// Consume accumulated look delta (call once per frame).
  (double, double) consumeLook() {
    final d = (lookDX, lookDY);
    lookDX = 0;
    lookDY = 0;
    return d;
  }

  void _onKeyDown(web.Event e) {
    final ke = e as web.KeyboardEvent;
    keys.add(ke.code);
  }

  void _onKeyUp(web.Event e) {
    final ke = e as web.KeyboardEvent;
    keys.remove(ke.code);
  }

  void _onDown(web.Event e) {
    _dragging = true;
    final me = e as web.MouseEvent;
    _lastPX = me.clientX.toDouble();
    _lastPY = me.clientY.toDouble();
  }

  void _onMove(web.Event e) {
    if (!_dragging) return;
    final me = e as web.MouseEvent;
    final x = me.clientX.toDouble(), y = me.clientY.toDouble();
    lookDX += x - (_lastPX ?? x);
    lookDY += y - (_lastPY ?? y);
    _lastPX = x;
    _lastPY = y;
  }

  void _onTouchStart(web.Event e) {
    final te = e as web.TouchEvent;
    if (te.touches.length == 0) return;
    final t = te.touches.item(0);
    _lastPX = t?.clientX.toDouble();
    _lastPY = t?.clientY.toDouble();
    _dragging = true;
  }

  void _onTouchMove(web.Event e) {
    if (!_dragging) return;
    final te = e as web.TouchEvent;
    if (te.touches.length == 0) return;
    final t = te.touches.item(0);
    if (t == null) return;
    final x = t.clientX.toDouble(), y = t.clientY.toDouble();
    lookDX += x - (_lastPX ?? x);
    lookDY += y - (_lastPY ?? y);
    _lastPX = x;
    _lastPY = y;
  }

  void _onUp(web.Event _) {
    _dragging = false;
    _lastPX = null;
    _lastPY = null;
  }
}
