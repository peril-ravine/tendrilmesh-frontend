library tendrilmesh_shared.presentation.opa.view;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../application/services/auth_service.dart';
import '../../application/services/config_service.dart';
import '../../application/services/service_locator.dart';
import '../../infrastructure/api_client.dart';
import '../../widgets/widget_registry.dart';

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
      web.BroadcastChannel('tendrilmesh:canvas_orchestration');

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
/// with Merchandise per the TendrilMesh port.
/// Mutable so optional packages (tendrilmesh_village) can splice their nav
/// items in at install time — village inserts at index 1.
final List<OpaNavItem> opaAllNavItems = [
  OpaNavItem('overview', 'Overview', '📊'),
  OpaNavItem('network', 'Network', '🕸️'),
  OpaNavItem('commons', 'Commons', '📚'),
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
  OpaNavItem('help', 'Help', '❓'),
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
          // Defaults come from the canonical widget registry (widget
          // tabs) or the built-in nav entry (built-in ids) so a tab
          // looks the same on every node unless the site overrides.
          final builtin = byId[id];
          final widgetId = v['widget']?.toString();
          final meta = widgetId == null ? null : widgetMeta(widgetId);
          items.add(OpaNavItem(
            id,
            v['label']?.toString() ??
                meta?.title ??
                builtin?.label ??
                id,
            v['icon']?.toString() ?? meta?.emoji ?? builtin?.icon ?? '🧩',
          ));
        }
      }
    } else {
      items = opaAllNavItems;
    }
  } catch (_) {
    items = opaAllNavItems;
  }
  final filtered = _filterOpaNavByRole(items, viewRoles);
  // Overview is always the first tab, regardless of site ordering.
  final overviewIndex = filtered.indexWhere((i) => i.id == 'overview');
  if (overviewIndex > 0) {
    final overview = filtered.removeAt(overviewIndex);
    filtered.insert(0, overview);
  }
  return filtered;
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

/// Inject the built-in Commons tab into `site.dashboard.opa.views` for
/// every node — same pattern as [ensureBuiltinDashboardApps] for the
/// commons widget. Sites without a `views` list already get the tab via
/// [opaAllNavItems]; a `views` list that already declares `commons`
/// (string or `{id: 'commons'}`) wins and is left alone.
///
/// Inserted after `network` when present, else before `settings`, else
/// appended — keeps the tab near the other mesh surfaces rather than
/// trailing the admin tabs.
void ensureBuiltinOpaViews(Map<String, dynamic> dashboardConfig) {
  final opa = dashboardConfig['opa'];
  if (opa is! Map) return;
  final views = opa['views'];
  if (views is! List || views.isEmpty) return;

  bool isCommons(dynamic v) =>
      v == 'commons' || (v is Map && v['id']?.toString() == 'commons');
  if (views.any(isCommons)) return;

  int insertAt = views.length;
  for (var i = 0; i < views.length; i++) {
    final v = views[i];
    final id = v is String ? v : (v is Map ? v['id']?.toString() : null);
    if (id == 'network') {
      insertAt = i + 1;
      break;
    }
    if (id == 'settings') {
      insertAt = i;
      break;
    }
  }
  views.insert(insertAt, 'commons');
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
