library tendrilmesh_shared.presentation.opa.views;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../infrastructure/logger.dart';
import '../../opa/opa_view.dart';
import '../../opa/ui_kit.dart';

/// Site tab — the admin's control room for the public site, organized
/// into sub-tabs so each concern gets room to breathe:
///
/// - **Traffic** — analytics summary, top pages, referrers (days range).
/// - **Content** — site-definition pages and their sections: edit titles,
///   routes, auth, and section config/content JSON.
/// - **Theme** — design tokens (colors/typography/spacing/radius) with a
///   real form UI, site identity fields, and an advanced custom-CSS area.
/// - **Brand** — the site's public identity in one place: brand fields,
///   booking call-to-action, Village Market participation, and per-platform
///   social presence (each platform sets up in a modal).
/// - **System** — diagnostics checks, site config summary, request logs.
class OpaSiteView extends OpaView {
  String _sub = 'traffic';
  int _days = 30;

  /// Social platforms offered in the Brand tab — (id, label, icon).
  /// `thevillage` is the node's own village presence; the rest are
  /// external networks.
  static const List<(String, String, String)> _socialPlatforms = [
    ('thevillage', 'The Village', '🏡'),
    ('facebook', 'Facebook', '📘'),
    ('instagram', 'Instagram', '📸'),
    ('tiktok', 'TikTok', '🎵'),
    ('bluesky', 'Bluesky', '🦋'),
    ('x', 'X', '𝕏'),
    ('mastodon', 'Mastodon', '🐘'),
    ('substack', 'Substack', '📰'),
  ];

  Map<String, dynamic>? _analytics;
  Map<String, dynamic>? _analyticsPages;
  Map<String, dynamic>? _analyticsReferrers;
  List<dynamic> _pages = [];
  Map<String, dynamic>? _diagnostics;
  Map<String, dynamic>? _siteConfig;
  Map<String, dynamic> _tokens = {};
  List<dynamic> _logs = [];
  final Map<String, String?> _errors = {};
  final Set<String> _unavailable = {};
  final Set<String> _expandedPages = {};
  String _trafficError = '';
  String _contentMsg = '';
  String _themeMsg = '';
  String _brandMsg = '';
  bool _busy = false;

  /// Brand-tab working state — `site.brand` and `site.social` mirrors.
  /// _social holds the edited entries (platform id → field map); entries
  /// removed via the modal are absent and saved as null to clear them.
  Map<String, dynamic> _brand = {};
  Map<String, dynamic> _social = {};

  /// Whether this node actually hosts a village — gates the Village
  /// Market card and the `thevillage` social platform so prototype
  /// village surfaces only appear where the feature is live.
  bool _villageHosted = false;

  static const List<(String, String, String)> _subs = [
    ('traffic', 'Traffic', '📈'),
    ('content', 'Content', '📄'),
    ('theme', 'Theme', '🎨'),
    ('brand', 'Brand', '🎭'),
    ('system', 'System', '🛠️'),
  ];

  @override
  Future<void> load() async {
    _unavailable.clear();
    await Future.wait([
      _loadTraffic(),
      _fetch('/admin/pages', 'pages', (d) {
        final raw = d['pages'];
        _pages = raw is List ? raw : [];
      }),
      _fetch('/admin/diagnostics', 'diagnostics', (d) => _diagnostics = d),
      _fetch('/admin/site-config', 'siteConfig', (d) {
        _siteConfig = d;
        _hydrateBrand();
      }),
      _fetch('/dashboard/logs?limit=25', 'logs', (d) {
        final raw = d['logs'] ?? d['items'] ?? d['data'];
        _logs = raw is List ? raw : [];
      }),
      _loadTokens(),
      _loadVillageHosted(),
    ]);
  }

  /// Probe `GET /village/host` — 404s on servers without the village
  /// API, `hosted:false` on nodes that have one but aren't serving it.
  Future<void> _loadVillageHosted() async {
    try {
      final d = await api.getJson('/village/host');
      _villageHosted = d['hosted'] == true;
    } catch (_) {
      _villageHosted = false;
    }
  }

  Future<void> _loadTraffic() async {
    _trafficError = '';
    try {
      final results = await Future.wait([
        api.getJson('/admin/analytics/summary?days=$_days'),
        api.getJson('/admin/analytics/pages?days=$_days'),
        api.getJson('/admin/analytics/referrers?days=$_days'),
      ]);
      _analytics = results[0];
      _analyticsPages = results[1];
      _analyticsReferrers = results[2];
      _errors.remove('analytics');
    } catch (e) {
      _trafficError = '$e';
      TendrilMeshLogger.warn('Site traffic fetch failed: $e');
    }
  }

  Future<void> _loadTokens() async {
    try {
      final d = await api.getJson('/admin/design-tokens');
      final raw = d['design_tokens'];
      _tokens = raw is Map
          ? raw.map((k, v) => MapEntry(k.toString(),
              v is Map ? v.map((a, b) => MapEntry(a.toString(), '$b')) : <String, String>{}))
          : <String, dynamic>{};
      _errors.remove('tokens');
    } catch (e) {
      _errors['tokens'] = '$e';
      TendrilMeshLogger.debug('Design tokens unavailable: $e');
    }
  }

  Future<void> _fetch(String path, String key,
      void Function(Map<String, dynamic>) apply) async {
    try {
      final data = await api.getJson(path);
      apply(data);
      _errors.remove(key);
    } catch (e) {
      final msg = '$e';
      final m = RegExp(r'HTTP (\d{3}):\s*(.*)$', dotAll: true)
          .firstMatch(msg);
      final status = m != null ? int.tryParse(m.group(1)!) : null;
      var body = m != null ? m.group(2)! : msg;

      if (status == 404) {
        _unavailable.add(key);
        _errors.remove(key);
      } else {
        String detail = body;
        try {
          final decoded = jsonDecode(body);
          if (decoded is Map && decoded['message'] is String) {
            detail = decoded['message'] as String;
          }
        } catch (_) {}
        if (detail.length > 200) {
          detail = '${detail.substring(0, 200)}…';
        }
        _errors[key] =
            status != null ? 'HTTP $status — $detail' : detail;
      }
      TendrilMeshLogger.warn('Site view fetch $path failed: $e');
    }
  }

