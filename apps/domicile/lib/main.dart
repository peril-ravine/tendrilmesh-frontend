library trellis_domicile;

import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import 'package:trellis_shared/presentation/sections.dart';

void main() {
  final appLogger = AppLogger()
    ..setLevel(TrellisLogger.INFO)
    ..addTransport(WebLogTransport());
  locator.register<AppLogger>(appLogger);
  TrellisLogger.attach(appLogger);
  DomicileApp().init().catchError((error, stackTrace) {
    TrellisLogger.error('Failed to initialize Domicile', error, stackTrace);
  });
}

/// Domicile — the member self-service shell (Workstream P.4).
///
/// Thin by design: the site definition's `domicile` block declares
/// which member views exist (`views: [{id, label?, requires?}]`), the
/// shared [DomicileService] bind channel supplies the data, and each
/// view id maps to a shared member-section renderer. Nothing here is
/// site-specific — the same bundle serves every node.
class DomicileApp {
  late ApiClient _apiClient;
  late AuthService _auth;

  String _siteName = 'Trellis';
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
      _renderGate(host);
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

  HTMLElement _el(String tag, {String? className, String? text}) {
    final el = document.createElement(tag) as HTMLElement;
    if (className != null) el.className = className;
    if (text != null) el.textContent = text;
    return el;
  }

  void _renderGate(HTMLElement host) {
    final wrap = _el('div')
      ..style.cssText =
          'max-width:520px;margin:12vh auto;padding:0 1.5rem;text-align:center;font-family:system-ui,sans-serif;';
    wrap
      ..append(_el('h1', text: _siteName)
        ..style.cssText = 'font-size:1.6rem;margin-bottom:0.5rem;')
      ..append(_el('p',
          text: 'Member space — sign in to manage your account, '
              'notifications, and bookings.')
        ..style.cssText = 'opacity:0.7;margin-bottom:1.5rem;');
    final btn = _el('button', className: 'trellis-btn', text: 'Sign in');
    btn.onClick.listen((_) => showPortalSignIn());
    wrap.append(btn);
    host.append(wrap);
  }

  Future<void> _renderShell(
      HTMLElement host, Map<String, dynamic> user) async {
    final name = (user['name'] as String?) ?? 'Member';
    final svc = domicileService();

    final wrap = _el('div', className: 'domicile-wrap')
      ..style.cssText =
          'max-width:960px;margin:0 auto;padding:2rem 1.5rem 4rem;font-family:system-ui,sans-serif;';

    // Header — site brand + gated surface nav.
    final head = _el('header')
      ..style.cssText =
          'display:flex;align-items:center;justify-content:space-between;gap:1rem;flex-wrap:wrap;margin-bottom:1.5rem;';
    final brand = _el('div');
    brand
      ..append(_el('strong', text: 'Member space')
        ..style.cssText = 'font-size:1.25rem;')
      ..append(_el('span', text: ' $_siteName')
        ..style.cssText = 'opacity:0.6;font-size:0.9rem;');
    final nav = _el('nav')
      ..style.cssText =
          'display:flex;gap:1rem;font-size:0.9rem;flex-wrap:wrap;';
    final navLinks = <(String, String)>[
      ('Home', '/'),
      if (_villageOn) ('Village', '/village'),
      if (_socialOn) ('Social', '/social'),
    ];
    for (final entry in navLinks) {
      final a = _el('a', text: entry.$1) as HTMLAnchorElement
        ..href = entry.$2
        ..style.cssText = 'color:inherit;text-decoration:none;opacity:0.85;';
      nav.append(a);
    }
    head..append(brand)..append(nav);
    wrap.append(head);

    // Greeting + app-switch row (dashboard/office/site from the `apps`
    // bind key — the server decides availability per role).
    final greet = _el('p')
      ..style.cssText = 'font-size:0.95rem;opacity:0.8;margin:0 0 0.5rem;'
      ..textContent = 'Signed in as $name.';
    wrap.append(greet);

    final appRow = _el('div')
      ..className = 'domicile-apps'
      ..style.cssText =
          'display:flex;gap:1.25rem;font-size:0.9rem;margin-bottom:2rem;flex-wrap:wrap;';
    final appHost = _el('span');
    appHost.setAttribute('data-bind', 'apps');
    appHost.hidden = true.toJS;
    appRow.append(appHost);
    final appLinks = <HTMLAnchorElement>[];
    final emptyNote = _el('span', text: 'No workspaces available.')
      ..style.cssText = 'opacity:0.6;';
    svc.bind.registerMapHandler('apps', (p) {
      for (final a in appLinks) {
        a.remove();
      }
      appLinks.clear();
      emptyNote.remove();
      void link(String key, String label) {
        final entry = p[key];
        if (entry is! Map) return;
        if (entry['available'] != true) return;
        final href = (entry['href'] ?? '').toString();
        if (href.isEmpty) return;
        final a = document.createElement('a') as HTMLAnchorElement
          ..className = 'domicile-app-link'
          ..href = href
          ..textContent = label
          ..style.cssText =
              'color:inherit;text-decoration:none;border-bottom:1px solid rgba(128,128,128,0.4);padding-bottom:1px;';
        appLinks.add(a);
        appRow.append(a);
      }

      link('dashboard', 'Dashboard');
      link('office', 'Office');
      link('site', 'Site');
      if (appLinks.isEmpty) appRow.append(emptyNote);
    });
    wrap.append(appRow);

    // Views from the site definition — requires-gated, in declared
    // order. Each mounts its shared member-section renderer.
    final views = await svc.views();
    final deps = DependencyService.instance;
    var mounted = 0;
    for (final view in views) {
      final id = (view['id'] ?? '').toString();
      final renderer = _viewRenderers[id];
      if (id.isEmpty || renderer == null) continue;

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
        wrap.append(renderer(section, null));
        mounted++;
      } catch (e) {
        TrellisLogger.error('domicile view "$id" failed to render', e);
      }
    }
    if (mounted == 0) {
      wrap.append(_el('p',
          text: 'No member views are configured for this site yet.')
        ..style.cssText = 'opacity:0.7;');
    }

    // Sign out
    final foot = _el('div')
      ..style.cssText = 'margin-top:2.5rem;text-align:center;';
    final outBtn = _el('button', className: 'trellis-btn', text: 'Sign out');
    outBtn.onClick.listen((_) async {
      await _auth.logout();
      window.location.href = '/';
    });
    foot.append(outBtn);
    wrap.append(foot);

    host.append(wrap);

    // Bind channel: scan mounted anchors, then poll. Sections
    // registered their map handlers during render; the hidden
    // anchors they appended are what put each key in the fetch set.
    svc.bind.glean(host);
    svc.startPolling();
  }
}
