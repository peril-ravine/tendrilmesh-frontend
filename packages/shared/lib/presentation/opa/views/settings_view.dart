library trellis_shared.presentation.opa.views;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../application/services/dependency_service.dart';
import '../../../infrastructure/logger.dart';
import '../../opa/opa_view.dart';
import '../../opa/ui_kit.dart';

/// Settings tab — node-level administration that doesn't belong to a
/// content area. Admin-only (enforced in `opaNavItems`).
///
/// Sub-tabs:
/// - **Village** — whether this node hosts the settlement simulation
///   (`GET/POST /api/village/host`), plus village vitals at a glance.
/// - **Social** — brand presence across external platforms, stored in
///   `site.social` of the site definition (`PUT /api/admin/site-config`).
class OpaSettingsView extends OpaView {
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

  String _sub = 'village';

  // Village state
  Map<String, dynamic>? _villageInfo;
  Map<String, dynamic>? _hostState;
  String _villageError = '';
  bool _villageUnavailable = false;
  bool _hosting = false;

  // Social state
  Map<String, dynamic> _social = {};
  String _socialError = '';
  String _socialSuccess = '';
  bool _savingSocial = false;

  // Digital commons state
  bool? _commonsEnabled;
  String _commonsError = '';
  bool _commonsBusy = false;

  @override
  Future<void> load() async {
    await Future.wait([_loadVillage(), _loadSocial(), _loadCommons()]);
  }

  Future<void> _loadVillage() async {
    _villageError = '';
    _villageUnavailable = false;
    try {
      final info = await api.getJson('/village/info');
      _villageInfo = info;
      try {
        _hostState = await api.getJson('/village/host');
      } catch (_) {
        _hostState = null;
      }
    } catch (e) {
      _villageUnavailable = true;
      _villageError = '$e';
      _villageInfo = null;
      _hostState = null;
      TrellisLogger.debug('Settings village load failed: $e');
    }
  }

  Future<void> _loadSocial() async {
    _socialError = '';
    _socialSuccess = '';
    try {
      final cfg = await api.getJson('/admin/site-config');
      final site = cfg['site'];
      final social = site is Map ? site['social'] : null;
      _social = social is Map
          ? social.map((k, v) => MapEntry(k.toString(), v))
          : <String, dynamic>{};
    } catch (e) {
      _socialError = 'Could not load site config: $e';
      TrellisLogger.warn('Settings social load failed: $e');
    }
  }

  bool get _isHosted => _hostState?['hosted'] == true;

  Future<void> _toggleHosting() async {
    if (_hosting) return;
    final target = !_isHosted;
    final ok = web.window.confirm(target
        ? 'Host the village on this node? This brings the settlement to life and makes you its mayor.'
        : 'Unhost the village? This dissolves all memberships and wipes settlement state.');
    if (!ok) return;
    _hosting = true;
    rerender();
    try {
      await api.post('/village/host', body: {'hosted': target});
      // Flip dependency-gated surfaces immediately — the Village tab
      // and village widgets hide/show off this state.
      DependencyService.instance.invalidate();
      await _loadVillage();
    } catch (e) {
      _villageError = 'Hosting change failed: $e';
      TrellisLogger.warn('Village host toggle failed: $e');
    } finally {
      _hosting = false;
      rerender();
    }
  }

  Future<void> _saveSocial() async {
    if (_savingSocial) return;
    // Collect every known platform plus any extras already stored.
    final social = <String, dynamic>{};
    final seen = <String>{};
    void collect(String plat) {
      seen.add(plat);
      final url = _fieldValue('soc-url-$plat');
      final handle = _fieldValue('soc-handle-$plat');
      if (url.isEmpty && handle.isEmpty) {
        // Explicit null clears a previously saved entry (mergeInto
        // replaces leaf values).
        if (_social.containsKey(plat)) social[plat] = null;
        return;
      }
      social[plat] = {
        if (handle.isNotEmpty) 'handle': handle,
        if (url.isNotEmpty) 'url': url,
      };
    }

    for (final (plat, _, _) in _socialPlatforms) {
      collect(plat);
    }
    // Preserve platforms not in the built-in list.
    for (final e in _social.entries) {
      if (!seen.contains(e.key) && e.value is Map) {
        final m = (e.value as Map).cast<String, dynamic>();
        final url = m['url']?.toString() ?? '';
        final handle = m['handle']?.toString() ?? '';
        if (url.isNotEmpty || handle.isNotEmpty) {
          social[e.key] = m;
        }
      }
    }

    _savingSocial = true;
    _socialError = '';
    _socialSuccess = '';
    rerender();
    try {
      await api.put('/admin/site-config', body: {
        'config': {
          'site': {'social': social},
        },
      });
      await _loadSocial();
      _socialSuccess = 'Saved.';
    } catch (e) {
      _socialError = 'Save failed: $e';
      TrellisLogger.warn('Social save failed: $e');
    } finally {
      _savingSocial = false;
      rerender();
    }
  }

