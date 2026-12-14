import 'dart:convert';

import 'package:tendrilmesh_shared/tendrilmesh_shared.dart';
import 'package:web/web.dart';

/// `geo_map` dashboard widget (H.3 primitive 8, client half).
///
/// Fetches `/api/geo/features` (optionally `?collection=` from the
/// widget config) and renders an equirectangular SVG: points as
/// dots, LineString/MultiLineString as strokes, Polygon/MultiPolygon
/// rings as outlines. Marker labels come from `properties.name` or
/// `properties.label` when present.
///
/// Config extras:
///   interval / poll_seconds  re-fetch period (0/absent = load once)
///   colors                   map of status/state value → hex color,
///                            e.g. {"available":"#4af626","en_route":"#f0a030"}
///   color_property           property holding a literal hex color
///                            (default: tries `color`, then `status`/`state`
///                            against `colors`, then default green)
HTMLDivElement initializeGeoMapRenderer(Map<String, dynamic> config) {

  final width = widgetDim(config['width'], '100%');
  final height = widgetDim(config['height'], '320px');
  final collection = config['collection']?.toString();
  final intervalSeconds = (config['interval'] is num
          ? (config['interval'] as num).toInt()
          : config['poll_seconds'] is num
              ? (config['poll_seconds'] as num).toInt()
              : 0)
      .clamp(0, 3600);
  final colors = <String, String>{};
  if (config['colors'] is Map) {
    (config['colors'] as Map).forEach((k, v) {
      if (v != null) colors[k.toString()] = v.toString();
    });
  }

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'tendrilmesh-widget-card geo-map-card $styleClassName';
  card.style.width = width;
  card.style.height = height;
  card.style.position = 'relative';
  card.style.overflow = 'hidden';

  final svgNs = 'http://www.w3.org/2000/svg';
  final svg = SVGSVGElement();
  svg.setAttribute('width', '100%');
  svg.setAttribute('height', '100%');
  svg.setAttribute('viewBox', '0 0 100 100');
  svg.setAttribute('preserveAspectRatio', 'xMidYMid meet');
  svg.style.display = 'block';
  card.appendChild(svg);

  // Drawing layer — cleared and repopulated on every refresh.
  final layer = SVGGElement();
  svg.appendChild(layer);

  final status = document.createElement('div') as HTMLDivElement;
  status.className = 'content-item-meta';
  status.style.position = 'absolute';
  status.style.inset = '0';
  status.style.display = 'flex';
  status.style.alignItems = 'center';
  status.style.justifyContent = 'center';
  status.textContent = 'Loading map…';
  card.appendChild(status);

  // Signature gate: an unchanged feature set means the SVG layer would
  // be rebuilt identically — skip the wipe/redraw entirely. The status
  // overlay text is tracked alongside so a recovered poll restores the
  // right state (hidden / "No geo features." / error) without redraw.
  String? lastSig;
  String lastStatusText = '';
  var lastStatusShown = false;
  Future<void> refresh() async {
    final r = await _load(layer, svgNs, status, collection, colors,
        lastSig, lastStatusText, lastStatusShown);
    lastSig = r.sig;
    lastStatusText = r.statusText;
    lastStatusShown = r.statusShown;
  }

  refresh();
  if (intervalSeconds > 0) {
    autoRefreshWidget(
        card, config['_widgetId']?.toString() ?? 'geo-map',
        Duration(seconds: intervalSeconds), refresh);
  }

  return card;
}

/// Result of one [_load]: the signature of the rendered feature set
/// (carried through errors so a later identical payload still skips the
/// redraw) plus the status overlay state to keep while unchanged.
typedef _GeoLoadResult = ({String? sig, String statusText, bool statusShown});

