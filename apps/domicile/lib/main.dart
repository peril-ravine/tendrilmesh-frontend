library trellis_domicile;

import 'dart:convert';

import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import 'package:trellis_shared/presentation/sections/client_portal_common.dart';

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

/// Domicile — the member self-service area. Node administration lives in
/// Trellis-Control; this app is for the signed-in villager: account,
/// village standing, and social surfaces. Auth-gated: anonymous visitors
/// get the shared sign-in modal and return here afterwards.
class DomicileApp {
  late ApiClient _apiClient;
  late AuthService _auth;

  /// Site metadata from /site-config — drives branding and which
  /// cross-surface cards/nav links render (village/social are opt-in
  /// site flags; linking to them on nodes without the surface would
  /// 404 for the user).
  String _siteName = 'Trellis';
  bool _villageOn = false;
  bool _socialOn = false;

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
      _renderShell(host, user);
    }
  }

  /// Pull the merged site config once — name for branding, `village`/
  /// `social` flags for surface gating. Non-fatal: defaults keep the
  /// account/self-service parts working on any node.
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
      ..append(_el('h1', text: 'Domicile')
        ..style.cssText = 'font-size:1.6rem;margin-bottom:0.5rem;')
      ..append(_el('p',
          text: 'Your personal space on $_siteName. Sign in to continue.')
        ..style.cssText = 'opacity:0.7;margin-bottom:1.5rem;');
    final btn = _el('button', className: 'trellis-btn', text: 'Sign in');
    btn.onClick.listen((_) => showPortalSignIn());
    wrap.append(btn);
    host.append(wrap);
  }

  void _renderShell(HTMLElement host, Map<String, dynamic> user) {
    final name = (user['name'] as String?) ?? 'Villager';
    final email = (user['email'] as String?) ?? '';
    final role = (user['role'] as String?) ?? 'user';

    final wrap = _el('div', className: 'domicile-wrap')
      ..style.cssText =
          'max-width:960px;margin:0 auto;padding:2rem 1.5rem 4rem;font-family:system-ui,sans-serif;';

    // Header
    final head = _el('header')
      ..style.cssText =
          'display:flex;align-items:center;justify-content:space-between;gap:1rem;flex-wrap:wrap;margin-bottom:2rem;';
    final brand = _el('div');
    brand
      ..append(_el('strong', text: 'Domicile')
        ..style.cssText = 'font-size:1.25rem;')
      ..append(_el('span', text: ' $_siteName')
        ..style.cssText = 'opacity:0.6;font-size:0.9rem;');
    final nav = _el('nav')
      ..style.cssText =
          'display:flex;gap:1rem;font-size:0.9rem;flex-wrap:wrap;';
    final navLinks = <(String, String)>[
      ('Gateway', '/'),
      if (_villageOn) ('Map', '/map'),
      if (_villageOn) ('Village', '/village'),
      if (_villageOn) ('Journal', '/journal'),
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

    // Identity card
    final idCard = _card('Identity');
    idCard
      ..append(_row('Name', name))
      ..append(_row('Email', email))
      ..append(_row('Role', role));
    wrap.append(idCard);

    // Account card — working profile editor
    final acct = _card('Account');
    acct.append(_field('Display name', 'name', name));
    acct.append(_field('Email', 'email', email, type: 'email'));
    acct.append(_field('New password (optional)', 'password', '',
        type: 'password', hint: 'Leave blank to keep current password'));
    final saveBtn = _el('button',
        className: 'trellis-btn', text: 'Save changes')
      ..style.cssText = 'margin-top:0.75rem;';
    final acctStatus = _el('span')
      ..style.cssText =
          'margin-left:0.75rem;font-size:0.85rem;opacity:0.75;';
    saveBtn.onClick.listen((_) async {
      saveBtn.setAttribute('disabled', 'true');
      acctStatus.textContent = '';
      try {
        final inputs = acct.querySelectorAll('input[data-field]');
        String? nameV, emailV, passV;
        var hasName = false, hasEmail = false, hasPass = false;
        for (var i = 0; i < inputs.length; i++) {
          final input = inputs.item(i) as HTMLInputElement;
          final key = input.getAttribute('data-field')!;
          final value = input.value.trim();
          if (key == 'password') {
            if (value.isNotEmpty) {
              passV = value;
              hasPass = true;
            }
          } else if (value.isNotEmpty) {
            if (key == 'name') {
              nameV = value;
              hasName = true;
            } else {
              emailV = value;
              hasEmail = true;
            }
          }
        }
        if (!hasName && !hasEmail && !hasPass) {
          acctStatus.textContent = 'Nothing to update.';
          return;
        }
        final updated = await _auth.updateProfile(
          name: hasName ? nameV : null,
          email: hasEmail ? emailV : null,
          password: hasPass ? passV : null,
        );
        acctStatus.textContent =
            'Saved — welcome, ${(updated['name'] as String?) ?? name}.';
      } catch (e) {
        acctStatus.textContent = 'Save failed: $e';
      } finally {
        saveBtn.removeAttribute('disabled');
      }
    });
    acct..append(saveBtn)..append(acctStatus);
    wrap.append(acct);

    // Trellis site card — request + provisioning status for account
    // holders (the "check your node status" surface; administration
    // itself lives in Control's dashboard).
    final site = _card('My Trellis site');
    final siteBody = _el('div')
      ..textContent = 'Loading…'
      ..style.cssText = 'font-size:0.9rem;opacity:0.75;';
    site.append(siteBody);
    wrap.append(site);
    _loadSiteStatus(siteBody);

    // Village card — only on village-hosting nodes.
    if (_villageOn) {
      final village = _card('Village');
      village.append(_row('Standing',
          'Villages, neighbors, and the market live on the public site.'));
      final vLink = _el('a', text: 'Open village →') as HTMLAnchorElement
        ..href = '/village'
        ..style.cssText = 'font-size:0.9rem;';
      village.append(vLink);
      wrap.append(village);
    }

    // Social card — only on social-enabled nodes.
    if (_socialOn) {
      final social = _card('Social');
      social..append(_row('Feed & circles',
          'Posts, communities, and direct messages.'));
      final sLink = _el('a', text: 'Open social →') as HTMLAnchorElement
        ..href = '/social'
        ..style.cssText = 'font-size:0.9rem;';
      social.append(sLink);
      wrap.append(social);
    }

    // Session card
    final session = _card('Session');
    final outBtn = _el('button', className: 'trellis-btn', text: 'Sign out');
    outBtn.onClick.listen((_) async {
      await _auth.logout();
      window.location.href = '/';
    });
    session.append(outBtn);
    wrap.append(session);

    host.append(wrap);
  }

  Future<void> _loadSiteStatus(HTMLElement host) async {
    try {
      final data = await _apiClient.getJson('/me/site-status');
      final requests = (data['requests'] as List?) ?? const [];
      final websites = (data['websites'] as List?) ?? const [];

      host.textContent = '';
      if (requests.isEmpty && websites.isEmpty) {
        host
          ..append(document.createTextNode(
              'No site requests yet — '))
          ..append(_el('a', text: 'build one →') as HTMLAnchorElement
            ..href = '/build'
            ..style.cssText = 'color:inherit;');
        return;
      }

      for (final w in websites) {
        final m = w as Map<String, dynamic>;
        host.append(_row('Website',
            '${m['title'] ?? m['domain']} — ${m['status']} (${m['domain']})'));
      }
      for (final r in requests) {
        final m = r as Map<String, dynamic>;
        final site = m['website'] as Map<String, dynamic>?;
        final label = site != null
            ? '${m['business_name']} — provisioned at ${site['domain']}'
            : '${m['business_name']} — ${m['status']}';
        host.append(_row('Request', label));
      }
    } catch (_) {
      host.textContent = 'Site status is unavailable right now.';
    }
  }

  HTMLElement _card(String title) {
    final card = _el('section')
      ..style.cssText =
          'border:1px solid rgba(128,128,128,0.25);border-radius:12px;padding:1.25rem 1.5rem;margin-bottom:1.25rem;background:rgba(128,128,128,0.04);';
    card.append(_el('h2', text: title)
      ..style.cssText =
          'font-size:1rem;margin:0 0 0.75rem;text-transform:uppercase;letter-spacing:0.06em;opacity:0.75;');
    return card;
  }

  HTMLElement _row(String label, String value) {
    final row = _el('div')
      ..style.cssText =
          'display:flex;gap:0.75rem;padding:0.3rem 0;font-size:0.95rem;';
    row
      ..append(_el('span', text: label)
        ..style.cssText = 'min-width:110px;opacity:0.6;')
      ..append(_el('span', text: value));
    return row;
  }

  HTMLElement _field(String label, String key, String initial,
      {String type = 'text', String hint = ''}) {
    final group = _el('label')
      ..style.cssText = 'display:block;margin-bottom:0.75rem;font-size:0.9rem;';
    group.append(document.createTextNode('$label '));
    final input = document.createElement('input') as HTMLInputElement
      ..type = type
      ..value = initial
      ..setAttribute('data-field', key)
      ..style.cssText =
          'display:block;width:100%;max-width:380px;margin-top:0.25rem;padding:0.5rem 0.65rem;border-radius:8px;border:1px solid rgba(128,128,128,0.35);background:transparent;color:inherit;font:inherit;box-sizing:border-box;';
    group.append(input);
    if (hint.isNotEmpty) {
      group.append(_el('span', text: hint)
        ..style.cssText =
            'display:block;font-size:0.78rem;opacity:0.55;margin-top:0.2rem;');
    }
    return group;
  }
}