  Future<void> _loadCommons() async {
    _commonsError = '';
    try {
      final data = await api.getJson('/digital-commons/enabled');
      _commonsEnabled = data['enabled'] == true;
    } catch (e) {
      _commonsEnabled = null;
      _commonsError = 'Could not load commons state: $e';
      TrellisLogger.warn('Commons state load failed: $e');
    }
  }

  Future<void> _toggleCommons() async {
    if (_commonsBusy || _commonsEnabled == null) return;
    final target = !_commonsEnabled!;
    final ok = web.window.confirm(target
        ? 'Enable the digital commons on this node? Commons widgets and tabs will appear.'
        : 'Disable the digital commons? Commons widgets and tabs will be hidden and the commons API will stop responding.');
    if (!ok) return;
    _commonsBusy = true;
    rerender();
    try {
      await api.post('/digital-commons/enabled', body: {'enabled': target});
      // Flip dependency-gated surfaces immediately — the widget watch
      // and OPA probes pick the new state up off the cache invalidation.
      DependencyService.instance.invalidate();
      await _loadCommons();
    } catch (e) {
      _commonsError = 'Update failed: $e';
      TrellisLogger.warn('Commons toggle failed: $e');
    } finally {
      _commonsBusy = false;
      rerender();
    }
  }

  String _fieldValue(String name) {
    final el = root.querySelector('[name="$name"]');
    if (el is web.HTMLInputElement) return el.value.trim();
    if (el is web.HTMLTextAreaElement) return el.value.trim();
    return '';
  }

  String? _socialField(String plat, String key) {
    final v = _social[plat];
    if (v is Map) return v[key]?.toString();
    // Tolerate a bare-string entry (just a URL).
    if (v is String && key == 'url') return v;
    return null;
  }

  @override
  String render() {
    final buf = StringBuffer();
    buf.write(OpaWidgets.pageHeader('⚙️ Settings',
        subtitle: 'Node administration',
        actions: OpaWidgets.button('↻ Refresh', action: 'refresh')));

    buf.write('<div class="opa-subtabs">');
    for (final (id, label, icon) in [
      ('village', 'Village', '🏡'),
      ('social', 'Social', '🔗'),
      ('commons', 'Commons', '🌐'),
    ]) {
      buf.write('''<button type="button" class="opa-subtab ${_sub == id ? 'active' : ''}"
        data-set-sub="$id">$icon $label</button>''');
    }
    buf.write('</div>');

    if (_sub == 'village') {
      buf.write(_villageHtml());
    } else if (_sub == 'commons') {
      buf.write(_commonsHtml());
    } else {
      buf.write(_socialHtml());
    }

    return buf.toString();
  }

