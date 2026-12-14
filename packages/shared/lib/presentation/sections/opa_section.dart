library tendrilmesh_shared.presentation.sections.opa;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart';

import '../../application/services/dependency_service.dart';
import '../../application/services/realtime_service.dart';
import '../../application/services/service_locator.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../widgets/widget_lifecycle.dart'
    show liveEventMatches, onWidgetRemoved;
import '../opa/capabilities.dart';
import '../opa/opa_view.dart';
import '../opa/views/availability_view.dart';
import '../opa/views/comments_view.dart';
import '../opa/views/content_view.dart';
import '../opa/views/developer_view.dart';
import '../opa/views/events_view.dart';
import '../opa/views/fanbase_view.dart';
import '../opa/views/help_view.dart';
import '../opa/views/overview_view.dart';
import '../opa/views/projects_view.dart';
import '../opa/views/series_view.dart';
import '../opa/views/settings_view.dart';
import '../opa/views/site_view.dart';
import '../opa/views/support_view.dart';
import '../opa/views/network_view.dart';
import '../opa/views/widget_view.dart';
import '../dom.dart';

/// Field set shared by the plain content tabs (title/slug/date/body/image).
List<OpaFieldDef> _stdFields(String titleField) => [
      OpaFieldDef(titleField, 'Title', required: true),
      OpaFieldDef('slug', 'Slug'),
      OpaFieldDef('date', 'Date'),
      OpaFieldDef('image', 'Image', type: 'image'),
      OpaFieldDef('excerpt', 'Excerpt', type: 'textarea'),
      OpaFieldDef('body', 'Body', type: 'rich'),
      OpaFieldDef('status', 'Status', type: 'select', options: {
        'published': 'Published',
        'draft': 'Draft',
      }),
    ];

/// Cheap endpoint each tab needs to be useful. Probed once when the OPA
/// stage mounts — tabs whose backend 404s (e.g. node-only APIs on
/// tendrilmesh-control) are hidden so each server shows only what it serves.
/// Mutable so optional packages (tendrilmesh_village) register their tab
/// probes/dependencies at install time.
final Map<String, String> opaTabProbes = {
  'projects': '/content/projects',
  'blogs': '/content/blog',
  'series': '/admin/series?per_page=1',
  'events': '/content/events',
  'media': '/content/gallery',
  'merch': '/content/merch',
  'fanbase': '/admin/fans?per_page=1',
  'comments': '/admin/comments?per_page=1',
  'support': '/support/tickets?per_page=1',
  // Served by both tendrilmesh-control and the node kernel — the developer
  // view degrades per-section inside (ticket endpoints fall back to
  // node-local /support/tickets).
  'network': '/admin/nodes?per_page=1',
  'developer': '/admin/nodes/metrics/summary',
  'site': '/admin/site-config',
  'settings': '/admin/site-config',
  'availability': '/booking/admin/providers',
};

/// Runtime dependencies for built-in tabs — same `requires` spec shape
/// as dashboard widgets (`{endpoint, path, expect}`). A tab whose
/// dependency doesn't hold is hidden exactly like a failed probe, and
/// reappears when it does. Custom widget tabs can declare `requires`
/// in their `site.dashboard.opa.views` entry instead.
final Map<String, Map<String, dynamic>> opaTabDependencies = {
  'commons': {
    'endpoint': '/digital-commons/enabled',
    'path': 'enabled',
    'expect': true,
  },
};