Future<_GeoLoadResult> _load(SVGGElement layer, String svgNs,
    HTMLDivElement status, String? collection, Map<String, String> colors,
    String? lastSig, String lastStatusText, bool lastStatusShown) async {
  void applyStatus(String text, bool shown) {
    final hidden = status.style.display == 'none';
    if ((status.textContent ?? '') != text || hidden == shown) {
      status.textContent = text;
      status.style.display = shown ? 'flex' : 'none';
    }
  }

  try {
    final client = locator.get<ApiClient>();
    final endpoint = collection != null && collection.isNotEmpty
        ? '/geo/features?collection=${Uri.encodeComponent(collection)}'
        : '/geo/features';
    final body = await client.getJson(endpoint);
    final features = (body['features'] as List? ?? [])
        .cast<Map<String, dynamic>>();
    final sig = jsonEncode(features);
    String statusText;
    var statusShown = false;
    if (sig == lastSig) {
      // Unchanged — the SVG layer already shows this data; just restore
      // the overlay state (e.g. clear a stale error from a failed poll).
      statusText = lastStatusText;
      statusShown = lastStatusShown;
    } else {
      while (layer.firstChild != null) {
        (layer.firstChild as Element).remove();
      }
      if (features.isEmpty) {
        statusText = 'No geo features.';
        statusShown = true;
      } else {
        statusText = '';
        _draw(layer, svgNs, features, colors);
      }
    }
    applyStatus(statusText, statusShown);
    return (sig: sig, statusText: statusText, statusShown: statusShown);
  } catch (e) {
    applyStatus('Map unavailable.', true);
    return (
      sig: lastSig,
      statusText: 'Map unavailable.',
      statusShown: true,
    );
  }
}

/// Resolve a feature's display color: literal `properties.color` wins,
/// then `colors[status|state]`, then the default green.
String _featureColor(Map<String, dynamic> props, Map<String, String> colors) {
  final literal = props['color']?.toString();
  if (literal != null && literal.startsWith('#')) {
    return literal;
  }
  final status = (props['status'] ?? props['state'])?.toString();
  if (status != null && colors.containsKey(status)) {
    return colors[status]!;
  }
  return '#4af626';
}

void _draw(SVGGElement layer, String svgNs, List<Map<String, dynamic>> features,
    Map<String, String> colors) {
  // Collect all coordinate samples for the bounding box.
  final samples = <List<double>>[];
  for (final f in features) {
    _collect((f['geojson'] as Map?)?['coordinates'], samples);
  }
  if (samples.isEmpty) {
    return;
  }
  var minLng = 180.0, maxLng = -180.0, minLat = 90.0, maxLat = -90.0;
  for (final s in samples) {
    if (s[0] < minLng) minLng = s[0];
    if (s[0] > maxLng) maxLng = s[0];
    if (s[1] < minLat) minLat = s[1];
    if (s[1] > maxLat) maxLat = s[1];
  }
  // Guard degenerate bboxes (single point / vertical line).
  if ((maxLng - minLng).abs() < 1e-9) {
    minLng -= 0.01;
    maxLng += 0.01;
  }
  if ((maxLat - minLat).abs() < 1e-9) {
    minLat -= 0.01;
    maxLat += 0.01;
  }
  final spanLng = maxLng - minLng;
  final spanLat = maxLat - minLat;
  // Uniform equirectangular scale fitted into the padded viewBox.
  final scale = spanLng >= spanLat ? 92 / spanLng : 92 / spanLat;
  final offX = (100 - spanLng * scale) / 2;
  final offY = (100 - spanLat * scale) / 2;
  double X(double lng) => offX + (lng - minLng) * scale;
  double Y(double lat) => 100 - offY - (lat - minLat) * scale;

  void append(SVGElement el) => layer.appendChild(el);

  for (final f in features) {
    final geo = (f['geojson'] as Map?) ?? const {};
    final type = geo['type']?.toString() ?? '';
    final props = (f['properties'] as Map?)?.cast<String, dynamic>() ?? const {};
    final label = (props['name'] ?? props['label'])?.toString();
    final color = _featureColor(props, colors);

    switch (type) {
      case 'Point':
        final c = _coord(geo['coordinates']);
        if (c == null) continue;
        final dot = SVGCircleElement();
        dot.setAttribute('cx', '${X(c[0])}');
        dot.setAttribute('cy', '${Y(c[1])}');
        dot.setAttribute('r', '1.6');
        dot.setAttribute('fill', color);
        append(dot);
        if (label != null) {
          append(_text(svgNs, X(c[0]) + 2, Y(c[1]), label));
        }
      case 'LineString' || 'MultiLineString':
        final pts = _lines(geo['coordinates'], X, Y);
        for (final line in pts) {
          append(_polyline(svgNs, line, color: color));
        }
      case 'Polygon' || 'MultiPolygon':
        final rings = _rings(geo['coordinates'], X, Y);
        for (final ring in rings) {
          append(_polyline(svgNs, ring, closed: true, color: color));
        }
    }
  }
}

