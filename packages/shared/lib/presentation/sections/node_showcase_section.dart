library trellis_shared.presentation.sections.node_showcase;

import 'dart:async';
import 'dart:math' as math;

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../widgets/widget_lifecycle.dart';

/// Live mesh-node showcase — up to `maxItems` (default 3) randomly
/// selected online nodes, each card linking to the site's public URL.
///
/// Backed by `GET /api/public/nodes` on the host's API. Content keys:
///   title, subtitle, maxItems, refreshSeconds, emptyText.
Element renderNodeShowcaseSection(
    Section section, DesignTokens? designTokens) {
  return _NodeShowcase(section).mount();
}

class _NodeShowcase {
  _NodeShowcase(this.section);

  final Section section;
  late final ApiClient _client;
  late final HTMLDivElement _grid;
  late final HTMLParagraphElement _status;
  Timer? _timer;

  Element mount() {
    final content = _content();

    final container = document.createElement('div') as HTMLDivElement
      ..className = 'node-showcase trellis-widget-content';

    final header = document.createElement('div') as HTMLDivElement
      ..className = 'node-showcase-header';
    final title = content['title']?.toString() ?? '';
    if (title.isNotEmpty) {
      header.appendChild(document.createElement('h2') as HTMLHeadingElement
        ..className = 'node-showcase-title'
        ..textContent = title);
    }
    final subtitle = content['subtitle']?.toString() ?? '';
    if (subtitle.isNotEmpty) {
      header.appendChild(document.createElement('p') as HTMLParagraphElement
        ..className = 'node-showcase-subtitle'
        ..textContent = subtitle);
    }
    container.appendChild(header);

    _status = document.createElement('p') as HTMLParagraphElement
      ..className = 'node-showcase-status'
      ..textContent = 'Finding live nodes…';
    container.appendChild(_status);

    _grid = document.createElement('div') as HTMLDivElement
      ..className = 'node-showcase-grid';
    container.appendChild(_grid);

    final apiMeta =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiMeta == null) {
      _status.textContent = 'Live node data unavailable.';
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

  Future<void> _refresh() async {
    try {
      final data = await _client.getJson('/public/nodes');
      final nodes = (data['nodes'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
      _render(nodes, (data['online'] as num?)?.toInt());
    } catch (_) {
      _status.textContent = 'Live node data is unavailable right now.';
    }
  }

  void _render(List<Map<String, dynamic>> nodes, int? online) {
    final content = _content();
    final maxItems = (content['maxItems'] as num?)?.toInt() ?? 3;
    final emptyText = content['emptyText']?.toString() ??
        'No Trellis sites are online right now — check back soon.';

    _grid.textContent = '';

    if (nodes.isEmpty) {
      _status.textContent = online != null && online > 0
          ? '$online nodes online — featured sites refresh shortly.'
          : emptyText;
      return;
    }

    if (online != null) {
      _status.textContent = '$online Trellis nodes online';
    } else {
      _status.textContent = '';
    }
    _status.style.display = online == null ? 'none' : '';

    for (final node in nodes.take(math.min(math.max(maxItems, 1), 6))) {
      _grid.appendChild(_card(node));
    }
  }

  Element _card(Map<String, dynamic> node) {
    final url = _safeUrl(node['url']?.toString());
    final card = document.createElement(url.isNotEmpty ? 'a' : 'div')
        as HTMLElement;
    card.className = 'node-card';
    if (url.isNotEmpty) {
      (card as HTMLAnchorElement)
        ..href = url
        ..target = '_blank'
        ..rel = 'noopener noreferrer';
    }

    final media = document.createElement('div') as HTMLDivElement
      ..className = 'node-card-media';
    final image = _safeUrl(node['image']?.toString());
    if (image.isNotEmpty) {
      media.appendChild(document.createElement('img') as HTMLImageElement
        ..src = image
        ..alt = node['name']?.toString() ?? 'Trellis site'
        ..loading = 'lazy');
    } else {
      media.appendChild(document.createElement('span') as HTMLSpanElement
        ..className = 'node-card-mark'
        ..textContent = _initial(node['name']?.toString()));
    }
    card.appendChild(media);

    final body = document.createElement('div') as HTMLDivElement
      ..className = 'node-card-body';
    body.appendChild(document.createElement('h3') as HTMLHeadingElement
      ..className = 'node-card-name'
      ..textContent = node['name']?.toString() ?? 'Trellis node');

    final description = node['description']?.toString() ?? '';
    if (description.isNotEmpty) {
      body.appendChild(document.createElement('p') as HTMLParagraphElement
        ..className = 'node-card-desc'
        ..textContent = description);
    }

    final meta = <String>[];
    final region = node['region']?.toString();
    if (region != null && region.isNotEmpty) meta.add(region);
    final reputation = node['reputation'];
    if (reputation is num) meta.add('rep ${reputation.toStringAsFixed(0)}');
    final stats = node['stats'];
    if (stats is Map) {
      final hits = stats['total_hits'];
      if (hits is num && hits > 0) {
        meta.add('${_formatNumber(hits)} hits');
      }
    }
    if (meta.isNotEmpty) {
      body.appendChild(document.createElement('p') as HTMLParagraphElement
        ..className = 'node-card-meta'
        ..textContent = meta.join(' · '));
    }
    card.appendChild(body);

    return card;
  }

  static String _initial(String? name) {
    final trimmed = (name ?? '').trim();
    return trimmed.isEmpty ? 'T' : trimmed[0].toUpperCase();
  }

  static String _safeUrl(String? value) {
    if (value == null || value.isEmpty) return '';
    if (value.startsWith('https://') ||
        value.startsWith('http://') ||
        value.startsWith('/')) {
      return value;
    }
    return '';
  }

  static String _formatNumber(num value) {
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
