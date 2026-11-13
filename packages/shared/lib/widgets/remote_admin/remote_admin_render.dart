import 'dart:async';
import 'dart:convert';

import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

/// Remote node administration — Control superadmin widget. Lists every
/// mesh node that opted in (`metadata.remote_admin` advertised in its
/// P2P hello) and proxies signed admin calls to each node's own API:
/// traffic analytics, user management, and — on village nodes —
/// village vitals plus geomap reset/reseed.
///
/// Backing routes (`/api/admin/remote/*`) exist only on Trellis-Control
/// behind auth + role:superAdmin; on other apps the calls 404/403 and
/// the widget renders an unavailable notice.
HTMLDivElement initializeRemoteAdminRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '720px';
  final String h = config['height'] != null ? '${config['height']}px' : '480px';

  final ApiClient api = locator.get<ApiClient>();
  final styleResolver = locator.get<StyleResolver>();
  final styleClassName = styleResolver.generateClassName(
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?));

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card village-admin $styleClassName';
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

  Future<Map<String, dynamic>?> getJson(String path) async {
    try {
      return await api.getJson(path);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> postJson(String path,
      Map<String, dynamic> body) async {
    try {
      return await api.postJson(path, body: body);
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

  /// Two-step arm-to-confirm button posting through the remote proxy.
  HTMLButtonElement confirmButton(String nodeId, String label, String path,
      Map<String, dynamic> body, String done, void Function() after) {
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
      final res = await postJson(
          '/admin/remote/nodes/$nodeId/proxy/$path', body);
      btn.disabled = false;
      btn.textContent = res == null ? '$label failed' : done;
      Timer(const Duration(seconds: 3), () {
        btn.textContent = label;
      });
      if (res != null) after();
    });
    return btn;
  }

  void renderTraffic(HTMLDivElement box, Map<String, dynamic>? summary,
      Map<String, dynamic>? metrics) {
    sectionTitle(box, 'Traffic (24h)');
    final stats = document.createElement('div') as HTMLDivElement
      ..className = 'village-stats';
    final s = (summary?['summary'] as Map?)?.cast<String, dynamic>() ??
        summary?.cast<String, dynamic>() ??
        const {};
    statChip(stats, 'requests', '${s['requests'] ?? s['total_requests'] ?? '—'}');
    statChip(stats, 'visitors', '${s['visitors'] ?? s['unique_visitors'] ?? '—'}');
    statChip(stats, 'bandwidth', fmtBytes(
        (s['bytes'] ?? s['bandwidth'] ?? metrics?['bytes']) as num?));
    statChip(stats, 'errors', '${s['errors'] ?? s['error_count'] ?? '—'}');
    box.append(stats);
    // Top pages/referrers if the summary carries them.
    final pages = (summary?['pages'] as List?) ?? const [];
    if (pages.isNotEmpty) {
      final list = document.createElement('div') as HTMLDivElement
        ..style.marginTop = '4px';
      for (final p in pages.take(5)) {
        if (p is! Map) continue;
        list.append(document.createElement('div') as HTMLDivElement
          ..className = 'village-hint'
          ..textContent =
              '• ${p['path'] ?? p['page'] ?? '?'} — ${p['views'] ?? p['count'] ?? ''}');
      }
      box.append(list);
    }
  }

  void renderUsers(HTMLDivElement box, Map<String, dynamic>? usersRes) {
    sectionTitle(box, 'Users');
    final users = (usersRes?['users'] as List?) ??
        (usersRes?['data'] as List?) ??
        const [];
    if (users.isEmpty) {
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent = usersRes == null
            ? 'User admin unavailable on this node.'
            : 'No users.');
      return;
    }
    final table = document.createElement('div') as HTMLDivElement;
    for (final u in users.take(25)) {
      if (u is! Map) continue;
      final m = u.cast<String, dynamic>();
      final row = document.createElement('div') as HTMLDivElement
        ..style.display = 'flex'
        ..style.gap = '8px'
        ..style.alignItems = 'center'
        ..style.padding = '2px 0';
      row.append(document.createElement('span') as HTMLSpanElement
        ..style.flex = '1'
        ..textContent = '${m['name'] ?? m['email'] ?? '?'}');
      row.append(document.createElement('span') as HTMLSpanElement
        ..className = 'village-chip'
        ..textContent = '${m['role'] ?? 'user'}');
      table.append(row);
    }
    box.append(table);
    if (users.length > 25) {
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent = '…and ${users.length - 25} more');
    }
  }

  void renderVillage(HTMLDivElement box, Map<String, dynamic>? info,
      Map<String, dynamic>? vitals, String nodeId,
      Future<void> Function() reload) {
    if (info == null) return; // not a village node — section omitted
    sectionTitle(box, 'Village');
    final village = (info['village'] as Map?)?.cast<String, dynamic>() ?? {};
    final stats = document.createElement('div') as HTMLDivElement
      ..className = 'village-stats';
    statChip(stats, 'village', '${village['name'] ?? village['slug'] ?? '—'}');
    statChip(stats, 'members', '${info['member_count'] ?? 0}');
    statChip(stats, 'geo', '${(info['geo'] as Map?)?['x'] ?? '?'},${(info['geo'] as Map?)?['y'] ?? '?'}');
    box.append(stats);

    if (vitals != null) {
      final v = (vitals['vitals'] as Map?)?.cast<String, dynamic>() ??
          vitals.cast<String, dynamic>();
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

    final actions = document.createElement('div') as HTMLDivElement
      ..style.marginTop = '8px'
      ..style.display = 'flex'
      ..style.gap = '6px'
      ..style.flexWrap = 'wrap';
    actions.append(confirmButton(nodeId, 'Reset geomap', 'village/reset',
        {'confirm': 'reset-geomap'}, 'Reset — done', reload));
    actions.append(confirmButton(nodeId, 'Reseed world', 'village/reseed',
        {'confirm': 'reseed-world'}, 'Reseed — done', reload));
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
    renderVillage(box, data['village_info'], data['village_vitals'], id,
        reload);
    renderUsers(box, data['users']);
    pane.append(box);
  }

  String? _lastSig;

  Future<void> load() async {
    final nodesRes = await getJson('/admin/remote/nodes');
    if (!card.isConnected) return;
    final nodes = nodesRes == null
        ? const <Map<String, dynamic>>[]
        : (nodesRes['nodes'] as List? ?? const [])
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
      });
    }

    final sig = sigParts.join('|');
    if (sig == _lastSig) return;
    _lastSig = sig;

    pane.textContent = '';
    if (nodesRes == null) {
      pane.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent =
            'Remote admin requires a Control superadmin account.');
      return;
    }
    if (nodes.isEmpty) {
      pane.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent =
            'No nodes have enabled remote administration. Set "remote_admin": true in a site definition to opt in.');
      return;
    }

    pane.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..textContent = 'Remote admin — ${nodes.length} node(s)');

    for (final p in payloads) {
      renderNodeCard(
          p['node'] as Map<String, dynamic>,
          {
            'analytics': p['analytics'],
            'metrics': p['metrics'],
            'users': p['users'],
            'village_info': p['village_info'],
            'village_vitals': p['village_vitals'],
          },
          load);
    }
  }

  autoRefreshWidget(card, 'remote-admin', const Duration(seconds: 60),
      load);
  load();

  onWidgetRemoved(card, () {});

  return card;
}