void _collect(dynamic node, List<List<double>> out) {
  if (node is! List) return;
  if (node.length >= 2 && node[0] is num && node[1] is num) {
    out.add([(node[0] as num).toDouble(), (node[1] as num).toDouble()]);
    return;
  }
  for (final child in node) {
    _collect(child, out);
  }
}

/// GeoJSON coords are [lng, lat]; returns [lng, lat] pairs.
List<List<double>>? _coordList(dynamic node) {
  if (node is! List) return null;
  final out = <List<double>>[];
  void walk(dynamic n) {
    if (n is! List) return;
    if (n.length >= 2 && n[0] is num && n[1] is num) {
      out.add([(n[0] as num).toDouble(), (n[1] as num).toDouble()]);
      return;
    }
    for (final c in n) {
      walk(c);
    }
  }
  walk(node);
  return out;
}

List<double>? _coord(dynamic c) {
  if (c is! List || c.length < 2) return null;
  return [(c[0] as num).toDouble(), (c[1] as num).toDouble()];
}

List<List<List<double>>> _lines(
    dynamic coords, double Function(double) X, double Function(double) Y) {
  final flat = _coordList(coords) ?? [];
  // MultiLineString nests arrays; flatten treats each contiguous run —
  // for rendering purposes a single path per top-level line is fine,
  // so we just return the flat path when coords is a LineString.
  if (coords is List && coords.isNotEmpty && coords[0] is List && coords[0].isNotEmpty && coords[0][0] is num) {
    return [flat.map((p) => [X(p[0]), Y(p[1])]).toList()];
  }
  // MultiLineString: split on nesting depth — approximate by returning
  // all points as one path is wrong; instead group by sub-array length.
  final groups = <List<List<double>>>[];
  for (final part in (coords as List)) {
    final g = _coordList(part) ?? [];
    if (g.isNotEmpty) {
      groups.add(g.map((p) => [X(p[0]), Y(p[1])]).toList());
    }
  }
  return groups.isEmpty && flat.isNotEmpty
      ? [flat.map((p) => [X(p[0]), Y(p[1])]).toList()]
      : groups;
}

List<List<List<double>>> _rings(
    dynamic coords, double Function(double) X, double Function(double) Y) {
  // Polygon: [ring, hole...]; MultiPolygon: [[ring...],[ring...]]
  final rings = <List<List<double>>>[];
  void addRing(dynamic ringCoords) {
    final pts = _coordList(ringCoords) ?? [];
    if (pts.isNotEmpty) {
      rings.add(pts.map((p) => [X(p[0]), Y(p[1])]).toList());
    }
  }

  if (coords is! List || coords.isEmpty) return rings;
  final first = coords[0];
  final isMulti = first is List && first.isNotEmpty && first[0] is List;
  if (isMulti) {
    for (final poly in coords) {
      if (poly is! List) continue;
      for (final ring in poly) {
        addRing(ring);
      }
    }
  } else {
    for (final ring in coords) {
      addRing(ring);
    }
  }
  return rings;
}

SVGPolylineElement _polyline(String svgNs, List<List<double>> points,
    {bool closed = false, String color = '#58a6ff'}) {
  final pl = SVGPolylineElement();
  final pts = points.map((p) => '${p[0]},${p[1]}').join(' ');
  pl.setAttribute('points', closed && points.isNotEmpty
      ? '$pts ${points.first[0]},${points.first[1]}'
      : pts);
  pl.setAttribute('fill', 'none');
  pl.setAttribute('stroke', color);
  pl.setAttribute('stroke-width', '0.4');
  pl.setAttribute('stroke-linejoin', 'round');
  return pl;
}

SVGTextElement _text(String svgNs, double x, double y, String label) {
  final t = SVGTextElement();
  t.setAttribute('x', '$x');
  t.setAttribute('y', '$y');
  t.setAttribute('font-size', '3');
  t.setAttribute('fill', '#e6edf3');
  t.textContent = label;
  return t;
}
