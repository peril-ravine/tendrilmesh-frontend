library tendrilmesh_domicile;

import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart';
import 'package:tendrilmesh_shared/tendrilmesh_shared.dart';
import 'package:tendrilmesh_shared/presentation/sections.dart';

void main() {
  final appLogger = AppLogger()
    ..setLevel(TendrilMeshLogger.INFO)
    ..addTransport(WebLogTransport());
  locator.register<AppLogger>(appLogger);
  TendrilMeshLogger.attach(appLogger);
  DomicileApp().init().catchError((error, stackTrace) {
    TendrilMeshLogger.error('Failed to initialize Domicile', error, stackTrace);
  });
}

/// Domicile — the member self-service shell (Workstream P.4, X.9).
///
/// Thin by design: chrome renders from the `domicile_gate` /
/// `domicile_shell` / `domicile_app_links` templates (site-overridable
/// via /api/templates), the site definition's `domicile` block declares
/// which member views exist (`views: [{id, label?, requires?}]`), the
/// shared [DomicileService] bind channel supplies the data, and each
/// view id maps to a shared member-section renderer. Nothing here is
/// site-specific — the same bundle serves every node.
class DomicileApp {
  late ApiClient _apiClient;
  late AuthService _auth;
  late TemplateService _templates;

  String _siteName = 'TendrilMesh';
  bool _villageOn = false;
  bool _socialOn = false;

  /// View id → shared member-section renderer. Unknown ids declared
  /// by a site definition are skipped rather than crashing the shell.
  static const Map<String, SectionRenderer> _viewRenderers = {
    'overview': renderMemberHomeSection,
    'account': renderAccountProfileSection,
    'notifications': renderMemberNotificationsSection,
    'sessions': renderMemberSessionsSection,
    'messages': renderMemberMessagesSection,
    'appointments': renderMemberAppointmentsSection,
    'orders': renderMemberOrdersSection,
    'site': renderMemberSiteSection,
    'village': renderMemberVillageSection,
  };

  Future<void> init() async {
    final apiUrl = document
            .querySelector('meta[name="api-url"]')
            ?.getAttribute('content') ??
        '';
    _apiClient = ApiClient(baseUrl: apiUrl);
    _apiClient.initializeFromStorage();
    locator.register<ApiClient>(_apiClient);
    _auth = AuthService(_apiClient);
    _auth.initializeFromStorage();
    _templates = TemplateService();

    // Warm the chrome templates up front — renderFragmentCached is
    // synchronous, so the bind handler can render app links per update.
    await Future.wait([
      _templates.fetch('domicile_gate'),
      _templates.fetch('domicile_shell'),
      _templates.fetch('domicile_app_links'),
    ]);

    final host =
        (document.getElementById('app') as HTMLElement?) ?? document.body!;
    host.textContent = '';

    final token = window.localStorage.getItem('auth_token');
    Map<String, dynamic>? user;
    if (token != null && token.isNotEmpty) {
      try {
        user = await _auth.getCurrentUser();
      } catch (_) {
        final raw = window.localStorage.getItem('current_user');
        if (raw != null) {
          user = jsonDecode(raw) as Map<String, dynamic>;
        }
      }
    }

    await _loadSiteMeta();

    if (user == null) {
      await _renderGate(host);
    } else {
      await _renderShell(host, user);
    }
  }

  /// Site name for branding plus the `village`/`social` surface flags
  /// for nav gating. Non-fatal: member views still render without it.
  Future<void> _loadSiteMeta() async {
    try {
      final cfg = await _apiClient.getJson('/site-config');
      final site = cfg['site'] is Map
          ? (cfg['site'] as Map).cast<String, dynamic>()
          : const <String, dynamic>{};
      final name = site['name'] ?? cfg['name'] ?? cfg['title'];
      if (name is String && name.isNotEmpty) _siteName = name;
      bool flag(String key) {
        final v = cfg[key] ?? site[key];
        return v == true || v == 'true' || v == 1;
      }

      _villageOn = flag('village');
      _socialOn = flag('social');
    } catch (_) {}
  }

  void _renderTemplate(HTMLElement host, String html) {
    final tpl = document.createElement('template') as HTMLTemplateElement;
    tpl.innerHTML = html.toJS;
    host.append(tpl.content.cloneNode(true));
  }

  Future<void> _renderGate(HTMLElement host) async {
    final html = await _templates.renderFragment('domicile_gate', {
      'site_name': _siteName,
    });
    if (html == null) {
      host.textContent = 'Member space unavailable.';
      return;
    }
    _renderTemplate(host, html);
    (host.querySelector('[data-domicile-signin]') as HTMLElement?)
        ?.onClick
        .listen((_) => showPortalSignIn());
  }

  Future<void> _renderShell(
      HTMLElement host, Map<String, dynamic> user) async {
    final name = (user['name'] as String?) ?? 'Member';
    final svc = domicileService();

    final html = await _templates.renderFragment('domicile_shell', {
      'site_name': _siteName,
      'user_name': name,
      'village': _villageOn,
      'social': _socialOn,
    });
    if (html == null) {
      host.textContent = 'Member space unavailable.';
      return;
    }
    _renderTemplate(host, html);

    (host.querySelector('[data-domicile-signout]') as HTMLElement?)
        ?.onClick
        .listen((_) async {
          await _auth.logout();
          window.location.href = '/';
        });

    // App-switch row — the `apps` bind key carries per-role
    // availability; links re-render the fragment on each update.
    final appsOut =
        host.querySelector('[data-domicile-apps-out]') as HTMLElement?;
    svc.bind.registerMapHandler('apps', (p) {
      if (appsOut == null) return;
      final links = <Map<String, String>>[];
      void link(String key, String label) {
        final entry = p[key];
        if (entry is! Map) return;
        if (entry['available'] != true) return;
        final href = (entry['href'] ?? '').toString();
        if (href.isEmpty) return;
        links.add({'label': label, 'href': href});
      }

      link('dashboard', 'Dashboard');
      link('office', 'Office');
      link('site', 'Site');
      final frag = TemplateService.renderFragmentCached(
          'domicile_app_links', {
        'links': links,
        'show_empty': links.isEmpty,
      });
      if (frag != null) appsOut.innerHTML = frag.toJS;
    });

    // Views from the site definition — requires-gated, in declared
    // order. Each mounts its shared member-section renderer.
    final viewsHost =
        host.querySelector('[data-domicile-views]') as HTMLElement?;
    final views = await svc.views();
    final deps = DependencyService.instance;
    var mounted = 0;
    for (final view in views) {
      final id = (view['id'] ?? '').toString();
      final renderer = _viewRenderers[id];
      if (id.isEmpty || renderer == null || viewsHost == null) continue;

      final requires = view['requires'];
      if (requires is Map &&
          !(await deps.evaluate(requires.cast<String, dynamic>()))) {
        continue;
      }

      final section = Section(
        id: 'domicile-$id',
        type: SectionType.unknown,
        config: {'title': (view['label'] ?? id).toString()},
        content: const <String, dynamic>{},
      );
      try {
        viewsHost.append(renderer(section, null));
        mounted++;
      } catch (e) {
        TendrilMeshLogger.error('domicile view "$id" failed to render', e);
      }
    }
    if (mounted == 0 && viewsHost != null) {
      viewsHost.innerHTML =
          '<p style="opacity:0.7;">No member views are configured for this site yet.</p>'
              .toJS;
    }

    // Bind channel: scan mounted anchors, then poll. Sections
    // registered their map handlers during render; the hidden
    // anchors they appended are what put each key in the fetch set.
    svc.bind.glean(host);
    svc.startPolling();
  }
}
