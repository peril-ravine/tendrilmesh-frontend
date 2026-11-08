library trellis_shared.presentation.opa.view;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../application/services/service_locator.dart';
import '../../infrastructure/api_client.dart';

/// Base class for OPA dashboard views — port of PerilRavine's
/// `DashboardView` lifecycle: [load] fetches data, [render] returns HTML,
/// [mount] wires events on the freshly-rendered root, [destroy] cleans up
/// when navigating away.
abstract class OpaView {
  /// Provided by the host: re-render this view in place.
  late void Function() rerender;

  /// Root element the view was rendered into.
  late web.Element root;

  /// Shared API client (base URL includes /api).
  ApiClient get api => locator.get<ApiClient>();

  /// Optional async data load before first render.
  Future<void> load() async {}

  /// View HTML.
  String render();

  /// Wire event handlers after HTML is in the DOM.
  void mount() {}

  /// Called when navigating away — cancel timers/subscriptions.
  void destroy() {}

  /// Navigate to another OPA tab via the orchestration channel.
  void go(String tab) {
    _channel.postMessage({'action': 'navigate', 'target': tab}.jsify());
  }

  static final web.BroadcastChannel _channel =
      web.BroadcastChannel('trellis:canvas_orchestration');

  /// Render the view's HTML into [container] and mount it.
  void paint(web.Element container) {
    container.innerHTML = render().toJS;
    root = container;
    mount();
  }
}

/// One OPA navigation destination.
class OpaNavItem {
  final String id;
  final String label;
  final String icon;

  const OpaNavItem(this.id, this.label, this.icon);
}

/// OPA navigation — mirrors PerilRavine's dashboard nav ordering, extended
/// with Merchandise per the Trellis port.
const List<OpaNavItem> opaNavItems = [
  OpaNavItem('overview', 'Overview', '📊'),
  OpaNavItem('projects', 'Projects', '🚀'),
  OpaNavItem('blogs', 'Blogs', '📝'),
  OpaNavItem('series', 'Series', '🗂️'),
  OpaNavItem('events', 'Events', '📅'),
  OpaNavItem('media', 'Media', '🖼️'),
  OpaNavItem('merch', 'Merch', '🛍️'),
  OpaNavItem('fanbase', 'Fanbase', '🧑‍🤝‍🧑'),
  OpaNavItem('comments', 'Comments', '💬'),
  OpaNavItem('support', 'Support', '🎫'),
  OpaNavItem('developer', 'Developer', '🛠️'),
  OpaNavItem('site', 'Site', '🌐'),
];