/// OPA tab registry — one [OpaView] factory per navigation destination.
/// Content tabs reuse [OpaContentView] with per-collection field configs.
final Map<String, OpaView Function()> opaViewFactories = {
  'overview': OpaOverviewView.new,
  'availability': OpaAvailabilityView.new,
  'network': OpaNetworkView.new,
  // Commons reuses the injected `digital_commons` dashboard app — its
  // template + data endpoints come from _appConfig(); the tab is gated
  // by the same /digital-commons/enabled dependency as the widget.
  'commons': () => OpaWidgetView('digital_commons', const <String, dynamic>{}),
  'projects': OpaProjectsView.new,
  'blogs': () => OpaContentView(OpaContentConfig(
        id: 'blogs',
        title: 'Blogs',
        icon: '📝',
        collection: 'blog',
        subtitle: 'Articles and posts',
        detailPath: '/blog',
        fields: _stdFields('title'),
      )),
  'series': OpaSeriesView.new,
  'events': OpaEventsView.new,
  'media': () => OpaContentView(OpaContentConfig(
        id: 'media',
        title: 'Media',
        icon: '🖼️',
        collection: 'gallery',
        subtitle: 'Images and media collections',
        detailPath: '/gallery',
        fields: [
          OpaFieldDef('title', 'Title', required: true),
          OpaFieldDef('slug', 'Slug'),
          OpaFieldDef('image', 'Image', type: 'image'),
          OpaFieldDef('video', 'Video', type: 'media', assetType: 'video'),
          OpaFieldDef('audio', 'Audio', type: 'media', assetType: 'audio'),
          OpaFieldDef('body', 'Description', type: 'rich'),
          OpaFieldDef('status', 'Status', type: 'select', options: {
            'published': 'Published',
            'draft': 'Draft',
          }),
        ],
      )),
  'merch': () => OpaContentView(OpaContentConfig(
        id: 'merch',
        title: 'Merch',
        icon: '🛍️',
        collection: 'merch',
        subtitle: 'Products and store items',
        detailPath: '/merch',
        fields: [
          OpaFieldDef('name', 'Name', required: true),
          OpaFieldDef('slug', 'Slug'),
          OpaFieldDef('price', 'Price'),
          OpaFieldDef('image', 'Image', type: 'image'),
          OpaFieldDef('description', 'Description', type: 'textarea'),
          OpaFieldDef('stock', 'Stock'),
          OpaFieldDef('status', 'Status', type: 'select', options: {
            'published': 'Published',
            'draft': 'Draft',
          }),
        ],
      )),
  'statuses': () => OpaContentView(OpaContentConfig(
        id: 'statuses',
        title: 'Statuses',
        icon: '✨',
        collection: 'statuses',
        subtitle: 'Micro-posts and status updates',
        autoDate: true,
        fields: [
          OpaFieldDef('body', 'Content', type: 'textarea', required: true),
          OpaFieldDef('image', 'Image', type: 'image'),
          OpaFieldDef('link', 'Link'),
          OpaFieldDef('status', 'Status', type: 'select', options: {
            'published': 'Published',
            'draft': 'Draft',
          }),
        ],
      )),
  'fanbase': OpaFanbaseView.new,
  'help': OpaHelpView.new,
  'comments': OpaCommentsView.new,
  'support': OpaSupportView.new,
  'developer': OpaDeveloperView.new,
  'site': OpaSiteView.new,
  'settings': OpaSettingsView.new,
};

/// API path prefixes (or bare collection names) whose server mutations
/// should live-refresh each view — shared by the tab stage and the
/// dashboard widget wrapper via [liveUpdateWidget]. An empty set
/// refreshes on any `content.updated` broadcast.
final Map<String, Set<String>> opaViewLivePrefixes = {
  'overview': {},
  'network': {'/admin/nodes', '/village/gaps'},
  'projects': {'/api/content/projects', 'projects'},
  'blogs': {'/api/content/blog', 'blog'},
  'series': {'/api/admin/series', '/api/content/series', 'series'},
  'events': {'/api/content/events', 'events'},
  'media': {'/api/content/gallery', 'gallery'},
  'merch': {'/api/content/merch', 'merch', '/api/admin/merch-sales'},
  'statuses': {'/api/content/statuses', 'statuses'},
  'fanbase': {'/api/admin/fans', '/api/admin/fan-groups', 'fans', 'fan-groups'},
  'comments': {'/api/admin/comments', 'comments'},
  'support': {'/api/support/tickets', '/api/admin/support', 'support'},
  'developer': {},
  'help': {},
  'site': {'/api/admin/site-config'},
  'settings': {'/api/admin/site-config', '/api/village'},
  'availability': {'/api/booking'},
};

