import 'dart:async';
import 'dart:js_interop';
import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

HTMLDivElement initializeNodeMonitorRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '720px';
  final String h = config['height'] != null ? '${config['height']}px' : '480px';

  final service = NodeMonitorService();
  service.initialize();

  final notify = locator.get<NotificationService>();
  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card node-monitor $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';

  // Header with live pulse
  final header = document.createElement('div') as HTMLDivElement
    ..className = 'trellis-widget-header';
  final headerTitle = document.createElement('span') as HTMLSpanElement
    ..innerText = '📡 P2P NETWORK MONITOR';
  final pulse = document.createElement('span') as HTMLSpanElement
    ..className = 'flash'
    ..innerText = '● LIVE'
    ..style.fontSize = '11px'
    ..style.color = 'var(--primary)';
  header.append(headerTitle);
  header.append(pulse);
  card.append(header);

  final tabBar = document.createElement('div') as HTMLDivElement
    ..className = 'tab-container';
  card.append(tabBar);

  final pane = document.createElement('div') as HTMLDivElement
    ..className = 'trellis-widget-content';
  pane.style.flex = '1';
  pane.style.overflowY = 'auto';
  pane.style.padding = '16px';
  card.append(pane);

  void fail(Object e) {
    pane.textContent = 'Failed to load.';
    notify.announce('Node monitor error: $e');
  }

  // Tracks which tab is active so the refresh timer re-renders the right one.
  String activeTab = 'Nodes';

  // ----- Nodes -----
  void renderNodes() {
    service.getNodes().then((res) {
      if (activeTab != 'Nodes') return;
      pane.textContent = '';

      final self = res['self'];
      if (self is Map) {
        final info = document.createElement('div') as HTMLDivElement
          ..className = 'content-item-meta'
          ..style.marginBottom = '8px'
          ..textContent =
              'This host: ${self['host'] ?? '?'} · uptime ${_fmtUptime(self['uptime_seconds'])}';
        pane.append(info);
      }

      final nodes = res['nodes'];
      if (nodes is! List || nodes.isEmpty) {
        final empty = document.createElement('div') as HTMLDivElement
          ..textContent = 'No nodes registered yet.';
        pane.append(empty);
        return;
      }

      final tbl = document.createElement('table') as HTMLTableElement
        ..className = 'data-table';
      final head = document.createElement('tr') as HTMLTableRowElement;
      for (final label in const [
        'Node',
        'Address',
        'Tier',
        'Reputation',
        'Trust',
        'Region',
        'Status'
      ]) {
        final th = document.createElement('th') as HTMLTableCellElement
          ..textContent = label;
        head.append(th);
      }
      tbl.append(head);

      for (final raw in nodes.whereType<Map>()) {
        final n = raw.cast<String, dynamic>();
        final tr = document.createElement('tr') as HTMLTableRowElement;
        final cells = <String>[
          n['display_name']?.toString() ?? '—',
          '${n['address'] ?? '?'}:${n['port'] ?? '?'}',
          n['access_level']?.toString() ?? 'standard',
          '${n['reputation_score'] ?? 0}',
          _trustLabel(n),
          n['geographic_region']?.toString() ?? '—',
        ];
        for (final c in cells) {
          final td = document.createElement('td') as HTMLTableCellElement
            ..textContent = c;
          tr.append(td);
        }
        final statusTd = document.createElement('td') as HTMLTableCellElement
          ..textContent = n['status']?.toString() ?? 'unknown'
          ..style.color = _statusColor(n['status']?.toString());
        tr.append(statusTd);
        tbl.append(tr);
      }
      pane.append(tbl);
    }).catchError((e) {
      fail(e);
    });
  }

  // ----- Summary -----
  void renderSummary() {
    service.getSummary().then((res) {
      if (activeTab != 'Summary') return;
      pane.textContent = '';

      final nodes = res['nodes'];
      if (nodes is Map) {
        final row = document.createElement('div') as HTMLDivElement;
        row.style.display = 'flex';
        row.style.gap = '12px';
        row.style.marginBottom = '16px';
        row.append(_statCard('Total nodes', '${nodes['total'] ?? 0}'));
        row.append(_statCard('Active', '${nodes['active'] ?? 0}'));
        row.append(
            _statCard('Seen 24h', '${nodes['recently_seen_24h'] ?? 0}'));
        pane.append(row);
      }

      final trust = res['trust_relationships'];
      if (trust is Map) {
        final row = document.createElement('div') as HTMLDivElement;
        row.style.display = 'flex';
        row.style.gap = '12px';
        row.style.marginBottom = '16px';
        row.append(_statCard('Active trust', '${trust['active'] ?? 0}'));
        row.append(_statCard('Total trust', '${trust['total'] ?? 0}'));
        pane.append(row);
      }

      final dist = res['reputation_distribution'];
      if (dist is Map) {
        final h4 = document.createElement('h4') as HTMLHeadingElement
          ..textContent = 'Reputation distribution';
        pane.append(h4);
        final tbl = document.createElement('table') as HTMLTableElement
          ..className = 'data-table';
        dist.forEach((tier, count) {
          final tr = document.createElement('tr') as HTMLTableRowElement;
          final tdT = document.createElement('td') as HTMLTableCellElement
            ..textContent = tier.toString().replaceAll('_', ' ');
          final tdC = document.createElement('td') as HTMLTableCellElement
            ..textContent = '${count ?? 0}';
          tr.append(tdT);
          tr.append(tdC);
          tbl.append(tr);
        });
        pane.append(tbl);
      }
    }).catchError((e) {
      fail(e);
    });
  }

  // ----- Topology -----
  void renderTopology() {
    service.getTopology().then((res) {
      if (activeTab != 'Topology') return;
      pane.textContent = '';

      final nodes = res['nodes'];
      final edges = res['edges'];

      final nodesHeader = document.createElement('h4') as HTMLHeadingElement
        ..textContent = 'Active nodes (${nodes is List ? nodes.length : 0})';
      pane.append(nodesHeader);

      if (nodes is List && nodes.isNotEmpty) {
        final tbl = document.createElement('table') as HTMLTableElement
          ..className = 'data-table';
        for (final raw in nodes.whereType<Map>()) {
          final n = raw.cast<String, dynamic>();
          final tr = document.createElement('tr') as HTMLTableRowElement;
          for (final c in [
            n['label']?.toString() ?? 'Node #${n['id']}',
            '${n['tier'] ?? 'standard'}',
            '★ ${n['reputation'] ?? 0}',
            n['region']?.toString() ?? '—',
          ]) {
            final td = document.createElement('td') as HTMLTableCellElement
              ..textContent = c;
            tr.append(td);
          }
          tbl.append(tr);
        }
        pane.append(tbl);
      }

      final edgesHeader = document.createElement('h4') as HTMLHeadingElement
        ..textContent =
            'Trust edges (${edges is List ? edges.length : 0})'
        ..style.marginTop = '16px';
      pane.append(edgesHeader);

      if (edges is List && edges.isNotEmpty) {
        final tbl = document.createElement('table') as HTMLTableElement
          ..className = 'data-table';
        final head = document.createElement('tr') as HTMLTableRowElement;
        for (final label in const ['From', 'To', 'Trust weight']) {
          final th = document.createElement('th') as HTMLTableCellElement
            ..textContent = label;
          head.append(th);
        }
        tbl.append(head);
        for (final raw in edges.whereType<Map>()) {
          final ed = raw.cast<String, dynamic>();
          final tr = document.createElement('tr') as HTMLTableRowElement;
          final weight = (ed['weight'] as num?)?.toDouble() ?? 0;
          for (final c in [
            '#${ed['from']}',
            '#${ed['to']}',
            weight > 0 ? weight.toStringAsFixed(1) : 'untrusted',
          ]) {
            final td = document.createElement('td') as HTMLTableCellElement
              ..textContent = c;
            tr.append(td);
          }
          tbl.append(tr);
        }
        pane.append(tbl);
      } else {
        final none = document.createElement('div') as HTMLDivElement
          ..className = 'content-item-meta'
          ..textContent = 'No active trust relationships.';
        pane.append(none);
      }
    }).catchError((e) {
      fail(e);
    });
  }

  // ----- Histogram -----
  void renderHistogram() {
    service.getReputationHistogram().then((res) {
      if (activeTab != 'Histogram') return;
      pane.textContent = '';

      final hist = res['histogram'];
      if (hist is! Map || hist.isEmpty) {
        pane.textContent = 'No reputation data.';
        return;
      }

      // Find max for bar scaling.
      var maxCount = 1;
      hist.forEach((_, v) {
        final c = (v is num) ? v.toInt() : 0;
        if (c > maxCount) maxCount = c;
      });

      final chart = document.createElement('div') as HTMLDivElement;
      chart.style.display = 'flex';
      chart.style.flexDirection = 'column';
      chart.style.gap = '6px';

      hist.forEach((bucket, v) {
        final count = (v is num) ? v.toInt() : 0;
        final pct = ((count / maxCount) * 100).clamp(0, 100);

        final rowEl = document.createElement('div') as HTMLDivElement;
        rowEl.style.display = 'flex';
        rowEl.style.alignItems = 'center';
        rowEl.style.gap = '8px';

        final label = document.createElement('span') as HTMLSpanElement
          ..textContent = bucket.toString()
          ..style.width = '64px'
          ..style.fontSize = '0.8rem';
        final barWrap = document.createElement('div') as HTMLDivElement;
        barWrap.style.flex = '1';
        barWrap.style.background = 'var(--surface-2, #eee)';
        barWrap.style.borderRadius = '3px';
        final bar = document.createElement('div') as HTMLDivElement;
        bar.style.width = '$pct%';
        bar.style.height = '16px';
        bar.style.background = 'var(--primary)';
        bar.style.borderRadius = '3px';
        barWrap.append(bar);
        final countEl = document.createElement('span') as HTMLSpanElement
          ..textContent = '$count'
          ..style.width = '40px'
          ..style.textAlign = 'right'
          ..style.fontSize = '0.8rem';

        rowEl.append(label);
        rowEl.append(barWrap);
        rowEl.append(countEl);
        chart.append(rowEl);
      });
      pane.append(chart);
    }).catchError((e) {
      fail(e);
    });
  }

  final tabs = <String, void Function()>{
    'Nodes': renderNodes,
    'Summary': renderSummary,
    'Topology': renderTopology,
    'Histogram': renderHistogram,
  };

  final tabButtons = <HTMLButtonElement>[];
  tabs.forEach((label, renderFn) {
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'tab-button'
      ..textContent = label;
    btn.addEventListener(
        'click',
        ((Event e) {
          for (final b in tabButtons) {
            b.className = 'tab-button';
          }
          btn.className = 'tab-button active';
          activeTab = label;
          renderFn();
        }).toJS);
    tabButtons.add(btn);
    tabBar.append(btn);
  });

  tabButtons.first.className = 'tab-button active';
  renderNodes();

  // Periodic refresh of the active tab (admin live status). Self-cancels when
  // the widget is detached from the DOM (LAMP-friendly: plain REST polling).
  Timer.periodic(const Duration(seconds: 15), (timer) {
    if (!document.body!.contains(card)) {
      timer.cancel();
      return;
    }
    tabs[activeTab]?.call();
  });

  return card;
}

