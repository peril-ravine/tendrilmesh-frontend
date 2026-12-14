library tendrilmesh_shared.application.layout_mode_service;

import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart';
import '../../infrastructure/logger.dart';

/// The two dashboard layout modes.
///
/// - [desktop]: the 3D perspective widget area (`div3d-viewport-stage`) with
///   free-floating widget cards. Requires hover + room to arrange.
/// - [mobile]: a flat, vertically-stacked, scrollable card layout with a
///   bottom tab bar. The 3D physics/transform loop is suspended.
enum LayoutMode { desktop, mobile }

/// Detects the viewport size and drives the dashboard's responsive layout mode.
///
/// It toggles a body class (`layout-desktop` / `layout-mobile`) that the CSS
/// keys off, and broadcasts mode changes over the shared canvas orchestration
/// channel so the 3D section can suspend/resume its animation loop.
///
/// Breakpoint is 1024px per roadmap 4.5.2. See docs/Planning/ (Phase 4.5).
class LayoutModeService {
  /// Width (px) at/above which desktop mode is used.
  static const int breakpoint = 1024;

  static const String _channelName = 'tendrilmesh:canvas_orchestration';

  LayoutMode _mode = LayoutMode.desktop;
  final StreamController<LayoutMode> _modeController =
      StreamController.broadcast();
  BroadcastChannel? _channel;
  bool _started = false;

  LayoutMode get mode => _mode;
  bool get isMobile => _mode == LayoutMode.mobile;
  bool get isDesktop => _mode == LayoutMode.desktop;

  /// Emits whenever the layout mode changes.
  Stream<LayoutMode> get modeChanges => _modeController.stream;

  /// Begin detecting and reacting to viewport size. Idempotent.
  void start() {
    if (_started) return;
    _started = true;

    _channel = BroadcastChannel(_channelName);

    // Initial evaluation + apply.
    _apply(_detect(), broadcast: true);

    // React to viewport changes (debounced via the browser's own coalescing).
    window.addEventListener(
        'resize',
        ((Event _) {
          final detected = _detect();
          if (detected != _mode) {
            _apply(detected, broadcast: true);
          }
        }).toJS);
  }

  LayoutMode _detect() {
    return window.innerWidth >= breakpoint
        ? LayoutMode.desktop
        : LayoutMode.mobile;
  }

  void _apply(LayoutMode mode, {bool broadcast = false}) {
    _mode = mode;

    final body = document.body;
    if (body != null) {
      body.classList.remove('layout-desktop');
      body.classList.remove('layout-mobile');
      body.classList.add(mode == LayoutMode.desktop
          ? 'layout-desktop'
          : 'layout-mobile');
    }

    TendrilMeshLogger.info('Layout mode: ${mode.name}');
    _modeController.add(mode);

    if (broadcast) {
      // Tell the 3D section to suspend (mobile) or resume (desktop) its loop.
      _channel?.postMessage(Map<Object, Object?>.from({
        'action': 'layout-mode',
        'mode': mode.name,
      }).jsify());
    }
  }

  void dispose() {
    _channel?.close();
    _modeController.close();
  }
}
