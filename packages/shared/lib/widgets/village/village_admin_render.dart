import 'dart:async';
import 'dart:convert';

import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

/// Village remote-admin widget — Control-only fleet view. Lists every
/// registered village node and proxies signed admin calls to each, so
/// one dashboard can inspect vitals, petitions, trade offers, roads and
/// explored-map coverage — and remotely reset a node's geomap.
///
/// The backing routes (`/api/admin/village/*`) exist only on
/// Trellis-Control behind auth + role:admin; on other apps the calls
/// 404/403 and the widget renders an unavailable notice.
HTMLDivElement initializeVillageAdminRenderer(Map<String, dynamic> config) {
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

  Future<bool> postJson(String path, Map<String, dynamic> body) async {
    try {
      await api.postJson(path, body: body);
      return true;
    } catch (_) {
      return false;
    }
  }

  void renderNodeCard(Map<String, dynamic> node,
      Map<String, Map<String, dynamic>?> data, Future<void> Function() reload) {
    final id = '${node['id']}';
    final name = node['display_name']?.toString() ?? 'node';
    final address = node['address']?.toString() ?? '';
    final status = node['status']?.toString() ?? '';
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'village-card'
      ..style.marginBottom = '12px';

    final head = document.createElement('div') as HTMLDivElement
      ..style.display = 'flex'
      ..style.justifyContent = 'space-between'
      ..style.alignItems = 'center';
    final title = document.createElement('span') as HTMLSpanElement
      ..textContent = '$name — $address';
    head.append(title);
    final statusChip = document.createElement('span') as HTMLSpanElement
      ..className = 'village-chip'
      ..textContent = status;
    head.append(statusChip);
    box.append(head);

    final info = data['info'];
    if (info == null) {
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent = 'Village API unreachable or not a village node.');
      pane.append(box);
      return;
    }

    final village = (info['village'] as Map?)?.cast<String, dynamic>() ?? {};
    final vitals = data['vitals'];
    final trade = data['trade'];
    final roads = data['roads'];
    final explored = data['explored'];
    final petitions = data['petitions'];

    final stats = document.createElement('div') as HTMLDivElement
      ..className = 'village-stats';
    void chip(String label, String value) {
      stats.append(document.createElement('span') as HTMLSpanElement
        ..className = 'village-chip'
        ..textContent = '$label: $value');
    }

    chip('village', '${village['name'] ?? village['slug'] ?? '—'}');
    chip('members', '${info['member_count'] ?? 0}');
    final pendingTrade = ((trade?['offers'] as List?) ?? const [])
        .where((o) => o is Map && o['status'] == 'pending')
        .length;
    chip('trade offers', '$pendingTrade');
    chip('roads', '${(roads?['roads'] as List?)?.length ?? 0}');
    chip('charted cells', '${(explored?['cells'] as Map?)?.length ?? 0}');
    final pendingPetitions = ((petitions?['petitions'] as List?) ??
            petitions?['queue'] as List? ??
            const [])
        .where((p) => p is Map && p['status'] == 'pending')
        .length;
    chip('petitions', '$pendingPetitions');
    box.append(stats);

    if (vitals != null) {
      final v = (vitals['vitals'] as Map?)?.cast<String, dynamic>() ??
          vitals.cast<String, dynamic>();
      final vit = document.createElement('div') as HTMLDivElement
        ..style.marginTop = '6px';
      for (final key in ['food', 'water', 'shelter', 'coin', 'morale']) {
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
          ..style.borderRadius = '3px';
        final val = (v[key] as num?)?.toDouble() ?? 0;
        fill.style.width = '${val.clamp(0, 100).round()}%';
        fill.style.background =
            val < 30 ? '#c0392b' : val < 60 ? '#d4a017' : '#4e9a51';
        bar.append(fill);
        row.append(bar);
        row.append(document.createElement('span') as HTMLSpanElement
          ..className = 'village-hint'
          ..textContent = '${val.round()}');
        vit.append(row);
      }
      box.append(vit);
    }

    // Remote actions — destructive ones confirm first.
    final actions = document.createElement('div') as HTMLDivElement
      ..style.marginTop = '8px'
      ..style.display = 'flex'
      ..style.gap = '6px';

    /// Two-step arm-to-confirm button posting to a proxied node path.
    HTMLButtonElement confirmButton(String label, String path,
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
        final ok = await postJson(path, body);
        btn.disabled = false;
        btn.textContent = ok ? done : '$label failed';
        Timer(const Duration(seconds: 3), () {
          btn.textContent = label;
        });
        if (ok) after();
      });
      return btn;
    }

    actions.append(confirmButton(
        'Reset geomap', '/admin/village/nodes/$id/proxy/reset',
        {'confirm': 'reset-geomap'}, 'Reset — done', () => reload()));
    // Reseed regenerates terrain AND repositions every village — the
    // hub performs it no matter which node card is clicked.
    actions.append(confirmButton(
        'Reseed world', '/admin/village/nodes/$id/proxy/reseed',
        {'confirm': 'reseed-world'}, 'Reseed — done', () => reload()));
    box.append(actions);
    pane.append(box);
  }

  String? _lastSig;

  Future<void> load() async {
    final nodesRes = await getJson('/admin/village/nodes');
    if (!card.isConnected) return;
    final nodes = nodesRes == null
        ? const <Map<String, dynamic>>[]
        : (nodesRes['nodes'] as List? ?? const [])
            .whereType<Map>()
            .map((n) => n.cast<String, dynamic>())
            .toList();

    // Fetch every node's payload first so the whole view can be
    // signature-gated — unchanged data skips the pane wipe entirely.
    final payloads = <Map<String, dynamic>>[];
    final sigParts = <String>[jsonEncode(nodesRes)];
    for (final node in nodes) {
      final id = '${node['id']}';
      final results = await Future.wait([
        getJson('/admin/village/nodes/$id/proxy/info'),
        getJson('/admin/village/nodes/$id/proxy/vitals'),
        getJson('/admin/village/nodes/$id/proxy/trade'),
        getJson('/admin/village/nodes/$id/proxy/roads'),
        getJson('/admin/village/nodes/$id/proxy/explored'),
        getJson('/admin/village/nodes/$id/proxy/petitions'),
      ]);
      if (!card.isConnected) return;
      sigParts.add(jsonEncode(results));
      payloads.add({
        'node': node,
        'info': results[0],
        'vitals': results[1],
        'trade': results[2],
        'roads': results[3],
        'explored': results[4],
        'petitions': results[5],
      });
    }

    final sig = sigParts.join('|');
    if (sig == _lastSig) return;
    _lastSig = sig;

    pane.textContent = '';
    if (nodesRes == null) {
      pane.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent = 'Village admin requires a Control admin account.');
      return;
    }
    if (nodes.isEmpty) {
      pane.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-hint'
        ..textContent = 'No village nodes registered.');
      return;
    }

    pane.append(document.createElement('h4') as HTMLHeadingElement
      ..className = 'village-subhead'
      ..textContent = 'Village fleet — ${nodes.length} node(s)');

    for (final p in payloads) {
      renderNodeCard(
          p['node'] as Map<String, dynamic>,
          {
            'info': p['info'],
            'vitals': p['vitals'],
            'trade': p['trade'],
            'roads': p['roads'],
            'explored': p['explored'],
            'petitions': p['petitions'],
          },
          load);
    }
  }

  autoRefreshWidget(card, 'village-admin', const Duration(seconds: 60), load);
  load();

  onWidgetRemoved(card, () {});

  return card;
}
