library trellis_shared.presentation.opa.view;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../application/services/config_service.dart';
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
const List<OpaNavItem> opaAllNavItems = [
  OpaNavItem('overview', 'Overview', '📊'),
  OpaNavItem('village', 'Village', '🏡'),
  OpaNavItem('network', 'Network', '🕸️'),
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

/// Navigation shown for this site. `site.dashboard.opa.views` in the site
/// config orders/filters tabs to match the site's purpose (e.g. Control
/// leads with Network, The Village with Village); absent config shows the
/// full registry.
///
/// Entries may be strings (built-in view ids) or objects:
/// `{id, label?, icon?, widget?, config?}` — `widget` names a dashboard
/// widget (booking_manager, treatment_notes, ...) rendered inside an
/// [OpaWidgetView] tab for purpose-built tools.
List<OpaNavItem> opaNavItems() {
  try {
    final dash = locator.get<ConfigService>().cachedConfig.dashboard;
    final opa = dash['opa'] as Map?;
    final views = opa?['views'] as List?;
    if (views != null && views.isNotEmpty) {
      final byId = {for (final i in opaAllNavItems) i.id: i};
      final items = <OpaNavItem>[];
      for (final v in views) {
        if (v is String) {
          final item = byId[v];
          if (item != null) items.add(item);
        } else if (v is Map) {
          final id = v['id']?.toString() ?? '';
          if (id.isEmpty) continue;
          items.add(OpaNavItem(
            id,
            v['label']?.toString() ?? id,
            v['icon']?.toString() ?? '🧩',
          ));
        }
      }
      return items;
    }
  } catch (_) {}
  return opaAllNavItems;
}

/// Widget backing a custom OPA tab, or null for built-in tabs.
/// Returns `{widget: <id>, config: {...}}` from `site.dashboard.opa.views`.
Map<String, dynamic>? opaWidgetTabConfig(String tab) {
  try {
    final dash = locator.get<ConfigService>().cachedConfig.dashboard;
    final views = (dash['opa'] as Map?)?['views'] as List?;
    if (views == null) return null;
    for (final v in views) {
      if (v is Map && v['id']?.toString() == tab) {
        final widget = v['widget']?.toString();
        if (widget == null || widget.isEmpty) return null;
        final config = v['config'];
        return {
          'widget': widget,
          'config': config is Map ? config.cast<String, dynamic>() : <String, dynamic>{},
        };
      }
    }
  } catch (_) {}
  return null;
}

/// Default OPA tab — `site.dashboard.opa.default`, else 'overview'.
String opaDefaultTab() {
  try {
    final dash = locator.get<ConfigService>().cachedConfig.dashboard;
    final d = (dash['opa'] as Map?)?['default']?.toString();
    if (d != null && d.isNotEmpty) return d;
  } catch (_) {}
  return 'overview';
}