String _trustLabel(Map<String, dynamic> n) {
  final level = (n['trust_level'] as num?)?.toDouble() ?? 0;
  if (level <= 0) return '—';
  final source = n['trust_source']?.toString();
  final suffix = source == 'bootstrap' ? ' ⭑' : '';
  return '${level.toStringAsFixed(level == level.roundToDouble() ? 0 : 1)}$suffix';
}

String _statusColor(String? status) {
  switch (status) {
    case 'active':
      return 'var(--primary)';
    case 'degraded':
      return 'var(--warning)';
    case 'offline':
      return 'var(--danger)';
    default:
      return 'inherit';
  }
}

String _fmtUptime(dynamic seconds) {
  if (seconds is! num) return 'unknown';
  final s = seconds.toInt();
  final days = s ~/ 86400;
  final hours = (s % 86400) ~/ 3600;
  final mins = (s % 3600) ~/ 60;
  if (days > 0) return '${days}d ${hours}h';
  if (hours > 0) return '${hours}h ${mins}m';
  return '${mins}m';
}

HTMLDivElement _statCard(String label, String value) {
  final box = document.createElement('div') as HTMLDivElement
    ..className = 'content-item';
  box.style.flex = '1';
  box.style.textAlign = 'center';
  final v = document.createElement('div') as HTMLDivElement
    ..textContent = value
    ..style.fontSize = '1.6rem'
    ..style.fontWeight = 'bold';
  final l = document.createElement('div') as HTMLDivElement
    ..className = 'content-item-meta'
    ..textContent = label;
  box.append(v);
  box.append(l);
  return box;
}
