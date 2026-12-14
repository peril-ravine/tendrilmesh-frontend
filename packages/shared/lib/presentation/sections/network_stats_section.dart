library tendrilmesh_shared.presentation.sections.network_stats;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../widgets/templates/template_service.dart';
import '../../widgets/widget_lifecycle.dart';
import 'client_portal_common.dart';

/// Live network stats — mesh node counts, website counts, and summed
/// traffic reported by online nodes via `GET /api/public/stats`.
///
/// Content keys: title, subtitle, refreshSeconds.
Element renderNetworkStatsSection(
    Section section, DesignTokens? designTokens) {
  return _NetworkStats(section).mount();
}

class _NetworkStats {
  _NetworkStats(this.section);

  final Section section;
  late final ApiClient _client;
  late final TemplateService _templates;
  late final HTMLDivElement _grid;
  late final HTMLParagraphElement _status;
  Timer? _timer;

  /// Stat cards keyed by label — refreshes update only the value node.
  final Map<String, Element> _cards = {};
  static const _cardTemplate = 'network_stat_card';

  Element mount() {
    final content = _content();

    final container = document.createElement('div') as HTMLDivElement
      ..className = 'network-stats tendrilmesh-widget-content';

    final header = document.createElement('div') as HTMLDivElement
      ..className = 'network-stats-header';
    final title = content['title']?.toString() ?? '';
    if (title.isNotEmpty) {
      header.appendChild(document.createElement('h2') as HTMLHeadingElement
        ..className = 'network-stats-title'
        ..textContent = title);
    }
    final subtitle = content['subtitle']?.toString() ?? '';
    if (subtitle.isNotEmpty) {
      header.appendChild(document.createElement('p') as HTMLParagraphElement
        ..className = 'network-stats-subtitle'
        ..textContent = subtitle);
    }
    container.appendChild(header);

    _status = document.createElement('p') as HTMLParagraphElement
      ..className = 'network-stats-status'
      ..textContent = 'Loading live stats…';
    container.appendChild(_status);

    _grid = document.createElement('div') as HTMLDivElement
      ..className = 'network-stats-grid';
    container.appendChild(_grid);

    final client = nodeApiClient();
    if (client == null) {
      _status.textContent = 'Live stats unavailable.';
      return container;
    }
    _client = client;
    _templates = TemplateService();
    unawaited(_templates.fetch(_cardTemplate));

    unawaited(_refresh());
    final seconds = (content['refreshSeconds'] as num?)?.toInt() ?? 60;
    _timer = Timer.periodic(
        Duration(seconds: seconds.clamp(15, 600)), (_) {
      if (!document.hidden) unawaited(_refresh());
    });
    onWidgetRemoved(container, () => _timer?.cancel());

    return container;
  }

  Map<String, dynamic> _content() {
    return section.content is Map
        ? (section.content as Map).cast<String, dynamic>()
        : <String, dynamic>{};
  }

  Future<void> _refresh() async {
    try {
      final data = await _client.getJson('/public/stats');
      _render(data);
    } catch (_) {
      const msg = 'Live stats are unavailable right now.';
      if (_status.textContent != msg) _status.textContent = msg;
      if (_status.style.display != '') _status.style.display = '';
    }
  }

  void _render(Map<String, dynamic> data) {
    final nodes = (data['nodes'] as Map?)?.cast<String, dynamic>() ?? {};
    final websites = (data['websites'] as Map?)?.cast<String, dynamic>() ?? {};
    final traffic = (data['traffic'] as Map?)?.cast<String, dynamic>() ?? {};

    final stats = <(String, String)>[
      ('Mesh nodes online', _num(nodes['online'])),
      ('Active websites', _num(websites['active'])),
      ('Showcase sites', _num(websites['showcase'])),
      ('Page hits', _num(traffic['total_hits'])),
      ('Unique visitors', _num(traffic['unique_nodes'])),
      ('Live connections', _num(traffic['active_connections'])),
    ];

    // Cards persist across polls — only .network-stat-value changes.
    for (final (label, value) in stats) {
      final existing = _cards[label];
      if (existing != null) {
        final valueEl =
            existing.querySelector('.network-stat-value');
        if (valueEl != null && valueEl.textContent != value) {
          valueEl.textContent = value;
        }
        continue;
      }
      final html = TemplateService.renderFragmentCached(
          _cardTemplate, {'label': label, 'value': value});
      if (html == null) {
        continue; // template not warm yet — next poll fills the gap
      }
      final holder = document.createElement('div');
      holder.innerHTML = html.toJS;
      final card = holder.firstElementChild;
      if (card == null) {
        continue;
      }
      _cards[label] = card;
      _grid.appendChild(card);
    }
    if ((_status.textContent ?? '') != '') _status.textContent = '';
    if (_status.style.display != 'none') _status.style.display = 'none';
  }

  static String _num(dynamic value) {
    if (value is! num) return '0';
    final rounded = value.round();
    final digits = rounded.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return '${rounded < 0 ? '-' : ''}$buffer';
  }
}
