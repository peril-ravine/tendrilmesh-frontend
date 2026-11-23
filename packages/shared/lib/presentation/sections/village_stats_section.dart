library trellis_shared.presentation.sections.village_stats;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../widgets/templates/template_service.dart';
import '../../widgets/widget_lifecycle.dart';
import 'client_portal_common.dart';

/// Village world stats — totals from `GET /api/village/overview`
/// (proxied to the configured hub). Renders a compact offline note when
/// the hub is unreachable so the page keeps working.
///
/// Content keys: title, subtitle, refreshSeconds, offlineText.
Element renderVillageStatsSection(
    Section section, DesignTokens? designTokens) {
  return _VillageStats(section).mount();
}

class _VillageStats {
  _VillageStats(this.section);

  final Section section;
  late final ApiClient _client;
  late final TemplateService _templates;
  late final HTMLDivElement _grid;
  late final HTMLParagraphElement _status;
  Timer? _timer;

  /// Stat cards keyed by label — values update in place on refresh.
  final Map<String, Element> _cards = {};
  static const _cardTemplate = 'village_stat_card';

  Element mount() {
    final content = _content();

    final container = document.createElement('div') as HTMLDivElement
      ..className = 'village-stats trellis-widget-content';

    final header = document.createElement('div') as HTMLDivElement
      ..className = 'village-stats-header';
    final title = content['title']?.toString() ?? '';
    if (title.isNotEmpty) {
      header.appendChild(document.createElement('h2') as HTMLHeadingElement
        ..className = 'village-stats-title'
        ..textContent = title);
    }
    final subtitle = content['subtitle']?.toString() ?? '';
    if (subtitle.isNotEmpty) {
      header.appendChild(document.createElement('p') as HTMLParagraphElement
        ..className = 'village-stats-subtitle'
        ..textContent = subtitle);
    }
    container.appendChild(header);

    _status = document.createElement('p') as HTMLParagraphElement
      ..className = 'village-stats-status'
      ..textContent = 'Loading village stats…';
    container.appendChild(_status);

    _grid = document.createElement('div') as HTMLDivElement
      ..className = 'village-stats-grid';
    container.appendChild(_grid);

    final client = nodeApiClient();
    if (client == null) {
      _status.textContent = _offlineText(content);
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

  String _offlineText(Map<String, dynamic> content) {
    return content['offlineText']?.toString() ??
        'The Village is offline right now — the rest of the mesh is still up.';
  }

  Future<void> _refresh() async {
    try {
      final data = await _client.getJson('/village/overview');
      _render(data);
    } catch (_) {
      _status.style.display = '';
      _status.textContent = _offlineText(_content());
      _grid.textContent = '';
    }
  }

  /// Render stats through the cached `village_stat_card` mini-template.
  /// Cards persist across refreshes — only the `.village-stat-value`
  /// text node changes, so a poll never rebuilds the grid.
  void _render(Map<String, dynamic> data) {
    final totals = (data['totals'] as Map?)?.cast<String, dynamic>() ?? {};
    final roads = data['roads'] as List? ?? const [];
    final completed = data['roads_completed'];

    final stats = <(String, String)>[
      ('Villages', _num(totals['villages'])),
      ('Members', _num(totals['members'])),
      ('About now', _num(totals['people_now'])),
      ('Roads', completed is num && roads.isNotEmpty
          ? '$completed/${roads.length}'
          : _num(roads.length)),
    ];

    for (final (label, value) in stats) {
      final existing = _cards[label];
      if (existing != null) {
        final valueEl =
            existing.querySelector('.village-stat-value');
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
    _status.textContent = '';
    _status.style.display = 'none';
  }

  static String _num(dynamic value) {
    if (value is! num) return '0';
    return value.round().toString();
  }
}
