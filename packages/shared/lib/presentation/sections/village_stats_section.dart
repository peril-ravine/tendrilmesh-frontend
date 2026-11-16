library trellis_shared.presentation.sections.village_stats;

import 'dart:async';

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../widgets/widget_lifecycle.dart';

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
  late final HTMLDivElement _grid;
  late final HTMLParagraphElement _status;
  Timer? _timer;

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

    final apiMeta =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiMeta == null) {
      _status.textContent = _offlineText(content);
      return container;
    }
    _client = ApiClient(baseUrl: apiMeta.content)..initializeFromStorage();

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

    _grid.textContent = '';
    for (final (label, value) in stats) {
      final card = document.createElement('div') as HTMLDivElement
        ..className = 'village-stat';
      card.appendChild(document.createElement('div') as HTMLDivElement
        ..className = 'village-stat-value'
        ..textContent = value);
      card.appendChild(document.createElement('div') as HTMLDivElement
        ..className = 'village-stat-label'
        ..textContent = label);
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
