library trellis_shared.presentation.opa.view;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../application/services/auth_service.dart';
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
  OpaNavItem('settings', 'Settings', '⚙️'),
];

/// Navigation shown for this site. `site.dashboard.opa.views` in the site
/// config orders/filters tabs to match the site's purpose (e.g. Control
/// leads with Network, The Village with Village); absent config shows the
/// full registry.
///
/// Entries may be strings (built-in view ids) or objects:
/// `{id, label?, icon?, widget?, config?, roles?}` — `widget` names a dashboard
/// widget (booking_manager, treatment_notes, ...) rendered inside an
/// [OpaWidgetView] tab for purpose-built tools. `roles` (and the sibling
/// `opa.viewRoles` map for string entries) restrict a tab to user roles —
/// e.g. admin-only views whose endpoints would 403 for members.
List<OpaNavItem> opaNavItems() {
  List<OpaNavItem> items;
  Map<String, List<String>> viewRoles = const {};
  try {
    final dash = locator.get<ConfigService>().cachedConfig.dashboard;
    final opa = dash['opa'] as Map?;
    final vr = opa?['viewRoles'];
    if (vr is Map) {
      viewRoles = vr.map((k, v) => MapEntry(k.toString(),
          v is List ? v.map((e) => e.toString()).toList() : const <String>[]));
    }
    final views = opa?['views'] as List?;
    if (views != null && views.isNotEmpty) {
      final byId = {for (final i in opaAllNavItems) i.id: i};
      items = <OpaNavItem>[];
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
    } else {
      items = opaAllNavItems;
    }
  } catch (_) {
    items = opaAllNavItems;
  }
  return _filterOpaNavByRole(items, viewRoles);
}

/// Drop tabs the current user can't use. Role lists come from object
/// entries' `roles` or the `opa.viewRoles` map; absent config = visible
/// to everyone (member-facing views stay open).
List<OpaNavItem> _filterOpaNavByRole(
    List<OpaNavItem> items, Map<String, List<String>> viewRoles) {
  // Re-read object-entry roles: opaNavItems flattens entries to
  // OpaNavItem, so role data must be recovered from config here.
  Map<String, List<String>> entryRoles = const {};
  try {
    final dash = locator.get<ConfigService>().cachedConfig.dashboard;
    final views = (dash['opa'] as Map?)?['views'] as List?;
    if (views != null) {
      final roles = <String, List<String>>{};
      for (final v in views) {
        if (v is Map) {
          final id = v['id']?.toString() ?? '';
          final r = v['roles'];
          if (id.isNotEmpty && r is List) {
            roles[id] = r.map((e) => e.toString()).toList();
          }
        }
      }
      entryRoles = roles;
    }
  } catch (_) {}

  String? roleValue;
  try {
    roleValue = locator.get<AuthService>().userRole?.toStringValue();
  } catch (_) {}
  final normalized = roleValue?.toLowerCase() ?? '';

  bool allowed(String id) {
    // Settings is node administration — admin-only on every node unless
    // a site explicitly widens it via viewRoles/object-entry roles.
    final allowed = entryRoles[id] ??
        viewRoles[id] ??
        (id == 'settings' ? const ['admin', 'superAdmin'] : null);
    if (allowed == null || allowed.isEmpty) return true;
    return allowed.any((r) => r.toLowerCase() == normalized);
  }

  return items.where((i) => allowed(i.id)).toList();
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
        final requires = v['requires'];
        return {
          'widget': widget,
          'config': config is Map ? config.cast<String, dynamic>() : <String, dynamic>{},
          'requires': requires is Map
              ? requires.cast<String, dynamic>()
              : null,
        };
      }
    }
  } catch (_) {}
  return null;
}

/// Default OPA tab — `site.dashboard.opa.default`, else 'overview'.
String opaDefaultTab() {
  final items = opaNavItems();
  try {
    final dash = locator.get<ConfigService>().cachedConfig.dashboard;
    final d = (dash['opa'] as Map?)?['default']?.toString();
    if (d != null &&
        d.isNotEmpty &&
        items.any((i) => i.id == d)) {
      return d;
    }
  } catch (_) {}
  return items.isNotEmpty ? items.first.id : 'overview';
}