  String _villageHtml() {
    if (_villageUnavailable) {
      return OpaWidgets.card('''
      <h3 class="opa-card-title">Village Hosting</h3>
      ${OpaWidgets.emptyState('This node does not have a village.')}
      ${_villageError.isEmpty ? '' : '<p class="opa-error">${OpaDom.esc(_villageError)}</p>'}''');
    }

    final info = _villageInfo;
    final village = info?['village'];
    final name = village is Map ? '${village['name'] ?? 'Village'}' : 'Village';
    final theme = info?['theme']?.toString() ?? '';
    final members = info?['member_count'];
    final population = info?['population'];
    final hosted = _isHosted;

    final buf = StringBuffer();
    buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Village Hosting</h3>
      <div class="opa-kv-grid">
        <div class="opa-kv"><span>Village</span><strong>${OpaDom.esc(name)}</strong></div>
        ${theme.isEmpty ? '' : '<div class="opa-kv"><span>Theme</span><strong>${OpaDom.esc(theme)}</strong></div>'}
        <div class="opa-kv"><span>Members</span><strong>${OpaDom.esc('$members')}</strong></div>
        <div class="opa-kv"><span>Population</span><strong>${OpaDom.esc('$population')}</strong></div>
        <div class="opa-kv"><span>Status</span><strong>${hosted ? '● Hosted' : '○ Dormant'}</strong></div>
      </div>
      <div class="opa-form-actions">
        <button type="button" class="opa-btn ${hosted ? 'opa-btn-danger' : 'opa-btn-primary'}"
                data-action="host-toggle" ${_hosting ? 'disabled' : ''}>
          ${_hosting ? 'Working…' : hosted ? 'Unhost village' : 'Host village'}
        </button>
        <button type="button" class="opa-btn opa-btn-ghost" data-action="navigate" data-target="village">
          Open Village tab →
        </button>
      </div>
      <p class="opa-hint">Hosting runs the settlement simulation on this node — members, economy, and the village map come alive. The hosting admin becomes mayor.</p>
      ${_villageError.isEmpty ? '' : '<p class="opa-error">${OpaDom.esc(_villageError)}</p>'}
    '''));
    return buf.toString();
  }

  String _commonsHtml() {
    final enabled = _commonsEnabled;
    final status = enabled == null
        ? 'Unknown'
        : enabled
            ? '● Participating'
            : '○ Not participating';
    final buf = StringBuffer();
    buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Digital Commons</h3>
      <div class="opa-kv-grid">
        <div class="opa-kv"><span>Status</span><strong>${OpaDom.esc(status)}</strong></div>
      </div>
      <div class="opa-form-actions">
        <button type="button" class="opa-btn ${enabled == true ? 'opa-btn-danger' : 'opa-btn-primary'}"
                data-action="commons-toggle" ${_commonsBusy || enabled == null ? 'disabled' : ''}>
          ${_commonsBusy ? 'Working…' : enabled == true ? 'Leave the commons' : 'Join the commons'}
        </button>
      </div>
      <p class="opa-hint">Participation shares this node's commons resources across the mesh. Leaving hides every commons widget and tab and stops the commons API on this node — stored resources are kept.</p>
      ${_commonsError.isEmpty ? '' : '<p class="opa-error">${OpaDom.esc(_commonsError)}</p>'}
    '''));
    return buf.toString();
  }

  String _socialHtml() {
    final inner = StringBuffer('''
      <h3 class="opa-card-title">Brand Presence</h3>
      <p class="opa-hint">Links to this site's profiles on social platforms. Saved profiles appear anywhere the site surfaces social links.</p>
      ${_socialError.isEmpty ? '' : '<p class="opa-error">${OpaDom.esc(_socialError)}</p>'}
      ${_socialSuccess.isEmpty ? '' : '<p class="opa-success">${OpaDom.esc(_socialSuccess)}</p>'}
      <div class="opa-social-grid">''');
    for (final (plat, label, icon) in _socialPlatforms) {
      inner.write('''
      <div class="opa-social-row" data-social-platform="$plat">
        <div class="opa-social-name"><span class="opa-social-icon">$icon</span> $label</div>
        <input type="text" class="opa-input" name="soc-handle-$plat"
               placeholder="@handle" value="${OpaDom.esc(_socialField(plat, 'handle') ?? '')}">
        <input type="text" class="opa-input" name="soc-url-$plat"
               placeholder="https://…" value="${OpaDom.esc(_socialField(plat, 'url') ?? '')}">
      </div>''');
    }
    inner.write('''
      </div>
      <div class="opa-form-actions">
        <button type="button" class="opa-btn opa-btn-primary" data-action="social-save"
                ${_savingSocial ? 'disabled' : ''}>
          ${_savingSocial ? 'Saving…' : 'Save profiles'}
        </button>
      </div>''');
    return OpaWidgets.card(inner.toString());
  }

  @override
  void mount() {
    root.addEventListener('click', ((web.Event e) {
      final t = e.target as web.Element?;
      if (t == null) return;
      final sub = t.closest('[data-set-sub]');
      if (sub != null) {
        _sub = sub.getAttribute('data-set-sub') ?? 'village';
        rerender();
        return;
      }
      if (t.closest('[data-action="refresh"]') != null) {
        e.preventDefault();
        load().then((_) => rerender());
        return;
      }
      if (t.closest('[data-action="host-toggle"]') != null) {
        e.preventDefault();
        unawaited(_toggleHosting());
        return;
      }
      if (t.closest('[data-action="commons-toggle"]') != null) {
        e.preventDefault();
        unawaited(_toggleCommons());
        return;
      }
      if (t.closest('[data-action="social-save"]') != null) {
        e.preventDefault();
        unawaited(_saveSocial());
      }
    }).toJS);
  }
}