  /// Pull `site.brand` and `site.social` out of the loaded site config
  /// into the editable working maps.
  void _hydrateBrand() {
    final site = _siteConfig?['site'];
    if (site is! Map) return;
    final brand = site['brand'];
    _brand = brand is Map
        ? brand.map((k, v) => MapEntry(k.toString(), v))
        : <String, dynamic>{};
    final social = site['social'];
    _social = <String, dynamic>{};
    if (social is Map) {
      social.forEach((k, v) {
        if (v is Map) {
          _social[k.toString()] =
              v.map((a, b) => MapEntry(a.toString(), b));
        }
      });
    }
  }

  // ------------------------------------------------------------------
  // Mutations
  // ------------------------------------------------------------------

  Future<void> _apiCall(String method, String path,
      {Map<String, dynamic>? body, String? okMsg, void Function()? after}) async {
    if (_busy) return;
    _busy = true;
    _contentMsg = '';
    _themeMsg = '';
    rerender();
    try {
      switch (method) {
        case 'POST':
          await api.post(path, body: body ?? {});
        case 'PUT':
          await api.put(path, body: body ?? {});
        case 'DELETE':
          await api.delete(path);
      }
      after?.call();
      await load();
      if (okMsg != null) {
        if (_sub == 'theme') {
          _themeMsg = okMsg;
        } else {
          _contentMsg = okMsg;
        }
      }
    } catch (e) {
      _contentMsg = 'Failed: $e';
      TendrilMeshLogger.warn('Site admin $method $path failed: $e');
    } finally {
      _busy = false;
      rerender();
    }
  }

  // ------------------------------------------------------------------
  // Render
  // ------------------------------------------------------------------

  @override
  String render() {
    final buf = StringBuffer();
    buf.write(OpaWidgets.pageHeader('🌐 Site',
        subtitle: 'Traffic, content, theme and system',
        actions: OpaWidgets.button('↻ Refresh', action: 'refresh')));

    buf.write('<div class="opa-subtabs">');
    for (final (id, label, icon) in _subs) {
      buf.write('''<button type="button" class="opa-subtab ${_sub == id ? 'active' : ''}"
        data-site-sub="$id">$icon $label</button>''');
    }
    buf.write('</div>');

    switch (_sub) {
      case 'content':
        buf.write(_contentHtml());
      case 'theme':
        buf.write(_themeHtml());
      case 'system':
        buf.write(_systemHtml());
      case 'brand':
        buf.write(_brandHtml());
      default:
        buf.write(_trafficHtml());
    }
    return buf.toString();
  }

  // ── Traffic ──────────────────────────────────────────────────────