/// Render the OPA tabbed stage — the paired section for `opaControlBar`.
///
/// Behaves like the PerilRavine dashboard's ViewRouter: the active tab is
/// synced to `location.hash` (`#projects`), views lazy-mount on first
/// visit, and `navigate` broadcasts on `tendrilmesh:canvas_orchestration`
/// switch tabs. Navigating away from a tab calls its `destroy()` so
/// timers/subscriptions don't leak.
Element renderOpaSection(Section section, DesignTokens? designTokens) {
  final stage = document.createElement('div') as HTMLDivElement;
  stage.className = 'opa-stage';
  stage.id = section.id;

  final viewport = document.createElement('div') as HTMLDivElement;
  viewport.className = 'opa-viewport';
  stage.appendChild(viewport);

  final orchestratorChannel =
      BroadcastChannel('tendrilmesh:canvas_orchestration');

  // A bogus or unavailable hash must not leave the stage blank — only
  // accept tabs that exist in the nav.
  final hashTab = _tabFromHash(window.location.hash);
  final knownTabs = opaNavItems().map((i) => i.id).toSet();
  String activeTab = (hashTab != null && knownTabs.contains(hashTab))
      ? hashTab
      : opaDefaultTab();
  OpaView? currentView;
  final mounted = <String, OpaView>{};

  // Tabs whose backing API exists on this server live in the shared
  // OpaCapabilities registry — probes run async after first paint, and
  // views subscribe to its changes stream.
  bool _available(String tab) => OpaCapabilities.instance.isAvailable(tab);

  void _hideNavButton(String tab) {
    final nav = document.getElementById('opa-nav');
    if (nav == null) return;
    final btn = nav.querySelector('[data-opa-nav="${tab}"]');
    (btn as HTMLElement?)?.style.display = 'none';
  }

  void _showNavButton(String tab) {
    final nav = document.getElementById('opa-nav');
    if (nav == null) return;
    final btn = nav.querySelector('[data-opa-nav="${tab}"]');
    (btn as HTMLElement?)?.style.display = '';
  }

  /// `requires` spec for a tab: built-in registry first, then the
  /// custom widget view's declared spec, then the widget's built-in
  /// dependency (e.g. a commons-backed tab hides with the widget).
  /// Null = no dependency.
  Map<String, dynamic>? _tabRequires(String tab) {
    final builtin = opaTabDependencies[tab];
    if (builtin != null) return builtin;
    final widget = opaWidgetTabConfig(tab);
    final spec = widget?['requires'];
    if (spec is Map) return spec.cast<String, dynamic>();
    final widgetId = widget?['widget']?.toString();
    if (widgetId != null) {
      final dep = widgetDependencies[widgetId];
      if (dep != null) return dep;
    }
    return null;
  }

  final loaded = <String>{};

  // Render-on-change (Roadmap K): paint into a detached host, compare
  // the normalized innerHTML read-back against the last committed
  // render, and touch the live DOM only when it differs — realtime
  // repaints of unchanged views cost zero DOM writes. Tab switches
  // always commit because the tracked HTML belongs to the outgoing
  // view.
  String? _lastViewHtml;

  void paint(OpaView view) {
    final host = document.createElement('div') as HTMLDivElement;
    host.className = 'opa-view-host';
    view.paint(host);
    final html = '${host.innerHTML}';
    if (html == _lastViewHtml) return;
    _lastViewHtml = html;
    viewport.innerHTML = ''.toJS;
    viewport.appendChild(host);
  }

  /// Factory for a tab: built-in view, or a widget-backed custom tab
  /// declared in `site.dashboard.opa.views`.
  OpaView Function()? tabFactory(String tab) {
    final builtIn = opaViewFactories[tab];
    if (builtIn != null) return builtIn;
    final widget = opaWidgetTabConfig(tab);
    if (widget == null) return null;
    return () => OpaWidgetView(
        widget['widget'] as String,
        (widget['config'] as Map?)?.cast<String, dynamic>() ??
            <String, dynamic>{});
  }

  void activate(String tab) {
    if (!_available(tab)) {
      // Unknown/unavailable tab (bogus deep link, probe-hidden tab) —
      // fall back to the configured default instead of a blank stage.
      final fallback = opaDefaultTab();
      if (tab != fallback && fallback != activeTab) {
        activate(fallback);
      }
      return;
    }
    final factory = tabFactory(tab);
    if (factory == null) return;

    final normalized = tab;
    final switching = normalized != activeTab;
    if (switching) {
      activeTab = normalized;
      // Keep hash in sync without spamming history.
      final hash = '#$activeTab';
      if (window.location.hash != hash) {
        window.history.replaceState(null, '', hash);
      }
      _markActiveNav(normalized);
      currentView?.destroy();
    }

    final view = mounted.putIfAbsent(normalized, factory);
    currentView = view;
    view.rerender = () => paint(view);

    if (loaded.add(normalized)) {
      // First visit: load data, then paint. Subsequent visits paint the
      // cached view immediately (views refresh via their own actions).
      unawaited(view.load().then((_) => paint(view)));
    } else {
      paint(view);
    }
  }

  /// Tabs whose existence probe failed — dependency checks must not
  /// resurrect them (a `requires` endpoint can succeed while the tab's
  /// own backing route 404s).
  final probeFailedTabs = <String>{};

  /// Evaluate `requires` specs for visible tabs — hide tabs whose
  /// backing state doesn't hold (e.g. village unhosted) and restore
  /// ones whose dependency came back. Re-runs on mutation broadcasts.
  Future<void> _probeDependencies() async {
    final deps = DependencyService.instance;
    final visible = opaNavItems().map((i) => i.id).toSet();
    await Future.wait(visible.map((tab) async {
      if (probeFailedTabs.contains(tab)) return;
      final spec = _tabRequires(tab);
      if (spec == null) return;
      final met = await deps.evaluate(spec);
      if (met) {
        if (OpaCapabilities.instance.unavailable.contains(tab)) {
          OpaCapabilities.instance.markAvailable(tab);
          _showNavButton(tab);
        }
      } else {
        OpaCapabilities.instance.markUnavailable(tab);
        _hideNavButton(tab);
        if (activeTab == tab) activate(opaDefaultTab());
      }
    }));
  }

  /// Probe each tab's endpoint; hide tabs that 404 so the nav only shows
  /// destinations this server can actually serve.
  Future<void> _probeCapabilities() async {
    ApiClient? api;
    try {
      api = locator.get<ApiClient>();
    } catch (_) {
      return; // No API client — leave all tabs visible.
    }
    // Only probe tabs the user can actually see — role-filtered tabs
    // would just collect 403s.
    final visible = opaNavItems().map((i) => i.id).toSet();
    probeFailedTabs.clear();
    await Future.wait(opaTabProbes.entries
        .where((e) => visible.contains(e.key))
        .map((entry) async {
      try {
        // Raw GET — probes only care that the endpoint exists; some
        // return bare arrays which getJson() would reject.
        await api!.get(entry.value);
      } catch (_) {
        // Any failure means this server can't serve the tab — control's
        // /api/content/{id} route 500s on collection names, node-only
        // admin routes 404. The tab's own view would only show an error.
        probeFailedTabs.add(entry.key);
        OpaCapabilities.instance.markUnavailable(entry.key);
        _hideNavButton(entry.key);
        if (activeTab == entry.key) activate(opaDefaultTab());
      }
    }));
    await _probeDependencies();
  }

  // Listen for navigate broadcasts (control bar buttons, quick actions,
  // stat-card links inside views all use `data-action="navigate"`).
  orchestratorChannel.onmessage = ((MessageEvent event) {
    final dynamic jsData = event.data;
    final data = messageDataMap(jsData);
    if (data == null) return;
    if (data['action']?.toString() == 'navigate') {
      final target = data['target']?.toString() ?? '';
      if (tabFactory(target) != null &&
          target != activeTab &&
          _available(target)) {
        activate(target);
      }
    }
  }).toJS;

  // In-view click delegation: data-action="navigate" targets tabs,
  // data-action="refresh" etc. handled by each view's own mount().
  stage.addEventListener('click', ((MouseEvent e) {
    final target = e.target as Element?;
    final nav = target?.closest('[data-action="navigate"]');
    if (nav == null) return;
    e.preventDefault();
    final dest = nav.getAttribute('data-target') ?? '';
    if (tabFactory(dest) != null && _available(dest)) {
      activate(dest);
    }
  }).toJS);

  // Hash changes (back/forward) switch tabs too.
  void onHashChange(Event _) {
    final tab = _tabFromHash(window.location.hash);
    if (tab != null && tab != activeTab) {
      activate(tab);
    }
  }

  window.addEventListener('hashchange', onHashChange.toJS);
  onWidgetRemoved(stage, () {
    window.removeEventListener('hashchange', onHashChange.toJS);
  });

  _markActiveNav(activeTab);
  activate(activeTab);
  unawaited(_probeCapabilities());

  // Live updates: when the server broadcasts a mutation matching the
  // active tab, reload that view in place. No-op without a live socket —
  // views keep their own refresh actions as the fallback.
  try {
    final realtime = locator.get<RealtimeService>();
    if (realtime.isLive) {
      final domain = window.location.hostname;
      for (final channel
          in ['content-updates.$domain', 'site-updates.$domain']) {
        realtime.subscribe(channel);
      }
      Timer? debounce;
      Timer? depDebounce;
      final sub = realtime.events.listen((event) {
        final name = (event['event'] ?? event['type'])?.toString() ?? '';
        final isMutation = name == 'content.updated';
        final isConfig =
            name == 'config-updated' || name == 'page-changed';
        final isVillage = name == 'village-updated';
        if (!isMutation && !isConfig && !isVillage) return;
        // Dependency-gated tabs can flip on any of these — re-check
        // them (debounced) so e.g. unhosting hides the Village tab.
        depDebounce?.cancel();
        depDebounce = Timer(const Duration(milliseconds: 700), () {
          unawaited(_probeDependencies());
        });
        // Widget-backed tabs manage their own refresh — skip the
        // view-level reload so unrelated mutations don't remount them.
        if (opaWidgetTabConfig(activeTab) != null) return;
        if (isMutation &&
            !liveEventMatches(event, opaViewLivePrefixes[activeTab])) {
          return;
        }
        final view = currentView;
        if (view == null || !loaded.contains(activeTab)) return;
        debounce?.cancel();
        debounce = Timer(const Duration(milliseconds: 500), () {
          unawaited(view.load().then((_) {
            if (view == currentView && stage.isConnected) paint(view);
          }));
        });
      });
      onWidgetRemoved(stage, () {
        unawaited(sub.cancel());
        debounce?.cancel();
        depDebounce?.cancel();
      });
    }
  } catch (_) {
    // RealtimeService not registered — live updates simply stay off.
  }

  return stage;
}

String? _tabFromHash(String hash) {
  final tab = hash.replaceFirst('#', '').trim();
  return tab.isEmpty ? null : tab;
}

void _markActiveNav(String tab) {
  final nav = document.getElementById('opa-nav');
  if (nav == null) return;
  final buttons = nav.querySelectorAll('[data-opa-nav]');
  for (var i = 0; i < buttons.length; i++) {
    final btn = buttons.item(i) as Element?;
    if (btn == null) continue;
    btn.classList.toggle('active', btn.getAttribute('data-opa-nav') == tab);
  }
}
