import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

/// Node Admin — Control superadmin widget. The network-admin surface for
/// the whole mesh: every node that opted in (`metadata.remote_admin`
/// advertised in its P2P hello) gets a card with traffic stats, node
/// user management, and — on village nodes — village administration:
/// vitals, membership/role management, petitions, the host toggle,
/// invites, and geomap reset/reseed.
///
/// Village users from every node are shadow accounts on the village
/// hub, so this widget is also how the hub's population is managed —
/// The Village itself has no admin UI of its own.
///
/// Backing routes (`/api/admin/remote/*`) exist only on Trellis-Control
/// behind auth + role:superAdmin; calls are proxied to each node's own
/// API with the signed X-Village-Actor identity assertion.
HTMLDivElement initializeRemoteAdminRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '720px';
  final String h = config['height'] != null ? '${config['height']}px' : '480px';

  final ApiClient api = locator.get<ApiClient>();
  final styleResolver = locator.get<StyleResolver>();
  final styleClassName = styleResolver.generateClassName(
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?));

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card node-admin $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';
  card.style.overflow = 'hidden';

  final pane = document.createElement('div') as HTMLDivElement
    ..style.flex = '1'
    ..style.overflowY = 'auto'
    ..style.padding = '16px';
  card.append(pane);

  // PHP serialises empty assoc arrays as [] — never trust `as Map`.
  Map<String, dynamic>? _asMap(dynamic v) =>
      v is Map ? v.cast<String, dynamic>() : null;
  List<dynamic> _asList(dynamic v) => v is List ? v : const [];

  Future<Map<String, dynamic>?> getJson(String path) async {
    try {
      return await api.getJson(path);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> sendJson(String method, String path,
      Map<String, dynamic> body) async {
    try {
      return method == 'PUT'
          ? await api.putJson(path, body: body)
          : await api.postJson(path, body: body);
    } catch (_) {
      return null;
    }
  }

  String fmtBytes(num? v) {
    if (v == null) return '—';
    const units = ['B', 'KB', 'MB', 'GB'];
    var n = v.toDouble();
    var i = 0;
    while (n >= 1024 && i < units.length - 1) {
      n /= 1024;
      i++;
    }
    return '${n.toStringAsFixed(n >= 10 || i == 0 ? 0 : 1)} ${units[i]}';
  }

  void statChip(HTMLDivElement parent, String label, String value) {
    parent.append(document.createElement('span') as HTMLSpanElement
      ..className = 'village-chip'
      ..textContent = '$label: $value');
  }

  void sectionTitle(HTMLDivElement parent, String text) {
    parent.append(document.createElement('h5') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..style.marginTop = '10px'
      ..textContent = text);
  }

  void hint(HTMLDivElement parent, String text) {
    parent.append(document.createElement('p') as HTMLParagraphElement
      ..className = 'village-hint'
      ..textContent = text);
  }

  /// Small action button — flashes result text, then calls [after].
  HTMLButtonElement actionButton(String label, Future<bool> Function() run,
      String done, void Function() after) {
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'village-btn'
      ..type = 'button'
      ..textContent = label;
    btn.onClick.listen((_) async {
      btn.disabled = true;
      final ok = await run();
      btn.disabled = false;
      btn.textContent = ok ? done : '$label failed';
      Timer(const Duration(seconds: 3), () {
        btn.textContent = label;
      });
      if (ok) after();
    });
    return btn;
  }

  /// Two-step arm-to-confirm button for destructive actions.
  HTMLButtonElement confirmButton(String label, Future<bool> Function() run,
      String done, void Function() after) {
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'village-btn'
      ..type = 'button'
      ..textContent = label;
    var armed = false;
    Timer? disarm;
    btn.onClick.listen((_) async {
      if (!armed) {
        armed = true;
        btn.textContent = 'Confirm?';
        disarm = Timer(const Duration(seconds: 4), () {
          armed = false;
          btn.textContent = label;
        });
        return;
      }
      disarm?.cancel();
      armed = false;
      btn.textContent = label;
      btn.disabled = true;
      final ok = await run();
      btn.disabled = false;
      btn.textContent = ok ? done : '$label failed';
      Timer(const Duration(seconds: 3), () {
        btn.textContent = label;
      });
      if (ok) after();
    });
    return btn;
  }

  void renderTraffic(HTMLDivElement box, Map<String, dynamic>? summary,
      Map<String, dynamic>? metrics) {
    sectionTitle(box, 'Traffic (24h)');
    final stats = document.createElement('div') as HTMLDivElement
      ..className = 'village-stats';
    final s = _asMap(summary?['summary']) ??
        _asMap(summary) ??
        const <String, dynamic>{};
    statChip(stats, 'requests', '${s['requests'] ?? s['total_requests'] ?? '—'}');
    statChip(stats, 'visitors',
        '${s['visitors'] ?? s['unique_visitors'] ?? '—'}');
    statChip(
        stats,
        'bandwidth',
        fmtBytes((s['bytes'] ?? s['bandwidth'] ?? metrics?['bytes']) as num?));
    statChip(stats, 'errors', '${s['errors'] ?? s['error_count'] ?? '—'}');
    box.append(stats);
    final pages = _asList(summary?['pages']);
    if (pages.isNotEmpty) {
      final list = document.createElement('div') as HTMLDivElement
        ..style.marginTop = '4px';
      for (final p in pages.take(5)) {
        final pm = _asMap(p);
        if (pm == null) continue;
        list.append(document.createElement('div') as HTMLDivElement
          ..className = 'village-hint'
          ..textContent =
              '• ${pm['path'] ?? pm['page'] ?? '?'} — ${pm['views'] ?? pm['count'] ?? ''}');
      }
      box.append(list);
    }
  }

  void renderUsers(HTMLDivElement box, String nodeId,
      Map<String, dynamic>? usersRes, Future<void> Function() reload) {
    sectionTitle(box, 'Node users');
    final users = _asList(usersRes?['users']).isNotEmpty
        ? _asList(usersRes?['users'])
        : _asList(usersRes?['data']);
    if (usersRes == null) {
      hint(box, 'User admin unavailable on this node.');
      return;
    }
    if (users.isEmpty) {
      hint(box, 'No users.');
      return;
    }
    for (final u in users.take(50)) {
      final m = _asMap(u);
      if (m == null) continue;
      final uid = '${m['id']}';
      final row = document.createElement('div') as HTMLDivElement
        ..style.display = 'flex'
        ..style.gap = '8px'
        ..style.alignItems = 'center'
        ..style.padding = '2px 0';
      row.append(document.createElement('span') as HTMLSpanElement
        ..style.flex = '1'
        ..style.minWidth = '0'
        ..style.overflow = 'hidden'
        ..style.textOverflow = 'ellipsis'
        ..style.whiteSpace = 'nowrap'
        ..textContent = '${m['name'] ?? m['email'] ?? '?'}'
        '${m['email'] != null ? ' <${m['email']}>' : ''}');
      final sel = document.createElement('select') as HTMLSelectElement
        ..className = 'form-select'
        ..style.width = 'auto';
      for (final role in const ['user', 'admin']) {
        final opt = document.createElement('option') as HTMLOptionElement
          ..value = role
          ..text = role;
        if (role == m['role']) opt.selected = true;
        sel.appendChild(opt);
      }
      sel.addEventListener('change', ((Event e) {
        sendJson('PUT', '/admin/remote/nodes/$nodeId/proxy/users/$uid/role',
                {'role': sel.value})
            .then((res) {
          if (res == null) sel.value = '${m['role'] ?? 'user'}';
          reload();
        });
      }).toJS);
      row.append(sel);
      box.append(row);
    }
    if (users.length > 50) {
      hint(box, '…and ${users.length - 50} more');
    }
  }

  void renderVillageStats(HTMLDivElement box, Map<String, dynamic>? info,
      Map<String, dynamic>? vitals) {
    final village = _asMap(info?['village']) ?? const <String, dynamic>{};
    final stats = document.createElement('div') as HTMLDivElement
      ..className = 'village-stats';
    statChip(stats, 'village',
        '${village['name'] ?? village['slug'] ?? '—'}');
    statChip(stats, 'hosted', '${info?['hosted'] ?? '?'}');
    statChip(stats, 'members', '${info?['member_count'] ?? 0}');
    final geo = _asMap(info?['geo']);
    statChip(stats, 'geo', '${geo?['x'] ?? '?'},${geo?['y'] ?? '?'}');
    box.append(stats);

    final v = _asMap(_asMap(vitals?['vitals']) ?? vitals) ??
        const <String, dynamic>{};
    if (v.isNotEmpty) {
      final vit = document.createElement('div') as HTMLDivElement
        ..style.marginTop = '6px';
      for (final key in ['food', 'water', 'shelter', 'coin', 'morale']) {
        final val = (v[key] as num?)?.toDouble() ?? 0;
        final row = document.createElement('div') as HTMLDivElement
          ..style.display = 'flex'
          ..style.alignItems = 'center'
          ..style.gap = '6px';
        row.append(document.createElement('span') as HTMLSpanElement
          ..style.width = '52px'
          ..className = 'village-hint'
          ..textContent = key);
        final bar = document.createElement('div') as HTMLDivElement
          ..style.flex = '1'
          ..style.background = '#3a3f44'
          ..style.borderRadius = '3px'
          ..style.height = '8px'
          ..style.overflow = 'hidden';
        final fill = document.createElement('div') as HTMLDivElement
          ..style.height = '8px'
          ..style.borderRadius = '3px'
          ..style.width = '${val.clamp(0, 100).round()}%'
          ..style.background =
              val < 30 ? '#c0392b' : val < 60 ? '#d4a017' : '#4e9a51';
        bar.append(fill);
        row.append(bar);
        vit.append(row);
      }
      box.append(vit);
    }
  }

  void renderVillageMembers(HTMLDivElement box, String nodeId,
      Map<String, dynamic>? membersRes, Future<void> Function() reload) {
    final members = _asList(membersRes?['members']);
    if (members.isEmpty) return;
    sectionTitle(box, 'Village members (${members.length})');
    const roles = [
      'stranger', 'sojourner', 'denizen', 'steward', 'elder', 'mayor',
      'reeve'
    ];
    for (final m0 in members.take(50)) {
      final m = _asMap(m0);
      if (m == null) continue;
      final uid = '${m['user_id']}';
      final row = document.createElement('div') as HTMLDivElement
        ..style.display = 'flex'
        ..style.gap = '8px'
        ..style.alignItems = 'center'
        ..style.padding = '2px 0';
      row.append(document.createElement('span') as HTMLSpanElement
        ..style.flex = '1'
        ..style.minWidth = '0'
        ..style.overflow = 'hidden'
        ..style.textOverflow = 'ellipsis'
        ..style.whiteSpace = 'nowrap'
        ..textContent =
            '${m['name'] ?? m['email'] ?? 'user $uid'}${m['email'] != null ? ' <${m['email']}>' : ''}');
      final sel = document.createElement('select') as HTMLSelectElement
        ..className = 'form-select'
        ..style.width = 'auto';
      final current = '${m['role'] ?? 'stranger'}';
      for (final role in roles) {
        final opt = document.createElement('option') as HTMLOptionElement
          ..value = role
          ..text = role;
        if (role == current) opt.selected = true;
        sel.appendChild(opt);
      }
      // A role the list doesn't know (legacy) still shows as selected.
      if (!roles.contains(current)) {
        final opt = document.createElement('option') as HTMLOptionElement
          ..value = current
          ..text = current
          ..selected = true;
        sel.insertBefore(opt, sel.firstChild);
      }
      sel.addEventListener('change', ((Event e) {
        sendJson('POST',
                '/admin/remote/nodes/$nodeId/proxy/village/role/$uid',
                {'role': sel.value})
            .then((res) {
          if (res == null) sel.value = current;
          reload();
        });
      }).toJS);
      row.append(sel);
      box.append(row);
    }
    if (members.length > 50) {
      hint(box, '…and ${members.length - 50} more');
    }
  }

  void renderPetitions(HTMLDivElement box, String nodeId,
      Map<String, dynamic>? petitionsRes, Future<void> Function() reload) {
    final petitions = _asList(petitionsRes?['petitions']);
    if (petitions.isEmpty) return;
    sectionTitle(box, 'Pending petitions (${petitions.length})');
    for (final p0 in petitions) {
      final p = _asMap(p0);
      if (p == null) continue;
      final pid = '${p['id']}';
      final row = document.createElement('div') as HTMLDivElement
        ..style.display = 'flex'
        ..style.gap = '6px'
        ..style.alignItems = 'center'
        ..style.padding = '2px 0';
      row.append(document.createElement('span') as HTMLSpanElement
        ..style.flex = '1'
        ..style.minWidth = '0'
        ..style.overflow = 'hidden'
        ..style.textOverflow = 'ellipsis'
        ..style.whiteSpace = 'nowrap'
        ..textContent =
            '${p['name'] ?? p['user_name'] ?? p['email'] ?? 'user'}${p['message'] != null ? ' — ${p['message']}' : ''}');
      for (final decision in const ['approve', 'deny']) {
        row.append(actionButton(
            decision == 'approve' ? '✓' : '✗',
            () => sendJson(
                    'POST',
                    '/admin/remote/nodes/$nodeId/proxy/village/petitions/$pid/$decision',
                    const {})
                .then((r) => r != null),
            decision == 'approve' ? 'approved' : 'denied',
            reload));
      }
      box.append(row);
    }
  }

  void renderVillageActions(HTMLDivElement box, String nodeId,
      Map<String, dynamic>? hostRes, Future<void> Function() reload) {
    final actions = document.createElement('div') as HTMLDivElement
      ..style.marginTop = '8px'
      ..style.display = 'flex'
      ..style.gap = '6px'
      ..style.flexWrap = 'wrap';

    final hosted = hostRes?['hosted'] == true;
    actions.append(actionButton(
        hosted ? 'Unhost village' : 'Host village',
        () => sendJson('POST', '/admin/remote/nodes/$nodeId/proxy/village/host',
                {'hosted': !hosted})
            .then((r) => r != null),
        hosted ? 'unhosted' : 'hosted',
        reload));

    final inviteBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'village-btn'
      ..type = 'button'
      ..textContent = 'Invite';
    inviteBtn.onClick.listen((_) async {
      final email = window.prompt('Invite village member by email:');
      if (email == null || email.trim().isEmpty) return;
      inviteBtn.disabled = true;
      final res = await sendJson('POST',
          '/admin/remote/nodes/$nodeId/proxy/village/invite',
          {'email': email.trim()});
      inviteBtn.disabled = false;
      inviteBtn.textContent = res == null ? 'Invite failed' : 'Invited';
      Timer(const Duration(seconds: 3), () {
        inviteBtn.textContent = 'Invite';
      });
      if (res != null) reload();
    });
    actions.append(inviteBtn);

    actions.append(confirmButton(
        'Reset geomap',
        () => sendJson('POST',
                '/admin/remote/nodes/$nodeId/proxy/village/reset',
                {'confirm': 'reset-geomap'})
            .then((r) => r != null),
        'Reset — done',
        reload));
    actions.append(confirmButton(
        'Reseed world',
        () => sendJson('POST',
                '/admin/remote/nodes/$nodeId/proxy/village/reseed',
                {'confirm': 'reseed-world'})
            .then((r) => r != null),
        'Reseed — done',
        reload));
    box.append(actions);
  }

  void renderNodeCard(Map<String, dynamic> node,
      Map<String, Map<String, dynamic>?> data,
      Future<void> Function() reload) {
    final id = '${node['id']}';
    final name = node['display_name']?.toString() ?? 'node';
    final address = node['address']?.toString() ?? '';
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'village-card'
      ..style.marginBottom = '12px';

    final head = document.createElement('div') as HTMLDivElement
      ..style.display = 'flex'
      ..style.justifyContent = 'space-between'
      ..style.alignItems = 'center';
    head.append(document.createElement('span') as HTMLSpanElement
      ..textContent = '$name — $address');
    head.append(document.createElement('span') as HTMLSpanElement
      ..className = 'village-chip'
      ..textContent = '${node['status'] ?? ''}');
    box.append(head);

    renderTraffic(box, data['analytics'], data['metrics']);
    renderUsers(box, id, data['users'], reload);

    final info = data['village_info'];
    if (info != null) {
      sectionTitle(box, 'Village');
      renderVillageStats(box, info, data['village_vitals']);
      renderVillageMembers(box, id, data['village_members'], reload);
      renderPetitions(box, id, data['village_petitions'], reload);
      renderVillageActions(box, id, data['village_host'], reload);
    }
    pane.append(box);
  }

  String? _lastSig;

  Future<void> load() async {
    final nodesRes = await getJson('/admin/remote/nodes');
    if (!card.isConnected) return;
    final nodes = nodesRes == null
        ? const <Map<String, dynamic>>[]
        : _asList(nodesRes['nodes'])
            .whereType<Map>()
            .map((n) => n.cast<String, dynamic>())
            .toList();

    final payloads = <Map<String, dynamic>>[];
    final sigParts = <String>[jsonEncode(nodesRes)];
    for (final node in nodes) {
      final id = '${node['id']}';
      final prefix = '/admin/remote/nodes/$id/proxy/';
      final results = await Future.wait([
        getJson('${prefix}admin/analytics/summary'),
        getJson('${prefix}admin/nodes/metrics/summary'),
        getJson('${prefix}dashboard/users'),
        getJson('${prefix}village/info'),
        getJson('${prefix}village/vitals'),
        getJson('${prefix}village/members'),
        getJson('${prefix}village/petitions'),
        getJson('${prefix}village/host'),
      ]);
      if (!card.isConnected) return;
      sigParts.add(jsonEncode(results));
      payloads.add({
        'node': node,
        'analytics': results[0],
        'metrics': results[1],
        'users': results[2],
        'village_info': results[3],
        'village_vitals': results[4],
        'village_members': results[5],
        'village_petitions': results[6],
        'village_host': results[7],
      });
    }

    final sig = sigParts.join('|');
    if (sig == _lastSig) return;
    _lastSig = sig;

    final scrollTop = pane.scrollTop;
    pane.textContent = '';
    pane.scrollTop = scrollTop;

    if (nodesRes == null) {
      hint(pane,
          'Node admin requires a Control superadmin account.');
      return;
    }
    if (nodes.isEmpty) {
      hint(pane,
          'No nodes have enabled remote administration. Set "remote_admin": true in a site definition to opt in.');
      return;
    }

    pane.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..textContent = 'Node admin — ${nodes.length} node(s)');

    for (final p in payloads) {
      renderNodeCard(
          p['node'] as Map<String, dynamic>,
          {
            'analytics': p['analytics'],
            'metrics': p['metrics'],
            'users': p['users'],
            'village_info': p['village_info'],
            'village_vitals': p['village_vitals'],
            'village_members': p['village_members'],
            'village_petitions': p['village_petitions'],
            'village_host': p['village_host'],
          },
          load);
    }
  }

  autoRefreshWidget(card, 'node-admin', const Duration(seconds: 60), load);
  load();

  onWidgetRemoved(card, () {});

  return card;
}