  String _trafficHtml() {
    final buf = StringBuffer();
    buf.write('<div class="opa-toolbar">');
    for (final d in [7, 30, 90]) {
      buf.write('''<button type="button" class="opa-chip-btn ${_days == d ? 'active' : ''}"
        data-site-days="$d">${d}d</button>''');
    }
    buf.write('</div>');

    if (_trafficError.isNotEmpty) {
      buf.write(OpaWidgets.card(
          '<p class="opa-error">${OpaDom.esc(_trafficError)}</p>'));
      return buf.toString();
    }
    final a = _analytics;
    if (a == null) {
      buf.write(OpaWidgets.card(OpaWidgets.emptyState('Loading…')));
      return buf.toString();
    }

    // Stat row
    final events = a['client_events'];
    var eventTotal = 0;
    if (events is Map) {
      for (final v in events.values) {
        if (v is num) eventTotal += v.toInt();
      }
    }
    buf.write('<div class="opa-stat-grid">');
    buf.write(OpaWidgets.statCard(
        'Page Views', '${a['pageviews'] ?? '—'}',
        subtitle: 'last $_days days', color: 'opa-stat-accent'));
    buf.write(OpaWidgets.statCard(
        'Unique Sessions', '${a['unique_sessions'] ?? '—'}',
        subtitle: 'last $_days days'));
    buf.write(OpaWidgets.statCard('Client Events', '$eventTotal',
        subtitle: 'beacon events'));
    buf.write('</div>');

    // Top pages
    final pages = _analyticsPages?['pages'];
    if (pages is List && pages.isNotEmpty) {
      buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Top Pages</h3>
      <div class="opa-bars">${_pageBars(pages)}</div>'''));
    }

    // Referrers
    final refs = _analyticsReferrers?['referrers'];
    if (refs is List && refs.isNotEmpty) {
      buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Referrers</h3>
      <div class="opa-bars">${_referrerBars(refs)}</div>'''));
    }
    return buf.toString();
  }

  String _pageBars(List<dynamic> pages) {
    final buf = StringBuffer();
    var maxV = 0;
    final rows = <(String, num)>[];
    for (final raw in pages.take(8)) {
      if (raw is! Map) continue;
      final slug = '${raw['page_slug'] ?? raw['path'] ?? '?'}';
      final views = raw['views'] is num
          ? raw['views'] as num
          : (raw['count'] is num ? raw['count'] as num : 0);
      rows.add((slug, views));
      if (views > maxV) maxV = views.toInt();
    }
    if (maxV == 0) maxV = 1;
    for (final (label, v) in rows) {
      final pct = (v / maxV * 100).clamp(0, 100).round();
      buf.write('''<div class="opa-bar-row">
        <span class="opa-bar-label">${OpaDom.esc(label)}</span>
        <span class="opa-bar-track"><span class="opa-bar-fill" style="width:$pct%"></span></span>
        <span class="opa-bar-value">${v.toInt()}</span>
      </div>''');
    }
    return buf.toString();
  }

  String _referrerBars(List<dynamic> refs) {
    final buf = StringBuffer();
    var maxV = 0;
    final rows = <(String, num)>[];
    for (final raw in refs.take(8)) {
      if (raw is! Map) continue;
      var label = '${raw['referrer'] ?? raw['source'] ?? '?'}';
      // Trim to host + path for readability.
      final m = RegExp(r'https?://([^/]+)(/[^\s?]*)?').firstMatch(label);
      if (m != null) label = '${m.group(1)}${m.group(2) ?? ''}';
      final count = raw['count'] is num
          ? raw['count'] as num
          : (raw['views'] is num ? raw['views'] as num : 0);
      rows.add((label, count));
      if (count > maxV) maxV = count.toInt();
    }
    if (maxV == 0) maxV = 1;
    for (final (label, v) in rows) {
      final pct = (v / maxV * 100).clamp(0, 100).round();
      buf.write('''<div class="opa-bar-row">
        <span class="opa-bar-label">${OpaDom.esc(label)}</span>
        <span class="opa-bar-track"><span class="opa-bar-fill" style="width:$pct%"></span></span>
        <span class="opa-bar-value">${v.toInt()}</span>
      </div>''');
    }
    return buf.toString();
  }

  // ── Content (pages & sections) ───────────────────────────────────

  String _contentHtml() {
    final buf = StringBuffer();
    if (_contentMsg.isNotEmpty) {
      buf.write('<p class="opa-success">${OpaDom.esc(_contentMsg)}</p>');
    }
    buf.write('''<div class="opa-toolbar">
      <button type="button" class="opa-btn opa-btn-primary opa-btn-sm"
              data-site-action="new-page">+ New page</button>
    </div>''');

    if (_pages.isEmpty) {
      buf.write(OpaWidgets.card(OpaWidgets.emptyState('No pages defined.')));
      return buf.toString();
    }

    for (final raw in _pages) {
      if (raw is! Map) continue;
      final page = raw.cast<String, dynamic>();
      final slug = '${page['slug'] ?? ''}';
      final title = '${page['title'] ?? slug}';
      final route = '${page['route'] ?? ''}';
      final auth = '${page['auth'] ?? 'public'}';
      final sections = page['sections'];
      final sectionCount = sections is List ? sections.length : 0;
      final expanded = _expandedPages.contains(slug);

      buf.write('''<div class="opa-card opa-page-block">
        <div class="opa-page-row">
          <button type="button" class="opa-page-toggle" data-site-toggle-page="$slug">
            <span class="opa-page-caret">${expanded ? '▾' : '▸'}</span>
            <strong>${OpaDom.esc(title)}</strong>
            <code>$route</code>
            <span class="opa-chip">$sectionCount sections</span>
            ${auth == 'public' ? '' : '<span class="opa-chip opa-chip-warn">$auth</span>'}
          </button>
          <span class="opa-page-actions">
            <button type="button" class="opa-icon-btn" title="Edit page"
              data-site-action="edit-page" data-page-slug="$slug">✎</button>
            <button type="button" class="opa-icon-btn" title="Delete page"
              data-site-action="del-page" data-page-slug="$slug">🗑</button>
          </span>
        </div>''');

      if (expanded && sections is List) {
        buf.write('<div class="opa-sections">');
        for (final s in sections) {
          if (s is! Map) continue;
          final sec = s.cast<String, dynamic>();
          final sid = '${sec['id'] ?? ''}';
          final stype = '${sec['type'] ?? 'section'}';
          final preview = _sectionPreview(sec);
          buf.write('''<div class="opa-section-row">
            <div class="opa-section-info">
              <code>${OpaDom.esc(sid)}</code>
              <span class="opa-chip">${OpaDom.esc(stype)}</span>
              ${preview.isEmpty ? '' : '<span class="opa-section-preview">${OpaDom.esc(preview)}</span>'}
            </div>
            <span class="opa-page-actions">
              <button type="button" class="opa-icon-btn" title="Edit section"
                data-site-action="edit-section" data-page-slug="$slug" data-section-id="$sid">✎</button>
              <button type="button" class="opa-icon-btn" title="Delete section"
                data-site-action="del-section" data-page-slug="$slug" data-section-id="$sid">🗑</button>
            </span>
          </div>''');
        }
        buf.write('''<button type="button" class="opa-btn opa-btn-ghost opa-btn-sm"
          data-site-action="new-section" data-page-slug="$slug">+ Add section</button>
        </div>''');
      }
      buf.write('</div>');
    }
    return buf.toString();
  }

  String _sectionPreview(Map<String, dynamic> sec) {
    final content = sec['content'];
    String text = '';
    if (content is Map) {
      for (final key in ['title', 'heading', 'text', 'body', 'html']) {
        final v = content[key];
        if (v is String && v.isNotEmpty) {
          text = v;
          break;
        }
      }
      if (text.isEmpty) {
        // First string value anywhere in content.
        for (final v in content.values) {
          if (v is String && v.trim().isNotEmpty) {
            text = v;
            break;
          }
        }
      }
    }
    text = text.replaceAll(RegExp(r'<[^>]+>'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    return text.length > 80 ? '${text.substring(0, 80)}…' : text;
  }

  // ── Theme ────────────────────────────────────────────────────────

  String _themeHtml() {
    final buf = StringBuffer();
    if (_themeMsg.isNotEmpty) {
      buf.write('<p class="opa-success">${OpaDom.esc(_themeMsg)}</p>');
    }

    // Site identity
    final site = _siteConfig?['site'];
    final siteMap = site is Map ? site.cast<String, dynamic>() : <String, dynamic>{};
    buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Site Identity</h3>
      <div class="opa-field"><label class="opa-field-label">Title</label>
        <input type="text" class="opa-input" name="site-title" value="${OpaDom.esc('${siteMap['title'] ?? ''}')}"></div>
      <div class="opa-field"><label class="opa-field-label">Description</label>
        <textarea class="opa-input opa-textarea" name="site-description" rows="2">${OpaDom.esc('${siteMap['description'] ?? ''}')}</textarea></div>
      <div class="opa-form-actions">
        <button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-site-action="save-identity">Save identity</button>
      </div>'''));

    // Design tokens
    final tok = StringBuffer('''
      <h3 class="opa-card-title">Design Tokens</h3>
      <p class="opa-hint">Colors, typography, spacing and corner radius used across the site's sections. Changes apply on the next page load.</p>
      ${_errors['tokens'] != null ? '<p class="opa-error">${OpaDom.esc(_errors['tokens']!)}</p>' : ''}
      <div class="opa-token-groups">''');

    const groupLabels = {
      'colors': 'Colors',
      'typography': 'Typography',
      'spacing': 'Spacing',
      'borderRadius': 'Corner radius',
    };
    for (final entry in groupLabels.entries) {
      final group = entry.key;
      final tokens = _tokens[group] is Map
          ? (_tokens[group] as Map).cast<String, String>()
          : <String, String>{};
      tok.write('<div class="opa-token-group"><h4>${entry.value}</h4>');
      final keys = tokens.keys.toList()..sort();
      for (final k in keys) {
        final v = tokens[k] ?? '';
        final isColor = group == 'colors' &&
            RegExp(r'^#[0-9a-fA-F]{3,8}$').hasMatch(v);
        tok.write('''<div class="opa-token-row">
          <span class="opa-token-key">${OpaDom.esc(k)}</span>
          ${isColor ? '<input type="color" class="opa-color-swatch" data-token-color="$group.$k" value="$v">' : ''}
          <input type="text" class="opa-input opa-token-value" name="tok-$group.$k" value="${OpaDom.esc(v)}">
          <button type="button" class="opa-icon-btn" title="Remove token"
            data-site-action="del-token" data-token-key="$group.$k">×</button>
        </div>''');
      }
      // Add-token row
      tok.write('''<div class="opa-token-row opa-token-add">
        <input type="text" class="opa-input" placeholder="new_key" name="newtok-key-$group">
        <input type="text" class="opa-input" placeholder="value" name="newtok-value-$group">
        <button type="button" class="opa-icon-btn" title="Add token"
          data-site-action="add-token" data-token-group="$group">+</button>
      </div>''');
      tok.write('</div>');
    }
    tok.write('''
      </div>
      <div class="opa-form-actions">
        <button type="button" class="opa-btn opa-btn-primary" data-site-action="save-tokens"
                ${_busy ? 'disabled' : ''}>Save theme</button>
      </div>''');
    buf.write(OpaWidgets.card(tok.toString()));

    // Custom CSS (advanced)
    final customCss = '${siteMap['customCss'] ?? ''}';
    buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Custom CSS <span class="opa-chip">advanced</span></h3>
      <p class="opa-hint">Raw CSS appended after the theme stylesheet. Use design tokens above for everyday changes.</p>
      <textarea class="opa-input opa-textarea opa-code" name="site-custom-css" rows="10">${OpaDom.esc(customCss)}</textarea>
      <div class="opa-form-actions">
        <button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-site-action="save-css">Save CSS</button>
      </div>'''));

    return buf.toString();
  }

  // ── System ───────────────────────────────────────────────────────

  String _systemHtml() {
    final buf = StringBuffer();

    if (!_unavailable.contains('diagnostics')) {
      buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Diagnostics</h3>
      ${_errors['diagnostics'] != null ? '<p class="opa-error">${OpaDom.esc(_errors['diagnostics']!)}</p>' : ''}
      ${_diagnostics == null ? OpaWidgets.emptyState('Running checks…') : _diagnosticsHtml()}
    '''));
    }

    if (!_unavailable.contains('siteConfig')) {
      buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Site Configuration</h3>
      ${_errors['siteConfig'] != null ? '<p class="opa-error">${OpaDom.esc(_errors['siteConfig']!)}</p>' : ''}
      ${_siteConfig == null ? OpaWidgets.emptyState('Unavailable.') : _siteConfigHtml()}
    '''));
    }

    if (!_unavailable.contains('logs')) {
      buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Recent Requests</h3>
      ${_errors['logs'] != null ? '<p class="opa-error">${OpaDom.esc(_errors['logs']!)}</p>' : ''}
      ${_logs.isEmpty ? OpaWidgets.emptyState('No logged requests.') : _logsHtml()}
    '''));
    }
    return buf.toString();
  }

  String _diagnosticsHtml() {
    final d = _diagnostics!;
    final checks = (d['checks'] as List?) ?? const [];
    final buf = StringBuffer('<div class="opa-diagnostics">');
    for (final raw in checks) {
      if (raw is! Map) continue;
      final c = raw.cast<String, dynamic>();
      final status = '${c['status'] ?? 'pass'}';
      buf.write('<div class="opa-diag-row opa-diag-$status">'
          '<span class="opa-diag-icon">${status == 'pass' ? '✓' : status == 'warn' ? '⚠' : '✗'}</span>'
          '<span class="opa-diag-name">${OpaDom.esc('${c['name']}')}</span>'
          '<span class="opa-diag-detail">${OpaDom.esc('${c['detail']}')}</span>'
          '</div>');
    }
    buf.write('</div>');
    return buf.toString();
  }

  String _siteConfigHtml() {
    final site = _siteConfig?['site'];
    if (site is! Map) return OpaWidgets.emptyState('No site block.');
    final buf = StringBuffer('<div class="opa-kv-grid">');
    for (final e in site.entries) {
      final v = e.value;
      if (v is Map || v is List) continue;
      buf.write('<div class="opa-kv"><span>${OpaDom.esc(e.key)}</span><strong>${OpaDom.esc('$v')}</strong></div>');
    }
    buf.write('</div>');
    return buf.toString();
  }

  String _logsHtml() {
    final buf = StringBuffer('<div class="opa-table-wrap"><table class="opa-table"><thead><tr>'
        '<th>Time</th><th>Method</th><th>Path</th><th>Status</th><th>IP</th>'
        '</tr></thead><tbody>');
    for (final raw in _logs.take(25)) {
      if (raw is! Map) continue;
      final l = raw.cast<String, dynamic>();
      buf.write('<tr>'
          '<td>${OpaDom.esc('${l['created_at'] ?? l['timestamp'] ?? ''}')}</td>'
          '<td>${OpaDom.esc('${l['method'] ?? ''}')}</td>'
          '<td class="opa-log-path">${OpaDom.esc('${l['path'] ?? ''}')}</td>'
          '<td>${OpaDom.esc('${l['status'] ?? l['status_code'] ?? ''}')}</td>'
          '<td>${OpaDom.esc('${l['ip'] ?? ''}')}</td>'
          '</tr>');
    }
    buf.write('</tbody></table></div>');
    return buf.toString();
  }

  // ------------------------------------------------------------------
  // Modals & actions
  // ------------------------------------------------------------------

  String _fieldValue(String name) {
    final el = root.querySelector('[name="$name"]');
    if (el is web.HTMLInputElement) return el.value.trim();
    if (el is web.HTMLTextAreaElement) return el.value.trim();
    return '';
  }

  Map<String, dynamic>? _findPage(String slug) {
    for (final raw in _pages) {
      if (raw is Map && '${raw['slug']}' == slug) {
        return raw.cast<String, dynamic>();
      }
    }
    return null;
  }

  Map<String, dynamic>? _findSection(String slug, String sectionId) {
    final page = _findPage(slug);
    final sections = page?['sections'];
    if (sections is! List) return null;
    for (final s in sections) {
      if (s is Map && '${s['id']}' == sectionId) {
        return s.cast<String, dynamic>();
      }
    }
    return null;
  }

  void _openPageModal({Map<String, dynamic>? page}) {
    final isNew = page == null;
    final slug = '${page?['slug'] ?? ''}';
    final title = '${page?['title'] ?? ''}';
    final route = '${page?['route'] ?? ''}';
    final auth = '${page?['auth'] ?? 'public'}';
    final slugField = isNew
        ? '''<div class="opa-field"><label class="opa-field-label">Slug</label>
          <input type="text" class="opa-input" name="pg-slug" placeholder="about"></div>'''
        : '';
    final authOptions = ['public', 'member', 'admin']
        .map((a) =>
            '<option value="$a" ${a == auth ? 'selected' : ''}>$a</option>')
        .join();
    final host = OpaModal.show(
      title: isNew ? 'New page' : 'Edit page — $slug',
      contentHtml: '''
        $slugField
        <div class="opa-field"><label class="opa-field-label">Title</label>
          <input type="text" class="opa-input" name="pg-title" value="${OpaDom.esc(title)}"></div>
        <div class="opa-field"><label class="opa-field-label">Route</label>
          <input type="text" class="opa-input" name="pg-route" value="${OpaDom.esc(route)}" placeholder="/about"></div>
        <div class="opa-field"><label class="opa-field-label">Access</label>
          <select class="opa-input" name="pg-auth">$authOptions</select></div>
        <div class="opa-form-actions">
          <button type="button" class="opa-btn opa-btn-primary" data-page-save>Save</button>
        </div>''',
      onReady: (h) {
        try {
          OpaModal.wire(h);
        } catch (_) {}
        h.addEventListener('click', ((web.Event e) {
          final t = e.target as web.Element?;
          if (t?.closest('[data-page-save]') == null) return;
          final body = <String, dynamic>{
            'title': _modalField(h, 'pg-title'),
            'route': _modalField(h, 'pg-route'),
            'auth': _modalField(h, 'pg-auth'),
          };
          if (isNew) {
            body['slug'] = _modalField(h, 'pg-slug');
            if ('${body['slug']}'.isEmpty) return;
          }
          OpaModal.close();
          final path = isNew ? '/admin/pages' : '/admin/pages/$slug';
          unawaited(_apiCall(isNew ? 'POST' : 'PUT', path,
              body: body, okMsg: 'Page saved.'));
        }).toJS);
      },
    );
    OpaModal.wire(host);
  }


  void _openSectionModal(String pageSlug, {Map<String, dynamic>? section}) {
    final isNew = section == null;
    final sid = '${section?['id'] ?? ''}';
    final config = section?['config'] is Map
        ? (section!['config'] as Map).cast<String, dynamic>()
        : <String, dynamic>{};
    final content = section?['content'] is Map
        ? (section!['content'] as Map).cast<String, dynamic>()
        : <String, dynamic>{};

    // Typed field specs — the modal renders labeled inputs instead of
    // raw JSON. Nested objects/arrays collapse into a per-field
    // "advanced JSON" editor so no structure is lost.
    final fields = <_SecField>[];
    var fi = 0;
    void collect(String prefix, Map<String, dynamic> map) {
      for (final e in map.entries) {
        fields.add(_SecField(fi++, prefix, e.key, e.value));
      }
    }

    collect('config', config);
    collect('content', content);

    final buf = StringBuffer('''
        ${isNew ? '''
        <div class="opa-field"><label class="opa-field-label">Section id</label>
          <input type="text" class="opa-input" name="sec-id" placeholder="intro-1"></div>
        <div class="opa-field"><label class="opa-field-label">Type</label>
          <input type="text" class="opa-input" name="sec-type" placeholder="body"></div>''' : ''}
        ${fields.isEmpty ? '<p class="opa-hint">This section has no editable settings yet — save it, then reopen to edit its fields.</p>' : ''}''');
    for (final f in fields) {
      buf.write(_secFieldHtml(f));
    }
    buf.write('''
        <div class="opa-form-actions">
          <button type="button" class="opa-btn opa-btn-primary" data-sec-save>Save</button>
        </div>''');

    final host = OpaModal.show(
      title: isNew
          ? 'New section — $pageSlug'
          : 'Edit section $sid — $pageSlug',
      contentHtml: buf.toString(),
      size: 'large',
      onReady: (h) {
        try {
          OpaModal.wire(h);
        } catch (_) {}
        h.addEventListener('click', ((web.Event e) {
          final t = e.target as web.Element?;
          if (t?.closest('[data-sec-save]') == null) return;

          final configOut = <String, dynamic>{};
          final contentOut = <String, dynamic>{};
          var valid = true;
          for (final f in fields) {
            final el = h.querySelector('[name="f${f.index}"]');
            final out = f.prefix == 'config' ? configOut : contentOut;
            switch (f.kind) {
              case _SecKind.boolValue:
                out[f.key] = el is web.HTMLInputElement &&
                    el.type == 'checkbox' &&
                    el.checked;
              case _SecKind.number:
                final raw = el is web.HTMLInputElement ? el.value.trim() : '';
                final n = num.tryParse(raw);
                out[f.key] = n ?? (raw.isEmpty ? null : raw);
              case _SecKind.json:
                final raw = el is web.HTMLTextAreaElement
                    ? el.value.trim()
                    : (el is web.HTMLInputElement ? el.value.trim() : '');
                if (raw.isEmpty) {
                  out[f.key] = f.original;
                } else {
                  try {
                    out[f.key] = jsonDecode(raw);
                  } catch (_) {
                    web.window.alert('"${f.label}" must be valid JSON.');
                    valid = false;
                  }
                }
              case _SecKind.nullableText:
                final raw = el is web.HTMLInputElement || el is web.HTMLTextAreaElement
                    ? _modalField(h, 'f${f.index}')
                    : '';
                out[f.key] = raw.isEmpty ? null : raw;
              default:
                out[f.key] = _modalField(h, 'f${f.index}');
            }
          }
          if (!valid) return;
          OpaModal.close();
          if (isNew) {
            unawaited(_apiCall('POST', '/admin/pages/$pageSlug/sections', body: {
              'id': _modalField(h, 'sec-id'),
              'type': _modalField(h, 'sec-type').isEmpty
                  ? 'body'
                  : _modalField(h, 'sec-type'),
              'config': configOut,
              'content': contentOut,
            }, okMsg: 'Section added.'));
          } else {
            unawaited(_apiCall(
                'PUT', '/admin/pages/$pageSlug/sections/$sid',
                body: {'config': configOut, 'content': contentOut},
                okMsg: 'Section saved.'));
          }
        }).toJS);
      },
    );
    OpaModal.wire(host);
  }

  String _secFieldHtml(_SecField f) {
    final label = f.label;
    switch (f.kind) {
      case _SecKind.boolValue:
        final checked = f.original == true ? ' checked' : '';
        return '''<div class="opa-field opa-field--inline">
          <input type="checkbox" name="f${f.index}" id="f${f.index}"$checked>
          <label class="opa-field-label" for="f${f.index}">${OpaDom.esc(label)}</label></div>''';
      case _SecKind.number:
        return '''<div class="opa-field"><label class="opa-field-label">${OpaDom.esc(label)}</label>
          <input type="text" class="opa-input" name="f${f.index}" inputmode="decimal"
            value="${OpaDom.esc('${f.original ?? ''}')}"></div>''';
      case _SecKind.json:
        final raw = const JsonEncoder.withIndent('  ').convert(f.original);
        return '''<div class="opa-field"><label class="opa-field-label">${OpaDom.esc(label)} <span class="opa-hint">(advanced JSON)</span></label>
          <details class="opa-advanced"><summary>Structured value</summary>
          <textarea class="opa-input opa-textarea opa-code" name="f${f.index}" rows="6">${OpaDom.esc(raw)}</textarea></details></div>''';
      case _SecKind.nullableText:
        return '''<div class="opa-field"><label class="opa-field-label">${OpaDom.esc(label)}</label>
          <input type="text" class="opa-input" name="f${f.index}" placeholder="(empty)"></div>''';
      case _SecKind.area:
        return '''<div class="opa-field"><label class="opa-field-label">${OpaDom.esc(label)}</label>
          <textarea class="opa-input opa-textarea" name="f${f.index}" rows="4">${OpaDom.esc('${f.original}')}
</textarea></div>''';
      default:
        final origStr = f.original is String ? f.original as String : '';
        return '''<div class="opa-field"><label class="opa-field-label">${OpaDom.esc(label)}</label>
          <input type="text" class="opa-input" name="f${f.index}" value="${OpaDom.esc(origStr)}"${origStr.length > 60 ? ' style="width:100%"' : ''}></div>''';
    }
  }

  String _modalField(web.Element host, String name) {
    final el = host.querySelector('[name="$name"]');
    if (el is web.HTMLInputElement) return el.value.trim();
    if (el is web.HTMLTextAreaElement) return el.value.trim();
    if (el is web.HTMLSelectElement) return el.value;
    return '';
  }

  // ── Save handlers ────────────────────────────────────────────────

  void _saveIdentity() {
    _apiCall('PUT', '/admin/site-config', body: {
      'config': {
        'site': {
          'title': _fieldValue('site-title'),
          'description': _fieldValue('site-description'),
        },
      },
    }, okMsg: 'Identity saved.');
  }

  void _saveTokens() {
    // Collect current token inputs into groups.
    final groups = <String, Map<String, String>>{
      for (final g in ['colors', 'typography', 'spacing', 'borderRadius'])
        g: <String, String>{},
    };
    // Existing values.
    for (final g in groups.keys) {
      final existing = _tokens[g];
      if (existing is Map) {
        existing.forEach((k, v) => groups[g]![k.toString()] = '$v');
      }
    }
    // Overlay edited inputs.
    final inputs = root.querySelectorAll('input[name^="tok-"]');
    for (var i = 0; i < inputs.length; i++) {
      final el = inputs.item(i);
      if (el is! web.HTMLInputElement) continue;
      final name = el.name; // tok-colors.primary
      final rest = name.substring(4);
      final dot = rest.indexOf('.');
      if (dot < 0) continue;
      final group = rest.substring(0, dot);
      final key = rest.substring(dot + 1);
      groups.putIfAbsent(group, () => <String, String>{})[key] = el.value.trim();
    }
    // Add-token rows.
    for (final g in groups.keys) {
      final keyEl = root.querySelector('[name="newtok-key-$g"]');
      final valEl = root.querySelector('[name="newtok-value-$g"]');
      if (keyEl is web.HTMLInputElement &&
          valEl is web.HTMLInputElement &&
          keyEl.value.trim().isNotEmpty &&
          valEl.value.trim().isNotEmpty) {
        groups[g]![keyEl.value.trim()] = valEl.value.trim();
      }
    }
    // Color swatches sync into text inputs on input events; ensure the
    // text input wins (it holds the authoritative string).
    unawaited(_apiCall('PUT', '/admin/design-tokens', body: {
      'design_tokens': groups,
    }, okMsg: 'Theme saved — reload the public site to see it.'));
  }

  void _saveCss() {
    _apiCall('PUT', '/admin/site-config', body: {
      'config': {
        'site': {'customCss': _fieldValue('site-custom-css')},
      },
    }, okMsg: 'CSS saved.');
  }

  // ------------------------------------------------------------------
  // Brand tab — identity, booking CTA, market, social presence
  // ------------------------------------------------------------------

  Map<String, dynamic> _brandSection(String key) {
    final v = _brand[key];
    return v is Map ? v.map((k, x) => MapEntry(k.toString(), x)) : <String, dynamic>{};
  }

  String _brandField(String name) {
    final el = root.querySelector('[name="$name"]');
    if (el is web.HTMLInputElement) return el.value.trim();
    if (el is web.HTMLTextAreaElement) return el.value.trim();
    return '';
  }

  bool _brandChecked(String name) {
    final el = root.querySelector('[name="$name"]');
    return el is web.HTMLInputElement && el.checked;
  }

  String _socialSummary(String plat) {
    final e = _social[plat];
    if (e == null) return 'Not set up';
    final name = e['name']?.toString() ?? '';
    final handle = e['handle']?.toString() ?? '';
    final url = e['url']?.toString() ?? '';
    final label = name.isNotEmpty
        ? name
        : handle.isNotEmpty
            ? handle
            : url;
    if (label.isEmpty) return 'Not set up';
    return e['enabled'] == false ? '$label (hidden)' : label;
  }

  String _brandHtml() {
    final buf = StringBuffer();

    // Brand identity
    buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Brand Identity</h3>
      <div class="opa-form">
        <div class="opa-form-row">
          <div class="opa-field"><label class="opa-field-label">Name</label>
            <input type="text" class="opa-input" name="brand-name"
                   value="${OpaDom.esc(_brand['name']?.toString() ?? '')}" placeholder="Shown across the site"></div>
          <div class="opa-field"><label class="opa-field-label">Tagline</label>
            <input type="text" class="opa-input" name="brand-tagline"
                   value="${OpaDom.esc(_brand['tagline']?.toString() ?? '')}"></div>
        </div>
        <div class="opa-field"><label class="opa-field-label">Logo URL</label>
          <input type="text" class="opa-input" name="brand-logo"
                 value="${OpaDom.esc(_brand['logo']?.toString() ?? '')}" placeholder="https://… or /media/…"></div>
      </div>'''));

    // Booking CTA
    final cta = _brandSection('booking_cta');
    buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Booking Call-to-Action</h3>
      <label class="opa-field opa-field--inline"><input type="checkbox" name="brand-cta-enabled"
        ${cta['enabled'] == false ? '' : 'checked'}> <span class="opa-field-label">Promote booking across the site</span></label>
      <div class="opa-form" style="margin-top:8px">
        <div class="opa-form-row">
          <div class="opa-field"><label class="opa-field-label">Button label</label>
            <input type="text" class="opa-input" name="brand-cta-label"
                   value="${OpaDom.esc(cta['label']?.toString() ?? 'Book now')}"></div>
          <div class="opa-field"><label class="opa-field-label">Link</label>
            <input type="text" class="opa-input" name="brand-cta-url"
                   value="${OpaDom.esc(cta['url']?.toString() ?? '/book')}"></div>
        </div>
      </div>'''));

    // Market — village prototype surface; only offered where the node
    // actually hosts a village.
    if (_villageHosted) {
      final market = _brandSection('market');
      buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Village Market</h3>
      <label class="opa-field opa-field--inline"><input type="checkbox" name="brand-market-enabled"
        ${market['enabled'] == true ? 'checked' : ''}> <span class="opa-field-label">Sell goods or services in the Village Market</span></label>
      <div class="opa-form" style="margin-top:8px">
        <div class="opa-form-row">
          <div class="opa-field"><label class="opa-field-label">Business name</label>
            <input type="text" class="opa-input" name="brand-market-business"
                   value="${OpaDom.esc(market['business']?.toString() ?? '')}" placeholder="Shown on market listings"></div>
          <div class="opa-field"><label class="opa-field-label">Category</label>
            <input type="text" class="opa-input" name="brand-market-category"
                   value="${OpaDom.esc(market['category']?.toString() ?? 'services')}"></div>
        </div>
      </div>
      <p class="opa-hint">When enabled, this business can list products and services in the village Market and have them federate across the mesh.</p>'''));
    }

    // Social presence
    final socialBuf = StringBuffer('''
      <h3 class="opa-card-title">Social Presence</h3>
      <p class="opa-hint">Each platform sets up in its own dialog — display name, handle, profile link, avatar, and whether it shows on the site.</p>''');
    for (final (plat, label, icon) in _socialPlatforms) {
      // The Village is the node's own village presence — a prototype
      // surface that only appears where a village is actually hosted.
      if (plat == 'thevillage' && !_villageHosted) continue;
      final configured = _social[plat] != null;
      socialBuf.write('''
      <div class="opa-social-row">
        <div class="opa-social-name"><span class="opa-social-icon">$icon</span> $label</div>
        <div class="opa-social-summary">${OpaDom.esc(_socialSummary(plat))}</div>
        <div><button type="button" class="opa-btn opa-btn-ghost" data-brand-platform="$plat">
          ${configured ? 'Edit' : 'Set up'}
        </button></div>
      </div>''');
    }
    buf.write(OpaWidgets.card(socialBuf.toString()));

    buf.write('''
      <div class="opa-form-actions">
        <button type="button" class="opa-btn opa-btn-primary" data-site-action="save-brand"
                ${_busy ? 'disabled' : ''}>${_busy ? 'Saving…' : 'Save brand'}</button>
        ${_brandMsg.isEmpty ? '' : '<span class="opa-success">${OpaDom.esc(_brandMsg)}</span>'}
      </div>''');
    return buf.toString();
  }

  /// Open the per-platform setup dialog. Edits land in [_social]; the
  /// Brand tab's Save persists everything at once.
  void _openPlatformModal(String plat) {
    final (_, label, icon) = _socialPlatforms.firstWhere(
        (p) => p.$1 == plat,
        orElse: () => (plat, plat, '🔗'));
    final e = _social[plat] ?? <String, dynamic>{};
    String v(String k) => OpaDom.esc('${e[k] ?? ''}');
    final enabled = e.isEmpty || e['enabled'] != false;

    OpaModal.show(
      title: '$icon $label',
      size: 'medium',
      contentHtml: '''
        <div class="opa-form">
          <label class="opa-field opa-field--inline"><input type="checkbox" id="bp-enabled" ${enabled ? 'checked' : ''}>
            <span class="opa-field-label">Show this platform on the site</span></label>
          <div class="opa-field"><label class="opa-field-label">Display name</label>
            <input type="text" class="opa-input" id="bp-name" value="${v('name')}" placeholder="e.g. Jane Doe"></div>
          <div class="opa-field"><label class="opa-field-label">Handle</label>
            <input type="text" class="opa-input" id="bp-handle" value="${v('handle')}" placeholder="@handle"></div>
          <div class="opa-field"><label class="opa-field-label">Profile URL</label>
            <input type="text" class="opa-input" id="bp-url" value="${v('url')}" placeholder="https://…"></div>
          <div class="opa-field"><label class="opa-field-label">Avatar URL</label>
            <input type="text" class="opa-input" id="bp-avatar" value="${v('avatar')}" placeholder="https://… (optional)"></div>
        </div>
        <div class="opa-form-actions">
          ${_social.containsKey(plat) ? '<button type="button" class="opa-btn opa-btn-danger" data-bp="remove">Remove</button>' : ''}
          <button type="button" class="opa-btn opa-btn-primary" data-bp="save">Save</button>
        </div>''',
      onReady: (host) {
        OpaModal.wire(host);
        String field(String id) {
          final el = host.querySelector('#$id');
          return el is web.HTMLInputElement ? el.value.trim() : '';
        }

        host.addEventListener('click', ((web.Event ev) {
          final t = ev.target as web.Element?;
          final btn = t?.closest('[data-bp]');
          if (btn == null) return;
          final action = btn.getAttribute('data-bp');
          if (action == 'save') {
            final on = host.querySelector('#bp-enabled');
            _social[plat] = {
              'enabled': on is web.HTMLInputElement ? on.checked : true,
              if (field('bp-name').isNotEmpty) 'name': field('bp-name'),
              if (field('bp-handle').isNotEmpty) 'handle': field('bp-handle'),
              if (field('bp-url').isNotEmpty) 'url': field('bp-url'),
              if (field('bp-avatar').isNotEmpty) 'avatar': field('bp-avatar'),
            };
            OpaModal.close();
            rerender();
          } else if (action == 'remove') {
            _social.remove(plat);
            OpaModal.close();
            rerender();
          }
        }).toJS);
      },
    );
  }

  /// Persist brand + social to `site.brand` / `site.social`. Platforms
  /// absent from [_social] are sent as null so previously saved entries
  /// are cleared; unknown stored platforms are left untouched.
  void _saveBrand() {
    _brandMsg = '';
    String? opt(String v) => v.isEmpty ? null : v;
    final ctaEnabled = _brandChecked('brand-cta-enabled');
    final marketEnabled = _brandChecked('brand-market-enabled');

    final socialPayload = <String, dynamic>{};
    for (final (plat, _, _) in _socialPlatforms) {
      // Hidden village surfaces keep their stored value so toggling
      // hosting off doesn't wipe prior configuration.
      if (plat == 'thevillage' && !_villageHosted) {
        if (_social.containsKey('thevillage')) {
          socialPayload['thevillage'] = _social['thevillage'];
        }
        continue;
      }
      socialPayload[plat] = _social[plat];
    }

    unawaited(_apiCall('PUT', '/admin/site-config', body: {
      'config': {
        'site': {
          'brand': {
            'name': opt(_brandField('brand-name')),
            'tagline': opt(_brandField('brand-tagline')),
            'logo': opt(_brandField('brand-logo')),
            'booking_cta': {
              'enabled': ctaEnabled,
              'label': opt(_brandField('brand-cta-label')) ?? 'Book now',
              'url': opt(_brandField('brand-cta-url')) ?? '/book',
            },
            // Preserve the stored market block when the village isn't
            // hosted — the card is hidden so there is nothing to edit.
            'market': _villageHosted
                ? {
                    'enabled': marketEnabled,
                    'business': opt(_brandField('brand-market-business')),
                    'category': opt(_brandField('brand-market-category')) ?? 'services',
                  }
                : _brandSection('market'),
          },
          'social': socialPayload,
        },
      },
    }, after: () {
      _brandMsg = 'Brand saved.';
    }));
  }

  @override
  void mount() {
    root.addEventListener('click', ((web.Event e) {
      final t = e.target as web.Element?;
      if (t == null) return;

      final subBtn = t.closest('[data-site-sub]');
      if (subBtn != null) {
        _sub = subBtn.getAttribute('data-site-sub') ?? 'traffic';
        rerender();
        return;
      }
      final daysBtn = t.closest('[data-site-days]');
      if (daysBtn != null) {
        _days = int.tryParse(daysBtn.getAttribute('data-site-days') ?? '30') ?? 30;
        unawaited(_loadTraffic().then((_) => rerender()));
        return;
      }
      final toggle = t.closest('[data-site-toggle-page]');
      if (toggle != null) {
        final slug = toggle.getAttribute('data-site-toggle-page') ?? '';
        _expandedPages.contains(slug)
            ? _expandedPages.remove(slug)
            : _expandedPages.add(slug);
        rerender();
        return;
      }
      if (t.closest('[data-action="refresh"]') != null) {
        e.preventDefault();
        load().then((_) => rerender());
        return;
      }

      final platformBtn = t.closest('[data-brand-platform]');
      if (platformBtn != null) {
        _openPlatformModal(platformBtn.getAttribute('data-brand-platform') ?? '');
        return;
      }

      final actionEl = t.closest('[data-site-action]');
      if (actionEl == null) return;
      final action = actionEl.getAttribute('data-site-action') ?? '';
      final pageSlug = actionEl.getAttribute('data-page-slug') ?? '';
      final sectionId = actionEl.getAttribute('data-section-id') ?? '';
      final tokenKey = actionEl.getAttribute('data-token-key') ?? '';

      switch (action) {
        case 'new-page':
          _openPageModal();
        case 'edit-page':
          final p = _findPage(pageSlug);
          if (p != null) _openPageModal(page: p);
        case 'del-page':
          if (web.window.confirm('Delete page "$pageSlug" and all its sections?')) {
            unawaited(_apiCall('DELETE', '/admin/pages/$pageSlug',
                okMsg: 'Page deleted.'));
          }
        case 'new-section':
          _openSectionModal(pageSlug);
        case 'edit-section':
          final s = _findSection(pageSlug, sectionId);
          if (s != null) _openSectionModal(pageSlug, section: s);
        case 'del-section':
          if (web.window.confirm('Delete section "$sectionId"?')) {
            unawaited(_apiCall(
                'DELETE', '/admin/pages/$pageSlug/sections/$sectionId',
                okMsg: 'Section deleted.'));
          }
        case 'save-identity':
          _saveIdentity();
        case 'save-tokens':
          _saveTokens();
        case 'save-css':
          _saveCss();
        case 'save-brand':
          _saveBrand();
        case 'add-token':
          // Re-render is unnecessary — the row already exists; just keep
          // focus. Tokens are collected on save.
          break;
        case 'del-token':
          final dot = tokenKey.indexOf('.');
          if (dot > 0) {
            final group = tokenKey.substring(0, dot);
            final key = tokenKey.substring(dot + 1);
            final existing = _tokens[group];
            if (existing is Map) {
              existing.remove(key);
              _tokens[group] = Map<String, String>.from(
                  existing.map((k, v) => MapEntry(k.toString(), '$v')));
            }
            unawaited(_apiCall('PUT', '/admin/design-tokens', body: {
              'design_tokens': _tokens,
            }, okMsg: 'Token removed.'));
          }
      }
    }).toJS);

    // Color swatch → keep the paired text input in sync so the saved
    // value is always the authoritative string.
    root.addEventListener('input', ((web.Event e) {
      final t = e.target as web.Element?;
      if (t is! web.HTMLInputElement) return;
      if (t.className.contains('opa-color-swatch')) {
        final key = t.getAttribute('data-token-color') ?? '';
        final text = root.querySelector('input[name="tok-$key"]');
        if (text is web.HTMLInputElement) text.value = t.value;
      }
    }).toJS);
  }
}

enum _SecKind { text, area, number, boolValue, json, nullableText }

/// One editable field in the section modal — index addresses the
/// `f{n}` input, prefix selects config vs content on save.
class _SecField {
  _SecField(this.index, this.prefix, this.key, this.original)
      : kind = _kindFor(original),
        label = _labelFor(key);

  final int index;
  final String prefix;
  final String key;
  final Object? original;
  final _SecKind kind;
  final String label;

  static _SecKind _kindFor(Object? v) {
    if (v == null) return _SecKind.nullableText;
    if (v is bool) return _SecKind.boolValue;
    if (v is num) return _SecKind.number;
    if (v is Map || v is List) return _SecKind.json;
    final s = v as String;
    if (s.length > 120 || s.contains('\n') || s.contains('<')) {
      return _SecKind.area;
    }
    return _SecKind.text;
  }

  static String _labelFor(String key) {
    final words = key
        .replaceAllMapped(RegExp(r'([a-z0-9])([A-Z])'), (m) => '${m[1]} ${m[2]}')
        .replaceAll(RegExp(r'[_\-]+'), ' ')
        .trim();
    if (words.isEmpty) return key;
    return words[0].toUpperCase() + words.substring(1);
  }
}
