library tendrilmesh_shared.presentation.sections.sparkline;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

/// Inline SVG sparkline / micro-chart — Bloomberg-style data callouts.
///
/// Content shape:
/// ```json
/// {
///   "title": "AAPL · 30d",
///   "series": [12, 18, 15, 22, 19, 31, 28],
///   "labels": ["Mon","Tue"],
///   "type": "line",          // line | area | bars
///   "color": "#e5322d",
///   "height": 48,
///   "value": "$189.40",      // big callout number (optional)
///   "delta": "+2.4%",        // delta chip (optional)
///   "deltaUp": true
/// }
/// ```
Element renderSparklineSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'sparkline-section';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) return container;

  final title = content['title'] as String? ?? '';
  final series = (content['series'] as List<dynamic>? ?? [])
      .map((e) => (e as num).toDouble())
      .toList();
  if (series.isEmpty) return container;

  final type = content['type'] as String? ?? 'line';
  final color = content['color'] as String? ??
      '${designTokens?.colors['primary'] ?? '#39ff14'}';
  final height = (content['height'] as num?)?.toDouble() ?? 48;
  final width = 120.0;
  final pad = 2.0;

  final min = series.reduce((a, b) => a < b ? a : b);
  final max = series.reduce((a, b) => a > b ? a : b);
  final range = (max - min).abs() < 0.0001 ? 1.0 : max - min;

  String xAt(int i) =>
      '${(i / (series.length - 1).clamp(1, 1 << 30)) * (width - pad * 2) + pad}';
  String yAt(double v) =>
      '${height - pad - ((v - min) / range) * (height - pad * 2)}';

  final svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg')
      as SVGSVGElement;
  svg.setAttribute('viewBox', '0 0 $width $height');
  svg.setAttribute('preserveAspectRatio', 'none');
  svg.classList.add('sparkline-svg');
  svg.style.height = '${height}px';

  if (type == 'bars') {
    final slot = (width - pad * 2) / series.length;
    final barW = slot * 0.7;
    for (var i = 0; i < series.length; i++) {
      final h = ((series[i] - min) / range) * (height - pad * 2);
      final rect = document.createElementNS(
          'http://www.w3.org/2000/svg', 'rect') as SVGRectElement;
      rect.setAttribute('x', '${pad + i * slot + (slot - barW) / 2}');
      rect.setAttribute('y', '${height - pad - h}');
      rect.setAttribute('width', '$barW');
      rect.setAttribute('height', '$h');
      rect.setAttribute('fill', color);
      svg.appendChild(rect);
    }
  } else {
    final points = <String>[
      for (var i = 0; i < series.length; i++) '${xAt(i)},${yAt(series[i])}'
    ].join(' ');
    if (type == 'area') {
      final area = document.createElementNS(
          'http://www.w3.org/2000/svg', 'polygon') as SVGPolygonElement;
      area.setAttribute(
          'points', '$pad,${height - pad} $points ${width - pad},${height - pad}');
      area.setAttribute('fill', color);
      area.setAttribute('opacity', '0.18');
      svg.appendChild(area);
    }
    final line = document.createElementNS(
        'http://www.w3.org/2000/svg', 'polyline') as SVGPolylineElement;
    line.setAttribute('points', points);
    line.setAttribute('fill', 'none');
    line.setAttribute('stroke', color);
    line.setAttribute('stroke-width', '1.5');
    line.setAttribute('vector-effect', 'non-scaling-stroke');
    svg.appendChild(line);
    final dot = document.createElementNS(
        'http://www.w3.org/2000/svg', 'circle') as SVGCircleElement;
    dot.setAttribute('cx', xAt(series.length - 1));
    dot.setAttribute('cy', yAt(series.last));
    dot.setAttribute('r', '2');
    dot.setAttribute('fill', color);
    svg.appendChild(dot);
  }

  if (title.isNotEmpty ||
      content['value'] != null ||
      content['delta'] != null) {
    final head = document.createElement('div') as HTMLElement;
    head.className = 'sparkline-head';
    if (title.isNotEmpty) {
      final t = document.createElement('span') as HTMLElement;
      t.className = 'sparkline-title';
      t.textContent = title;
      head.appendChild(t);
    }
    final value = content['value'];
    if (value != null) {
      final v = document.createElement('span') as HTMLElement;
      v.className = 'sparkline-value';
      v.textContent = '$value';
      head.appendChild(v);
    }
    final delta = content['delta'];
    if (delta != null) {
      final d = document.createElement('span') as HTMLElement;
      final up = content['deltaUp'] == true;
      d.className =
          'sparkline-delta ${up ? 'sparkline-delta--up' : 'sparkline-delta--down'}';
      d.textContent = '$delta';
      head.appendChild(d);
    }
    container.appendChild(head);
  }

  container.appendChild(svg);
  return container;
}
