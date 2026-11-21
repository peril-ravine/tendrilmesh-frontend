library trellis_shared.presentation.opa.village_view;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../infrastructure/api_client.dart';
import '../../../infrastructure/logger.dart';
import '../ui_kit.dart';
import '../opa_view.dart';

/// OPA "Village" view — the node's home village at a glance, backed by
/// `/api/village/*`: vitals/economy, members, pending petitions and
/// vouches (actionable), community feed (events/posts/news), market,
/// guilds, resources, personal satchel, live presence, and the atlas.
class OpaVillageView extends OpaView {
  Map<String, dynamic>? _info;
  Map<String, dynamic>? _overview;
  Map<String, dynamic>? _members;
  Map<String, dynamic>? _vitals;
  Map<String, dynamic>? _presence;
  Map<String, dynamic>? _petitions;
  Map<String, dynamic>? _vouches;
  Map<String, dynamic>? _events;
  Map<String, dynamic>? _posts;
  Map<String, dynamic>? _news;
  Map<String, dynamic>? _market;
  Map<String, dynamic>? _guilds;
  Map<String, dynamic>? _resources;
  Map<String, dynamic>? _satchel;
  String? _error;

  static Future<Map<String, dynamic>?> _get(
      ApiClient api, String path) async {
    try {
      return (await api.getJson(path)).cast<String, dynamic>();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> load() async {
    final results = await Future.wait([
      _get(api, '/village/info'),
      _get(api, '/village/overview'),
      _get(api, '/village/members'),
      _get(api, '/village/vitals'),
      _get(api, '/village/presence'),
      _get(api, '/village/petitions'),
      _get(api, '/village/vouches?status=pending'),
      _get(api, '/village/events'),
      _get(api, '/village/posts'),
      _get(api, '/village/news'),
      _get(api, '/village/market'),
      _get(api, '/village/guilds'),
      _get(api, '/village/resources'),
      _get(api, '/village/satchel'),
    ]);
    _info = results[0];
    _overview = results[1];
    _members = results[2];
    _vitals = results[3];
    _presence = results[4];
    _petitions = results[5];
    _vouches = results[6];
    _events = results[7];
    _posts = results[8];
    _news = results[9];
    _market = results[10];
    _guilds = results[11];
    _resources = results[12];
    _satchel = results[13];
    if (_info == null) {
      _error = 'Village API unavailable.';
    }
  }

  // ------------------------------------------------------------------
  // Small render helpers
  // ------------------------------------------------------------------

  static String _esc(dynamic v) => OpaDom.esc('$v');

  static String _card(String title, String inner, {String className = ''}) {
    if (inner.isEmpty) return '';
    return '<div class="opa-card opa-village-card $className">'
        '<h3 class="opa-section-title">${_esc(title)}</h3>$inner</div>';
  }

  static List<Map<String, dynamic>> _list(Map<String, dynamic>? data,
      [String key = 'items']) {
    final raw = data?[key] ?? data?['data'];
    if (raw is! List) return const [];
    return raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
  }

  static String _v(dynamic m, List<String> keys) {
    for (final k in keys) {
      final v = m[k];
      if (v != null && '$v'.isNotEmpty) return '$v';
    }
    return '';
  }

  static String _gauge(String label, dynamic value) {
    final v = (value is num) ? value.toDouble() : double.tryParse('$value') ?? 0;
    final pct = v.clamp(0, 100).round();
    final color = pct >= 60
        ? 'var(--accent, #39ff14)'
        : pct >= 30
            ? '#eab308'
            : '#ef4444';
    return '<div class="opa-vital"><span class="opa-vital-label">$_esc(label)</span>'
        '<span class="opa-vital-bar"><span class="opa-vital-fill" '
        'style="width:$pct%;background:$color"></span></span>'
        '<span class="opa-vital-num">$pct%</span></div>';
  }

  static String _stat(String label, dynamic value) {
    if (value == null || '$value'.isEmpty || '$value' == '0') return '';
    return '<span class="opa-chip">$_esc(label): $_esc(value)</span>';
  }

  // ------------------------------------------------------------------
  // Panels
  // ------------------------------------------------------------------

  String _vitalsPanel() {
    final raw = _vitals ?? _info?['vitals'];
    if (raw is! Map) return '';
    final vit2 = raw.cast<String, dynamic>();
    final buf = StringBuffer('<div class="opa-vitals">');
    for (final k in ['food', 'water', 'shelter', 'morale']) {
      buf.write(_gauge(k, vit2[k]));
    }
    buf.write('</div>');
    final mats = <String>[
      _stat('lumber', vit2['lumber']),
      _stat('stone', vit2['stone']),
      _stat('ore', vit2['ore']),
      _stat('fiber', vit2['fiber']),
      _stat('grain', vit2['grain']),
    ].where((s) => s.isNotEmpty).join(' ');
    if (mats.isNotEmpty) {
      buf.write('<div class="opa-chips">$mats</div>');
    }
    final extra = <String>[
      _stat('workers', vit2['workers']),
      _stat('productivity', vit2['productivity']),
      _stat('autopilot', vit2['autopilotAction']),
    ].where((s) => s.isNotEmpty).join(' ');
    if (extra.isNotEmpty) buf.write('<div class="opa-chips">$extra</div>');
    return buf.toString();
  }

  String _attentionPanel() {
    final buf = StringBuffer();
    final petitions = _list(_petitions, 'petitions');
    if (petitions.isNotEmpty) {
      buf.write('<h4 class="opa-subhead">Join petitions (${petitions.length})</h4><ul class="opa-vlist">');
      for (final p in petitions) {
        final id = p['id'];
        final who = _v(p, ['user_name', 'name', 'user']);
        final msg = _v(p, ['message', 'reason', 'pitch']);
        buf.write('<li class="opa-attention-row">'
            '<span><strong>${_esc(who)}</strong>'
            '${msg.isEmpty ? '' : ' — ${_esc(msg)}'}</span>'
            '<span class="opa-row-actions">'
            '<button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-action="village-petition" data-id="${_esc(id)}" data-decision="approve">Approve</button>'
            '<button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="village-petition" data-id="${_esc(id)}" data-decision="deny">Deny</button>'
            '</span></li>');
      }
      buf.write('</ul>');
    }
    final vouches = _list(_vouches, 'vouches');
    if (vouches.isNotEmpty) {
      buf.write('<h4 class="opa-subhead">Pending vouches (${vouches.length})</h4><ul class="opa-vlist">');
      for (final v in vouches) {
        final id = v['id'];
        final who = _v(v, ['vouched_name', 'name', 'vouched']);
        final by = _v(v, ['voucher_name', 'voucher']);
        final amt = _v(v, ['amount']);
        buf.write('<li class="opa-attention-row">'
            '<span><strong>${_esc(who)}</strong> vouched by ${_esc(by)}'
            '${amt.isEmpty ? '' : ' (${_esc(amt)})'}</span>'
            '<span class="opa-row-actions">'
            '<button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-action="village-vouch" data-id="${_esc(id)}" data-status="fulfilled">Fulfilled</button>'
            '<button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="village-vouch" data-id="${_esc(id)}" data-status="failed">Failed</button>'
            '<button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="village-vouch" data-id="${_esc(id)}" data-status="breached">Breached</button>'
            '</span></li>');
      }
      buf.write('</ul>');
    }
    return buf.isEmpty ? '' : buf.toString();
  }

  String _membersPanel() {
    final members = _list(_members, 'members');
    if (members.isEmpty) return '';
    final buf = StringBuffer('<ul class="opa-vlist">');
    for (final m in members.take(12)) {
      final name = _v(m, ['name', 'user_name', 'username']);
      final role = _v(m, ['role']);
      final rep = _v(m, ['reputation']);
      buf.write('<li><strong>${_esc(name)}</strong>'
          ' <span class="opa-chip">${_esc(role)}</span>'
          '${rep.isEmpty ? '' : ' <span class="opa-muted">rep $_esc(rep)</span>'}</li>');
    }
    if (members.length > 12) {
      buf.write('<li class="opa-muted">…and ${members.length - 12} more</li>');
    }
    buf.write('</ul>');
    return buf.toString();
  }

  String _communityPanel() {
    final buf = StringBuffer();
    final events = _list(_events, 'events');
    if (events.isNotEmpty) {
      buf.write('<h4 class="opa-subhead">Upcoming events</h4><ul class="opa-vlist">');
      for (final e in events.take(5)) {
        final when = _v(e, ['starts_at', 'start_date', 'date']);
        final title = _v(e, ['title', 'name']);
        final where = _v(e, ['venue', 'location']);
        buf.write('<li><strong>${_esc(title)}</strong>'
            '${when.isEmpty ? '' : ' — ${_esc(_shortDate(when))}'}'
            '${where.isEmpty ? '' : ' @ ${_esc(where)}'}</li>');
      }
      buf.write('</ul>');
    }
    final posts = _list(_posts, 'posts');
    if (posts.isNotEmpty) {
      buf.write('<h4 class="opa-subhead">Recent posts</h4><ul class="opa-vlist">');
      for (final p in posts.take(5)) {
        final title = _v(p, ['title', 'subject']);
        final by = _v(p, ['author_name', 'author']);
        buf.write('<li><strong>${_esc(title)}</strong>'
            '${by.isEmpty ? '' : ' — ${_esc(by)}'}</li>');
      }
      buf.write('</ul>');
    }
    final news = _list(_news, 'news');
    if (news.isNotEmpty) {
      buf.write('<h4 class="opa-subhead">Village news</h4><ul class="opa-vlist">');
      for (final n in news.take(6)) {
        final text = _v(n, ['text', 'message', 'body']);
        final kind = _v(n, ['kind', 'type']);
        buf.write('<li>${kind.isEmpty ? '' : '<span class="opa-chip">${_esc(kind)}</span> '}'
            '${_esc(text)}</li>');
      }
      buf.write('</ul>');
    }
    return buf.isEmpty ? '' : buf.toString();
  }

  static String _shortDate(String raw) {
    final d = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
    if (d == null) return raw;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${months[d.month - 1]} ${d.day}, $hh:$mm';
  }

  String _economyPanel() {
    final buf = StringBuffer();
    final listings = _list(_market, 'listings');
    if (listings.isNotEmpty) {
      buf.write('<h4 class="opa-subhead">Market (${listings.length})</h4><ul class="opa-vlist">');
      for (final l in listings.take(6)) {
        final title = _v(l, ['title', 'name']);
        final price = _v(l, ['price']);
        final by = _v(l, ['author_name', 'business']);
        buf.write('<li><strong>${_esc(title)}</strong>'
            '${price.isEmpty ? '' : ' — ${_esc(price)}'}'
            '${by.isEmpty ? '' : ' <span class="opa-muted">(${_esc(by)})</span>'}</li>');
      }
      buf.write('</ul>');
    }
    final guilds = _list(_guilds, 'guilds');
    if (guilds.isNotEmpty) {
      buf.write('<h4 class="opa-subhead">Guilds (${guilds.length})</h4><ul class="opa-vlist">');
      for (final g in guilds.take(6)) {
        final name = _v(g, ['name', 'title']);
        final members = g['members'];
        final count = members is List ? members.length : _v(g, ['member_count']);
        buf.write('<li><strong>${_esc(name)}</strong>'
            '${'$count'.isEmpty ? '' : ' — $count members'}</li>');
      }
      buf.write('</ul>');
    }
    final resources = _list(_resources, 'resources');
    if (resources.isNotEmpty) {
      buf.write('<h4 class="opa-subhead">Resources (${resources.length})</h4><ul class="opa-vlist">');
      for (final r in resources.take(6)) {
        final title = _v(r, ['title', 'name', 'kind']);
        final amt = _v(r, ['amount', 'quantity', 'yield']);
        buf.write('<li>${_esc(title)}${amt.isEmpty ? '' : ' — $_esc(amt)'}</li>');
      }
      buf.write('</ul>');
    }
    return buf.isEmpty ? '' : buf.toString();
  }

  String _satchelPanel() {
    final items = _list(_satchel, 'items');
    if (items.isEmpty) return '';
    final buf = StringBuffer('<ul class="opa-vlist">');
    for (final i in items.take(10)) {
      final name = _v(i, ['name', 'title', 'kind']);
      final qty = _v(i, ['quantity', 'qty', 'count', 'amount']);
      buf.write('<li>${_esc(name)}${qty.isEmpty || qty == '1' ? '' : ' × $_esc(qty)'}</li>');
    }
    if (items.length > 10) {
      buf.write('<li class="opa-muted">…and ${items.length - 10} more</li>');
    }
    buf.write('</ul>');
    return buf.toString();
  }

  String _presencePanel() {
    final raw = _presence?['presence'];
    if (raw is! List || raw.isEmpty) return '';
    final names = raw
        .whereType<Map>()
        .map((p) => _v(p.cast<String, dynamic>(),
            ['name', 'username', 'user', 'display_name']))
        .where((s) => s.isNotEmpty)
        .toList();
    if (names.isEmpty) return '';
    return '<div class="opa-chips">${names.map((n) => '<span class="opa-chip">$_esc(n)</span>').join(' ')}</div>';
  }

  String _atlasPanel() {
    final villages = (_overview?['villages'] as List? ?? const [])
        .whereType<Map>()
        .map((v) => v.cast<String, dynamic>())
        .toList();
    if (villages.length <= 1) return '';
    final buf = StringBuffer('<ul class="opa-vlist">');
    for (final v in villages) {
      final self = v['self'] == true;
      final geo = (v['geo'] as Map?)?.cast<String, dynamic>() ?? {};
      buf.write('<li><strong>${_esc(_v(v, ['name']))}</strong>'
          '${self ? ' <span class="opa-chip">you are here</span>' : ''}'
          ' <span class="opa-muted">grid (${_esc(geo['x'] ?? 0)}, ${_esc(geo['y'] ?? 0)})'
          '${_stat('pop', v['population'])}${_stat('market', v['market'])}${_stat('guilds', v['guild_count'])}'
          '${v['hosted'] == true ? '' : ' <span class="opa-muted">dormant</span>'}</span></li>');
    }
    buf.write('</ul>');
    return buf.toString();
  }

  // ------------------------------------------------------------------
  // Render
  // ------------------------------------------------------------------

  @override
  String render() {
    final info = _info;
    if (info == null) {
      return '<div class="opa-empty">${_error ?? 'Loading…'}</div>';
    }
    final village = (info['village'] as Map?)?.cast<String, dynamic>() ?? {};
    final name = village['name']?.toString() ?? 'The Village';
    final slug = village['slug']?.toString() ?? '';
    final roles = (info['roles'] as Map?)?.cast<String, dynamic>() ?? {};
    final members = info['member_count'] ?? 0;
    final population = info['population'] ?? members;

    final presence = (_presence?['presence'] as List? ?? const []).length;

    final headerChips = roles.entries
        .map((e) => '<span class="opa-chip">${_esc(e.key)}: ${_esc(e.value)}</span>')
        .join(' ');
    final buf = StringBuffer()
      ..write(OpaWidgets.pageHeader('🏡 $name',
          subtitle: '${info['theme'] ?? 'meadow'} theme · $members villagers · '
              '$population souls'
              '${presence > 0 ? ' · $presence online now' : ''} · '
              '<code>$slug</code>'))
      ..write('<div class="opa-chips" style="margin-bottom:14px">$headerChips</div>');

    final attention = _attentionPanel();
    if (attention.isNotEmpty) {
      buf.write(OpaWidgets.card(
          '<h3 class="opa-section-title">Needs attention</h3>$attention'));
    }

    final vitals = _vitalsPanel();
    if (vitals.isNotEmpty) {
      buf.write(_card('Village vitals', vitals));
    }

    final membersHtml = _membersPanel();
    if (membersHtml.isNotEmpty) {
      buf.write(_card('Members', membersHtml));
    }

    final community = _communityPanel();
    if (community.isNotEmpty) {
      buf.write(_card('Community', community));
    }

    final economy = _economyPanel();
    if (economy.isNotEmpty) {
      buf.write(_card('Economy & guilds', economy));
    }

    final satchel = _satchelPanel();
    if (satchel.isNotEmpty) {
      buf.write(_card('Your satchel', satchel));
    }

    final atlas = _atlasPanel();
    if (atlas.isNotEmpty) {
      buf.write(_card('Village atlas', atlas));
    }

    final online = _presencePanel();
    if (online.isNotEmpty) {
      buf.write(_card('Online now', online));
    }

    buf.write('<p style="margin-top:16px"><a class="opa-btn" href="/village">Enter the village →</a> '
        ' <a class="opa-btn opa-btn-ghost" href="/dashboard/village">Dashboard village →</a></p>');
    return buf.toString();
  }

  // ------------------------------------------------------------------
  // Actions — petition approve/deny and vouch resolution.
  // ------------------------------------------------------------------

  @override
  void mount() {
    root.addEventListener('click', ((web.Event e) {
      final t = e.target as web.Element?;
      final el = t?.closest(
          '[data-action="village-petition"], [data-action="village-vouch"]');
      if (el == null) return;
      e.preventDefault();
      final action = el.getAttribute('data-action');
      final id = el.getAttribute('data-id') ?? '';
      if (action == 'village-petition') {
        final decision = el.getAttribute('data-decision') ?? 'deny';
        unawaited(_resolvePetition(id, decision));
      } else if (action == 'village-vouch') {
        final status = el.getAttribute('data-status') ?? 'failed';
        unawaited(_resolveVouch(id, status));
      }
    }).toJS);
  }

  Future<void> _resolvePetition(String id, String decision) async {
    try {
      await api.post('/village/petitions/$id/$decision');
      await load();
      rerender();
    } catch (e) {
      TrellisLogger.warn('petition resolve failed: $e');
      web.window.alert('Could not resolve petition: $e');
    }
  }

  Future<void> _resolveVouch(String id, String status) async {
    try {
      await api.post('/village/vouches/$id/resolve', body: {'status': status});
      await load();
      rerender();
    } catch (e) {
      TrellisLogger.warn('vouch resolve failed: $e');
      web.window.alert('Could not resolve vouch: $e');
    }
  }
}
